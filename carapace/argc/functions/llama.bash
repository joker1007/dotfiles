# argc-completions (f140bf8) の completions/llama.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> STATIC
_static_completion_split_mode() {
    cat <<-'ARGCEOF'
	none	use one GPU only
	layer	split layers and KV across GPUs (pipelined)
	row	split weight across GPUs by rows (parallelized)
	tensor	split weights and KV across GPUs (parallelized, EXPERIMENTAL)
ARGCEOF
}

_static_completion_verbosity() {
    cat <<-'ARGCEOF'
	0	generic output
	1	error
	2	warning
	3	info
	4	trace (more info)
	5	debug
ARGCEOF
}

_static_completion_reasoning_format() {
    cat <<-'ARGCEOF'
	none	leaves thoughts unparsed in message.content
	deepseek	puts thoughts in message.reasoning_content
	deepseek-legacy	keeps <think> tags in message.content while also populating message.reasoning_content
ARGCEOF
}

_static_batched_bench_split_mode() {
    cat <<-'ARGCEOF'
	none	use one GPU only
	layer	split layers and KV across GPUs (pipelined)
	row	split weight across GPUs by rows (parallelized)
	tensor	split weights and KV across GPUs (parallelized, EXPERIMENTAL)
ARGCEOF
}

_static_fit_params_split_mode() {
    cat <<-'ARGCEOF'
	none	use one GPU only
	layer	split layers and KV across GPUs (pipelined)
	row	split weight across GPUs by rows (parallelized)
	tensor	split weights and KV across GPUs (parallelized, EXPERIMENTAL)
ARGCEOF
}

_static_fit_params_verbosity() {
    cat <<-'ARGCEOF'
	0	generic output
	1	error
	2	warning
	3	info
	4	trace (more info)
	5	debug (default: 3)
ARGCEOF
}

_static_perplexity_split_mode() {
    cat <<-'ARGCEOF'
	none	use one GPU only
	layer	split layers and KV across GPUs (pipelined)
	row	split weight across GPUs by rows (parallelized)
	tensor	split weights and KV across GPUs (parallelized, EXPERIMENTAL)
ARGCEOF
}
# <<< STATIC
# >>> CHOICES
if [[ -n "$ARGC_COMPLETIONS_ROOT" && -f "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh" ]]; then
    . "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh"
fi

_choice_device() {
    llama serve --list-devices 2>/dev/null | sed -n 's/^  *\([^:]*\): *\(.*\)$/\1\t\2/p' | _argc_util_comp_multi ,
}

_choice_ggml_type() {
    while IFS=$'\t' read -r value description; do
        printf '%s\t%s\n' "$value" "$description"
    done <<'EOF'
Q1_0	1.125 bpw quantization
Q2_0	2.25 bpw quantization (group 64)
Q4_0	4.34G, +0.4685 ppl @ Llama-3-8B
Q4_1	4.78G, +0.4511 ppl @ Llama-3-8B
MXFP4_MOE	MXFP4 MoE
Q5_0	5.21G, +0.1316 ppl @ Llama-3-8B
Q5_1	5.65G, +0.1062 ppl @ Llama-3-8B
IQ2_XXS	2.06 bpw quantization
IQ2_XS	2.31 bpw quantization
IQ2_S	2.5 bpw quantization
IQ2_M	2.7 bpw quantization
IQ1_S	1.56 bpw quantization
IQ1_M	1.75 bpw quantization
TQ1_0	1.69 bpw ternarization
TQ2_0	2.06 bpw ternarization
Q2_K	2.96G, +3.5199 ppl @ Llama-3-8B
Q2_K_S	2.96G, +3.1836 ppl @ Llama-3-8B
IQ3_XXS	3.06 bpw quantization
IQ3_S	3.44 bpw quantization
IQ3_M	3.66 bpw quantization mix
Q3_K	alias for Q3_K_M
IQ3_XS	3.3 bpw quantization
Q3_K_S	3.41G, +1.6321 ppl @ Llama-3-8B
Q3_K_M	3.74G, +0.6569 ppl @ Llama-3-8B
Q3_K_L	4.03G, +0.5562 ppl @ Llama-3-8B
IQ4_NL	4.50 bpw non-linear quantization
IQ4_XS	4.25 bpw non-linear quantization
Q4_K	alias for Q4_K_M
Q4_K_S	4.37G, +0.2689 ppl @ Llama-3-8B
Q4_K_M	4.58G, +0.1754 ppl @ Llama-3-8B
Q5_K	alias for Q5_K_M
Q5_K_S	5.21G, +0.1049 ppl @ Llama-3-8B
Q5_K_M	5.33G, +0.0569 ppl @ Llama-3-8B
Q6_K	6.14G, +0.0217 ppl @ Llama-3-8B
Q8_0	7.96G, +0.0026 ppl @ Llama-3-8B
F16	14.00G, +0.0020 ppl @ Mistral-7B
BF16	14.00G, -0.0050 ppl @ Mistral-7B
F32	26.00G @ 7B
COPY	only copy tensors, no quantizing
EOF
}

_choice_lazy_mode() {
    printf '%s\t%s\n' \
        on 'read tensor rows from disk on demand (requires mmap)' \
        auto 'on, but only for tensors larger than 4 GiB' \
        off 'always keep tensors resident'
}

_choice_load_mode() {
    printf '%s\t%s\n' \
        auto 'mmap, unless a device does not support it' \
        none 'no special loading mode' \
        mmap 'memory-map model' \
        mlock 'keep model in RAM rather than swapping or compressing' \
        'mmap+mlock' 'mmap and keep model in RAM' \
        dio 'use DirectIO if available'
}

_choice_numa() {
    printf '%s\t%s\n' \
        distribute 'spread execution evenly over all nodes' \
        isolate 'only spawn threads on the node where execution started' \
        numactl 'use the CPU map provided by numactl'
}

_choice_target_exclude() {
    _choice_ggml_type | _argc_util_comp_multi ,
}

_choice_tensor_type() {
    _argc_util_mode_kv =
    if [[ -n "$argc__kv_prefix" ]]; then
        _choice_ggml_type
    fi
}
# <<< CHOICES
