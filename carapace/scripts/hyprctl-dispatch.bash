#!/usr/bin/env bash
# hyprctl dispatch の候補。設定が Lua のとき dispatch は hl.dsp.* の式を取るので、
# Hyprland 付属の型スタブから関数名を取り出す。
awk '
    /^---@class HL\.Dsp[A-Za-z]*Namespace/ {
        n = $2; sub(/^HL\.Dsp/, "", n); sub(/Namespace$/, "", n)
        prefix = "hl.dsp." (n == "" ? "" : tolower(n) "."); next
    }
    /^local / { prefix = "" }
    prefix != "" && $3 ~ /^fun\(/ {
        sig = $0; sub(/^---@field [^ ]+ fun/, "", sig); sub(/: HL\.Dispatcher$/, "", sig)
        print prefix $2 "(\t" sig
    }' /usr/share/hypr/stubs/hl.meta.lua
