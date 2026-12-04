#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
bash_bin=$(command -v bash)
for manager in pacman apt-get dnf yum; do
    rm -f -- "$tmp/"*
    for cmd in "$manager" timeout uname df uptime free ps ip ss getent ping curl; do
        printf '#!/bin/bash\nexit 0\n' > "$tmp/$cmd"
        chmod +x "$tmp/$cmd"
    done
    output=$(PATH="$tmp" "$bash_bin" "$root/install-deps.sh" --plan)
    case "$manager" in
        pacman) expected=openbsd-netcat;;
        apt-get) expected=netcat-openbsd;;
        *) expected=nmap-ncat;;
    esac
    [[ $output == *"Pacotes: $expected"* ]]
    [[ $output != *hping3* && $output != *service* ]]
    printf '#!/bin/bash\nexit 0\n' > "$tmp/ncat"
    chmod +x "$tmp/ncat"
    output=$(PATH="$tmp" "$bash_bin" "$root/install-deps.sh" --plan)
    [[ $output == *'[OK]'* ]]
done
printf 'Dependency planner tests passed.\n'
