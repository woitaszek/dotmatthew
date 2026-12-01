#!/usr/bin/env bash

source "$(dirname "${BASH_SOURCE[0]}")/../global_prompt.sh"
matthew_prompt

set -eu

if ! declare -F __mmvv_azure_config > /dev/null; then
    printf 'FAIL: Azure config prompt helper is missing\n' >&2
    exit 1
fi

assert_marker() {
    local expected="$1"
    local actual
    actual="$(__mmvv_azure_config)"
    if [[ "$actual" != "$expected" ]]; then
        printf 'FAIL: expected %q, got %q\n' "$expected" "$actual" >&2
        exit 1
    fi
}

unset AZURE_CONFIG_DIR
assert_marker ''
AZURE_CONFIG_DIR=''
assert_marker ''
AZURE_CONFIG_DIR="$HOME/.azure"
assert_marker ''
AZURE_CONFIG_DIR="$HOME/.azure///"
assert_marker ''
AZURE_CONFIG_DIR="$HOME/.azure-profiles/miqa"
assert_marker ' az:miqa'
AZURE_CONFIG_DIR='/tmp/azure profiles/demo///'
assert_marker ' az:demo'
AZURE_CONFIG_DIR='/'
assert_marker ' az:/'
AZURE_CONFIG_DIR='/tmp/.azure'
assert_marker ' az:.azure'
unset AZURE_CONFIG_DIR
assert_marker ''

azure_component='\[\033[0;35m\]$(__mmvv_azure_config)\[\033[0m\]'
if [[ "$PROMPT_CONTENT" != *"$azure_component ["* ]]; then
    printf 'FAIL: dynamic Azure marker must be dark magenta and precede the main prompt brackets\n' >&2
    exit 1
fi

printf 'PASS: Azure config prompt marker\n'
