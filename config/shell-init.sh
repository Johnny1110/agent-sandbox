#!/bin/bash
# shell-init.sh - sourced by zsh at startup via /etc/zsh/zshrc drop-in
# Provides runtime environment setup for the agent sandbox.

# Ensure ~/.local/bin is in PATH
export PATH="$HOME/.local/bin:$HOME/go/bin:/usr/local/go/bin:$PATH"

# History persistence via mounted volume
if [ -d /commandhistory ]; then
    export HISTFILE=/commandhistory/.zsh_history
fi

# Source user shell.d overrides if they exist
if [ -d "$HOME/.config/agent-sandbox/shell.d" ]; then
    for f in "$HOME/.config/agent-sandbox/shell.d"/*.sh; do
        [ -r "$f" ] && source "$f"
    done
fi
