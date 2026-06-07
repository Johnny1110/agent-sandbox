#!/bin/bash
set -e

# entrypoint.sh - agent sandbox container entrypoint

# Source shell init for the entrypoint environment
if [ -f /etc/agent-sandbox/shell-init.sh ]; then
    source /etc/agent-sandbox/shell-init.sh
fi

# Execute the provided command or default to zsh
exec "$@"
