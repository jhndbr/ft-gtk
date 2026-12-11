#!/usr/bin/env bash
# Wrapper de terminal para Sway usando Kitty.
# Traduce flags cortos (-a/--app-id, -T/--title, -D/--working-directory) a los equivalentes de Kitty.

kitty_args=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        -a|--app-id)
            kitty_args+=(--class "$2")
            shift 2
            ;;
        --app-id=*)
            kitty_args+=(--class "${1#*=}")
            shift
            ;;
        -T|--title)
            kitty_args+=(--title "$2")
            shift 2
            ;;
        --title=*)
            kitty_args+=(--title "${1#*=}")
            shift
            ;;
        -D|--working-directory)
            kitty_args+=(--directory "$2")
            shift 2
            ;;
        --working-directory=*)
            kitty_args+=(--directory "${1#*=}")
            shift
            ;;
        --)
            shift
            break
            ;;
        -*)
            kitty_args+=("$1")
            shift
            ;;
        *)
            break
            ;;
    esac
done

exec kitty "${kitty_args[@]}" "$@"
