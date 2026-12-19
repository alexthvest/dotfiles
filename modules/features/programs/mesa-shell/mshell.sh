#!/usr/bin/env bash
set -euo pipefail

shell() {
  exec quickshell --path "$MESA_SHELL_CONFIG" "$@"
}

case "${1:-}" in
  run) shift; shell "$@" ;;
  ipc|log|kill) shell "$@" ;;
  dmenu)
    if (($# == 1)); then
      sock="${XDG_RUNTIME_DIR:?}/mesa-shell-dmenu.sock"
      [[ -S $sock ]] || { echo "mesa-shell is not running" >&2; exit 1; }
      { cat; printf '\0'; } | socat -t 86400 - "UNIX-CONNECT:$sock,shut-none"
    else
      shell ipc call "$@"
    fi
    ;;
  ""|-h|--help)
    cat <<'EOF'
Usage: mshell run [quickshell options]
       mshell ipc <command> [arguments]
       mshell log [options]
       mshell kill
       mshell dmenu [open|close|toggle]
       mshell <target> <function> [arguments]
EOF
    ;;
  *) shell ipc call "$@" ;;
esac
