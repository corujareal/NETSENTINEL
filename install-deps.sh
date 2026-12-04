#!/usr/bin/env bash
# NETSENTINEL | Dependency setup
set -u
set -o pipefail
has() { command -v "$1" >/dev/null 2>&1; }
manager=''
if has pacman; then manager=pacman
elif has apt-get; then manager=apt
elif has dnf; then manager=dnf
elif has yum; then manager=yum
else manager=unsupported; fi

packages=()
missing=()
add() {
    local p
    for p in "${packages[@]}"; do [[ $p == "$1" ]] && return 0; done
    packages+=("$1")
}
need() {
    local cmd=$1 pkg=$2
    if ! has "$cmd"; then missing+=("$cmd"); [[ -z $pkg ]] || add "$pkg"; fi
}
collect() {
    packages=(); missing=()
    local proc='' route='' netcat='' resolver='' core='' ping='' curlpkg=''
    case "$manager" in
        pacman) proc=procps-ng; route=iproute2; netcat=openbsd-netcat; resolver=glibc;;
        apt) proc=procps; route=iproute2; netcat=netcat-openbsd; resolver=libc-bin;;
        dnf|yum) proc=procps-ng; route=iproute; netcat=nmap-ncat; resolver=glibc-common;;
    esac
    if [[ $manager != unsupported ]]; then core=coreutils; ping=iputils; curlpkg=curl; [[ $manager != apt ]] || ping=iputils-ping; fi
    need timeout "$core"; need uname "$core"; need df "$core"
    need uptime "$proc"; need free "$proc"; need ps "$proc"
    need ip "$route"; need ss "$route"; need getent "$resolver"; need ping "$ping"
    if ! has nc && ! has ncat; then missing+=(nc/ncat); [[ -z $netcat ]] || add "$netcat"; fi
    need curl "$curlpkg"
}
mode=${1:---offer}
case "$mode" in --offer|--plan|--install) ;; *) printf 'Uso: install-deps.sh [--offer|--plan|--install]\n' >&2; exit 2;; esac
[[ $# -le 1 ]] || exit 2
collect
if (( ${#missing[@]} == 0 )); then
    [[ $mode == --offer ]] || printf '[OK] Dependências de diagnóstico disponíveis.\n'
    exit 0
fi
printf '[!] Comandos ausentes: %s\n' "${missing[*]}"
if [[ $manager == unsupported ]]; then
    printf '[!] Gerenciador não suportado. Instale os equivalentes manualmente; o menu continua disponível.\n' >&2
    exit 1
fi
printf 'Gerenciador: %s\nPacotes: %s\n' "$manager" "${packages[*]}"
[[ $mode != --plan ]] || exit 0
if [[ ! -t 0 ]]; then
    printf '[!] Instalação requer um terminal interativo.\n' >&2
    exit 1
fi
if [[ $manager == pacman ]]; then
    printf '%s\n' 'Arch: mantenha o sistema atualizado antes de instalar. Não será executado pacman -Sy nem upgrade automático.'
fi
printf 'Instalar somente os pacotes necessários? [s/N] '
IFS= read -r answer || exit 1
[[ $answer == s || $answer == S ]] || { printf 'Instalação ignorada.\n'; exit 1; }
prefix=()
if (( EUID != 0 )); then
    has sudo || { printf '[!] sudo ausente; execute o instalador como administrador, se autorizado.\n' >&2; exit 1; }
    prefix=(sudo)
fi
case "$manager" in
    pacman) "${prefix[@]}" pacman -S --needed -- "${packages[@]}";;
    apt) "${prefix[@]}" apt-get install -- "${packages[@]}";;
    dnf|yum) "${prefix[@]}" "$manager" install -- "${packages[@]}";;
esac
rc=$?
if (( rc != 0 )); then
    printf '[!] Instalação falhou (código %s). Confira repositórios e atualização do sistema.\n' "$rc" >&2
    exit "$rc"
fi
hash -r
collect
if (( ${#missing[@]} != 0 )); then
    printf '[!] Ainda ausentes: %s. Instale manualmente ou use os módulos disponíveis.\n' "${missing[*]}" >&2
    exit 1
fi
printf '[OK] Dependências de diagnóstico disponíveis.\n'
