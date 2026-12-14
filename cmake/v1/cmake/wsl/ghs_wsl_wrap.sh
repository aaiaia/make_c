#!/usr/bin/env bash
#
# Run a Windows GHS tool (ccrh850.exe, gsrec.exe, ax.exe) from WSL.
#
# The GHS tools are Windows programs and cannot open Linux paths such as
# /home/user/... . This wrapper converts every Linux path argument (and the
# paths inside response files) to a Windows path and then runs the real tool.
#
# The WSL toolchain file (cmake/ghs-rh850-wsl.cmake) creates links named after
# the tools (ccrh850.exe -> this script) in the build directory, next to a file
# 'ghs_root.txt' that holds the real GHS directory as a WSL path
# (e.g. /mnt/c/ghs/comp_202614).

TOOL_DIR="$(cd "$(dirname "$0")" && pwd)"   # link location, not this script
TOOL_NAME="$(basename "$0")"
read -r GHS_ROOT < "$TOOL_DIR/ghs_root.txt"
REAL_TOOL="$GHS_ROOT/$TOOL_NAME"

# Linux path -> Windows path.
#   /mnt/c/dir/file -> C:\dir\file
#   /home/user/file -> \\wsl.localhost\<distro>\home\user\file
to_win() {
    local p="$1"
    if [[ "$p" =~ ^/mnt/([a-zA-Z])(/.*)?$ ]]; then
        local drive="${BASH_REMATCH[1]^^}" rest="${BASH_REMATCH[2]}"
        rest="${rest//\//\\}"
        printf '%s:%s' "$drive" "${rest:-\\}"
    elif [ -n "$WSL_DISTRO_NAME" ]; then
        printf '\\\\wsl.localhost\\%s%s' "$WSL_DISTRO_NAME" "${p//\//\\}"
    else
        wslpath -w "$p"
    fi
}

# Convert one argument. Options glued to a path: -I/path -L/path -o/path -map=/path
convert() {
    local a="$1"
    if [[ "$a" =~ ^(-I|-L|-o|-map=)?(/.*)$ ]]; then
        printf '%s%s' "${BASH_REMATCH[1]}" "$(to_win "${BASH_REMATCH[2]}")"
    else
        printf '%s' "$a"
    fi
}

temps=()
cleanup() { [ ${#temps[@]} -gt 0 ] && rm -f "${temps[@]}"; }
trap cleanup EXIT

args=()
for a in "$@"; do
    if [[ "$a" == @* && -f "${a:1}" ]]; then
        # Response file: split like the shell (xargs honours quotes), convert, write a copy.
        tmp="$(mktemp "$TOOL_DIR/rsp.XXXXXX")"
        temps+=("$tmp")
        while IFS= read -r -d '' t; do
            convert "$t"
            printf '\n'
        done < <(xargs -a "${a:1}" printf '%s\0') > "$tmp"
        args+=("@$(to_win "$tmp")")
    else
        args+=("$(convert "$a")")
    fi
done

depfile=""
prev=""
for a in "$@"; do
    [ "$prev" = "-MF" ] && depfile="$a"
    prev="$a"
done

"$REAL_TOOL" "${args[@]}"
rc=$?

# Depfile written by the Windows compiler -> Linux paths for Ninja.
if [ $rc -eq 0 ] && [ -n "$depfile" ] && [ -f "$depfile" ]; then
    sed -i -e 's#\\\\wsl\.localhost\\[^\\]*\\#/#g' \
           -e 's#\b\([A-Za-z]\):\\#/mnt/\L\1\E/#g' \
           -e 's#\\\([^[:space:]]\)#/\1#g' \
           -e 's#\r$##' "$depfile"
fi
exit $rc
