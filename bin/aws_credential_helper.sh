#!/bin/bash

# credential_process helper: fetches AWS credentials from 1Password.
#
# With --mfa-serial, credentials are obtained in two stages:
#   1. MFA session (sts get-session-token), cached per item + MFA device and
#      shared by every profile that uses the same device.
#   2. Optional sts assume-role using that session, cached per --cache-key.
# AWS accepts a TOTP code only once, so the shared stage-1 cache is what lets
# several profiles behind the same MFA device authenticate back to back.

# Lifetime of the MFA session (stage 1).
SESSION_DURATION_SECONDS=14400
# Cached credentials closer than this to their expiration are refreshed.
EXPIRY_MARGIN_SECONDS=900
# Lifetime of cached credentials that carry no Expiration (static keys).
STATIC_CACHE_MINUTES=60

usage() {
  echo "Usage: $0 --item-name <1password-item-name> [--role-arn <role-arn>] [--mfa-serial <mfa-serial>] [--mfa-item-name <mfa-item-name>] [--cache-key <cache-key>]" >&2
  exit 1
}

die() {
  echo "Error: $*" >&2
  exit 1
}

ITEM_NAME=""
ROLE_ARN=""
MFA_SERIAL=""
MFA_ITEM_NAME=""
CACHE_KEY=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --item-name)
      ITEM_NAME="$2"
      shift 2
      ;;
    --role-arn)
      ROLE_ARN="$2"
      shift 2
      ;;
    --mfa-serial)
      MFA_SERIAL="$2"
      shift 2
      ;;
    --mfa-item-name)
      MFA_ITEM_NAME="$2"
      shift 2
      ;;
    --cache-key)
      CACHE_KEY="$2"
      shift 2
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      ;;
  esac
done

if [ -z "$ITEM_NAME" ]; then
  usage
fi
if [ -n "$MFA_SERIAL" ] && [ -z "$MFA_ITEM_NAME" ]; then
  die "--mfa-item-name is required when --mfa-serial is provided."
fi
if [ -n "$ROLE_ARN" ] && [ -z "$MFA_SERIAL" ]; then
  die "--role-arn requires --mfa-serial."
fi

umask 077
CACHE_DIR="${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}"
CACHE_PREFIX="$CACHE_DIR/aws_credential_helper"

# --- Cache helpers ---

# Succeeds if the file holds credentials that are still usable.
cache_valid() {
  local file="$1" expiration expires_at
  [ -s "$file" ] || return 1
  jq -e '.AccessKeyId and .SecretAccessKey' "$file" >/dev/null 2>&1 || return 1

  expiration=$(jq -r '.Expiration // empty' "$file")
  if [ -z "$expiration" ]; then
    [ -n "$(find "$file" -mmin "-$STATIC_CACHE_MINUTES")" ]
    return
  fi
  expires_at=$(date -d "$expiration" +%s 2>/dev/null) || return 1
  [ "$expires_at" -gt $(($(date +%s) + EXPIRY_MARGIN_SECONDS)) ]
}

# Replaces the file atomically so that readers never see a partial write.
write_cache() {
  local file="$1" content="$2" tmp
  tmp=$(mktemp "$file.XXXXXX") || return 1
  printf '%s\n' "$content" >"$tmp" && mv -f "$tmp" "$file"
}

# --- Credential sources ---

# Sets BASE_ACCESS_KEY_ID / BASE_SECRET_ACCESS_KEY from 1Password.
fetch_base_credentials() {
  local creds_json
  creds_json=$(op item get "$ITEM_NAME" --fields "label=aws_access_key_id,label=aws_secret_access_key" --reveal --format=json) ||
    die "Failed to fetch base credentials from 1Password for item '$ITEM_NAME'."
  BASE_ACCESS_KEY_ID=$(jq -r '.[0].value // empty' <<<"$creds_json")
  BASE_SECRET_ACCESS_KEY=$(jq -r '.[1].value // empty' <<<"$creds_json")
  if [ -z "$BASE_ACCESS_KEY_ID" ] || [ -z "$BASE_SECRET_ACCESS_KEY" ]; then
    die "Failed to parse AWS credentials from 1Password JSON output."
  fi
}

# Sets SESSION_JSON to MFA session credentials, reusing the shared cache.
load_mfa_session() {
  local session_id session_file mfa_token raw
  session_id=$(printf '%s\n%s' "$ITEM_NAME" "$MFA_SERIAL" | sha256sum | cut -c1-16)
  session_file="${CACHE_PREFIX}_session_$session_id"

  # Serialize so that concurrent invocations do not spend the same TOTP code.
  exec 9>"$session_file.lock" || die "Failed to open lock file '$session_file.lock'."
  flock 9 || die "Failed to lock '$session_file.lock'."

  if cache_valid "$session_file"; then
    SESSION_JSON=$(cat "$session_file")
  else
    fetch_base_credentials
    mfa_token=$(op item get "$MFA_ITEM_NAME" --otp --cache=false) ||
      die "Failed to fetch MFA token from 1Password for item '$MFA_ITEM_NAME'."
    [ -n "$mfa_token" ] || die "1Password returned an empty MFA token for item '$MFA_ITEM_NAME'."
    raw=$(AWS_ACCESS_KEY_ID="$BASE_ACCESS_KEY_ID" AWS_SECRET_ACCESS_KEY="$BASE_SECRET_ACCESS_KEY" \
      aws sts get-session-token --output json \
      --duration-seconds "$SESSION_DURATION_SECONDS" \
      --serial-number "$MFA_SERIAL" --token-code "$mfa_token") ||
      die "'aws sts get-session-token' command failed."
    SESSION_JSON=$(format_credentials "$raw") || die "Failed to parse get-session-token output."
    write_cache "$session_file" "$SESSION_JSON" || die "Failed to write cache file '$session_file'."
  fi

  flock -u 9
  exec 9>&-
}

# Converts an STS response into the credential_process output format.
format_credentials() {
  jq -e '.Credentials | select(.AccessKeyId and .SecretAccessKey and .SessionToken) | {Version: 1, AccessKeyId, SecretAccessKey, SessionToken, Expiration}' <<<"$1"
}

# --- Main Logic ---

# The AWS CLI calling this helper exports AWS_PROFILE, which would make the
# nested aws commands invoke this helper again.
unset AWS_PROFILE AWS_DEFAULT_PROFILE AWS_SESSION_TOKEN

CACHE_FILE=""
if [ -n "$CACHE_KEY" ]; then
  CACHE_FILE="${CACHE_PREFIX}_cache_$CACHE_KEY"
  if cache_valid "$CACHE_FILE"; then
    cat "$CACHE_FILE"
    exit 0
  fi
fi

if [ -z "$MFA_SERIAL" ]; then
  fetch_base_credentials
  credentials=$(jq -n --arg id "$BASE_ACCESS_KEY_ID" --arg secret "$BASE_SECRET_ACCESS_KEY" \
    '{Version: 1, AccessKeyId: $id, SecretAccessKey: $secret}') || die "Failed to format credentials."
else
  load_mfa_session
  if [ -z "$ROLE_ARN" ]; then
    credentials="$SESSION_JSON"
  else
    raw=$(AWS_ACCESS_KEY_ID=$(jq -r '.AccessKeyId' <<<"$SESSION_JSON") \
      AWS_SECRET_ACCESS_KEY=$(jq -r '.SecretAccessKey' <<<"$SESSION_JSON") \
      AWS_SESSION_TOKEN=$(jq -r '.SessionToken' <<<"$SESSION_JSON") \
      aws sts assume-role --output json \
      --role-arn "$ROLE_ARN" --role-session-name "aws-credential-helper-$(date +%s)") ||
      die "'aws sts assume-role' command failed."
    credentials=$(format_credentials "$raw") || die "Failed to parse assume-role output."
  fi
fi

if [ -n "$CACHE_FILE" ]; then
  write_cache "$CACHE_FILE" "$credentials" || echo "Warning: Failed to write cache file '$CACHE_FILE'." >&2
fi

printf '%s\n' "$credentials"
