#!/usr/bin/env bash
# Get missing repositories and create the environments (safe to run again).
set -euo pipefail
cd "$(dirname "$0")"

# Each repository must have its own .venv
unset UV_PROJECT_ENVIRONMENT VIRTUAL_ENV

git config --file .gitmodules --get-regexp '\.path$' | while read -r _ dir; do
    # Do not touch existing repositories, which may have work in progress
    if [[ ! -e "$dir/.git" ]]; then
        git submodule update --init -- "$dir"
    fi

    # Released environment (same as CI)
    (cd "$dir" && uv sync --frozen)
done

# Development environment (local versions of all repositories)
(cd workspace && uv sync --all-packages)
