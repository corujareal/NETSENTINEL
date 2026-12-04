#!/usr/bin/env bash
# NETSENTINEL | Linux server and network diagnostics
set -u
set -o pipefail

VERSION=2.0.1
RED='' RESET=''
if [[ -t 1 && -z ${NO_COLOR+x} ]]; then RED=$'\033[38;5;196m'; RESET=$'\033[0m'; fi
title() { printf '\n%s// %s%s\n' "$RED" "$*" "$RESET"; }
warn() { printf '[!] %s\n' "$*" >&2; }
has() { command -v "$1" >/dev/null 2>&1; }
invalid() { warn "$*"; return 2; }
run() {
    if ! has "$1"; then warn "Dependência ausente: $1"; return 127; fi
    if ! has timeout; then warn 'Instale timeout (GNU coreutils).'; return 127; fi
    local rc=0
    timeout -k 2s 12s "$@" || rc=$?
    if (( rc != 0 )); then warn "$1 retornou $rc (124 = timeout)."; fi
    return "$rc"
}
valid_unit() { [[ $1 =~ ^[a-zA-Z0-9][a-zA-Z0-9_.@-]{0,127}$ ]]; }
valid_host() {
    [[ ${#1} -le 253 ]] || return 1
    if [[ $1 == *:* ]]; then [[ $1 =~ ^[a-fA-F0-9:][a-fA-F0-9:.]*$ ]]
    else [[ $1 =~ ^[a-zA-Z0-9]([a-zA-Z0-9.-]*[a-zA-Z0-9.])?$ ]]; fi
}
valid_port() { [[ $1 =~ ^[0-9]{1,5}$ ]] && (( 10#$1 >= 1 && 10#$1 <= 65535 )); }
valid_url() { [[ $1 =~ ^https?://[a-zA-Z0-9\[][^[:space:][:cntrl:]@]*$ ]] && [[ ${#1} -le 2048 ]]; }

health() {
    local rc=0
    title 'HOST / IDENTIDADE'; run uname -n || rc=1; run uname -srmo || rc=1
    run uptime || rc=1
    title 'MEMÓRIA'; run free -h || rc=1
    title 'DISCO E INODES'; run df -hT -l || rc=1; run df -i -l || rc=1
    title 'CPU / PROCESSOS'; run ps -eo pid,user,pcpu,pmem,comm --sort=-pcpu || rc=1
    return "$rc"
}
network() {
    local rc=0
    title 'INTERFACES'; run ip -brief address || rc=1
    title 'ROTAS'; run ip route show || rc=1; run ip -6 route show || rc=1
    title 'VIZINHOS EM CACHE'; run ip neigh show || rc=1
    return "$rc"
}
ports() { title 'SOCKETS LOCAIS TCP/UDP'; run ss -lntup; }
services() {
    title 'SERVIÇOS LOCAIS'
    if has systemctl; then run systemctl --no-pager --plain list-units --type=service --all
    elif has rc-status; then run rc-status
    else warn 'Gerenciador de serviços não disponível.'; return 127; fi
}
failed() {
    title 'SERVIÇOS COM FALHA'
    run systemctl --no-pager --plain --failed --type=service
}
service_status() {
    valid_unit "$1" || { invalid 'Nome de serviço inválido.'; return 2; }
    title "STATUS / $1"
    if has systemctl; then run systemctl --no-pager status -- "$1"
    elif has rc-service; then run rc-service "$1" status
    else warn 'Gerenciador de serviços não disponível.'; return 127; fi
}
restart_service() {
    valid_unit "$1" || { invalid 'Nome de serviço inválido.'; return 2; }
    [[ -t 0 ]] || { invalid 'Reinício exige um terminal interativo.'; return 2; }
    (( EUID == 0 )) || { warn 'Execute explicitamente como administrador se necessário.'; return 1; }
    local answer
    printf 'Reiniciar %s pode interromper o servidor. Digite REINICIAR: ' "$1"
    IFS= read -r answer || return 1
    [[ $answer == REINICIAR ]] || { warn 'Cancelado.'; return 1; }
    if has systemctl; then run systemctl restart -- "$1"
    elif has rc-service; then run rc-service "$1" restart
    else warn 'Gerenciador de serviços não disponível.'; return 127; fi
}
logs() {
    title 'LOGS RECENTES / BOOT ATUAL'
    if [[ $# -eq 1 ]]; then
        valid_unit "$1" || { invalid 'Nome de serviço inválido.'; return 2; }
        run journalctl --no-pager -b -n 50 -u "$1"
    else run journalctl --no-pager -b -n 50 -p warning; fi
}
dns_check() {
    valid_host "$1" || { invalid 'Hostname ou endereço inválido.'; return 2; }
    title 'RESOLUÇÃO DNS/NSS'; run getent ahosts "$1"
}
ping_check() {
    valid_host "$1" || { invalid 'Hostname ou endereço inválido.'; return 2; }
    title 'CONECTIVIDADE ICMP'; run ping -c 3 -W 2 -- "$1"
}
tcp_check() {
    valid_host "$1" && valid_port "$2" || { invalid 'Host ou porta inválida.'; return 2; }
    title 'TESTE TCP / ENDPOINT ÚNICO'
    local client=nc
    if ! has nc && has ncat; then client=ncat; fi
    if run "$client" -z -w 3 "$1" "$((10#$2))"; then printf '[+] Conexão TCP estabelecida.\n'
    else warn 'Conexão não estabelecida; causa indeterminada.'; return 1; fi
}
http_check() {
    valid_url "$1" || { invalid 'Informe URL HTTP(S) sem espaços ou credenciais.'; return 2; }
    title 'SAÚDE HTTP(S)'
    run curl -q --globoff --proto '=http,https' --connect-timeout 4 --max-time 10 \
      --noproxy '*' --silent --show-error --output /dev/null \
      --write-out 'HTTP %{http_code}\nDNS %{time_namelookup}s\nConexão %{time_connect}s\nTotal %{time_total}s\n' -- "$1"
}
firewall() {
    title 'FIREWALL LOCAL / SOMENTE LEITURA'
    if has nft; then run nft list ruleset
    elif has ufw; then run ufw status verbose
    elif has iptables; then run iptables -S
    else warn 'Nenhuma ferramenta de firewall encontrada.'; return 127; fi
}
doctor() {
    title 'DEPENDÊNCIAS E CAPACIDADES'
    local cmd missing=0
    for cmd in timeout uname uptime free df ps ip ss systemctl rc-status rc-service journalctl getent ping nc ncat curl nft ufw iptables; do
        if has "$cmd"; then printf '[OK] %s\n' "$cmd"
        else printf '[--] %s (opcional, exceto timeout)\n' "$cmd"; fi
    done
    if has nc || has ncat; then printf '[OK] Cliente TCP disponível.\n'; else printf '[--] Cliente TCP ausente (nc/ncat).\n'; fi
    has timeout || missing=1
    return "$missing"
}
report() {
    local rc=0
    title "NETSENTINEL $VERSION / RELATÓRIO LOCAL"
    printf 'Atenção: o relatório pode conter informações internas.\n'
    health || rc=1; network || rc=1; ports || rc=1
    return "$rc"
}
setup_deps() {
    local dir
    dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || return 1
    bash "$dir/install-deps.sh" "$@"
}
help_text() {
    cat <<'HELP'
NETSENTINEL — Linux Server & Network Toolkit
Uso: netsentinel.sh [comando] [argumentos]
  health               CPU, memória, carga, discos e processos
  network              interfaces, rotas e vizinhos em cache
  ports                sockets TCP/UDP locais
  services             lista de serviços
  failed               serviços systemd com falha
  status SERVICO       status de um serviço
  logs [SERVICO]       últimas 50 entradas de log
  dns HOST             resolução de um host
  ping HOST            conectividade ICMP
  tcp HOST PORTA       teste de conexão a um único endpoint
  http URL             status e latência HTTP(S)
  firewall             regras/status do firewall local
  doctor               dependências disponíveis
  setup                instalar dependências ausentes (com confirmação)
  setup --plan         mostrar pacotes sem instalar
  report               relatório local para stdout
  restart SERVICO      exige root e confirmação interativa
  --help | --version
Sem argumentos: menu interativo.
HELP
}
dispatch() {
    local cmd=$1; shift
    case "$cmd" in
        health|network|ports|services|failed|firewall|doctor|report)
            [[ $# -eq 0 ]] || { invalid 'Argumentos inesperados.'; return 2; }
            "$cmd" ;;
        status|restart|dns|ping|http)
            [[ $# -eq 1 ]] || { invalid 'Informe exatamente um argumento.'; return 2; }
            case "$cmd" in
                status) service_status "$1";; restart) restart_service "$1";;
                dns) dns_check "$1";; ping) ping_check "$1";; http) http_check "$1";;
            esac ;;
        tcp)
            [[ $# -eq 2 ]] || { invalid 'Informe host e porta.'; return 2; }
            tcp_check "$1" "$2" ;;
        logs)
            [[ $# -le 1 ]] || { invalid 'Informe no máximo um serviço.'; return 2; }
            logs "$@" ;;
        setup)
            if [[ $# -eq 0 ]]; then setup_deps --install
            elif [[ $# -eq 1 && $1 == --plan ]]; then setup_deps --plan
            else invalid 'Uso: setup [--plan]'; fi ;;
        --help|-h) help_text ;;
        --version|-V) printf 'NETSENTINEL %s\n' "$VERSION" ;;
        *) invalid "Comando desconhecido: $cmd";;
    esac
}
menu() {
    local op arg port cmd
    while true; do
        title "NETSENTINEL $VERSION"
        printf '%s\n' '01 Saúde do servidor' '02 Interfaces e rotas' '03 Portas locais' \
          '04 Serviços' '05 Serviços com falha' '06 Status de serviço' '07 Logs recentes' \
          '08 DNS' '09 Ping' '10 Teste TCP' '11 Saúde HTTP(S)' '12 Firewall' \
          '13 Doctor' '14 Relatório' '15 Reiniciar serviço' '16 Instalar dependências' '00 Sair'
        printf 'Selecione: '; IFS= read -r op || return 0
        case "$op" in
            0|00) return 0;;
            1|01) health;; 2|02) network;; 3|03) ports;; 4|04) services;; 5|05) failed;;
            6|06|8|08|9|09|11|15)
                case "$op" in 6|06) cmd=status;; 8|08) cmd=dns;; 9|09) cmd=ping;; 11) cmd=http;; 15) cmd=restart;; esac
                printf 'Argumento: '; IFS= read -r arg || return 0
                dispatch "$cmd" "$arg";;
            7|07) printf 'Serviço (Enter para avisos gerais): '; IFS= read -r arg || return 0
                if [[ -n $arg ]]; then logs "$arg"; else logs; fi;;
            10) printf 'Host: '; IFS= read -r arg || return 0
                printf 'Porta: '; IFS= read -r port || return 0; tcp_check "$arg" "$port";;
            12) firewall;; 13) doctor;; 14) report;; 16) setup_deps --install;; *) warn 'Opção inválida.';;
        esac
        printf '\nEnter para continuar... '; IFS= read -r arg || return 0
    done
}
if [[ $# -eq 0 ]]; then
    if [[ -t 0 ]]; then setup_deps --offer || :; menu; else help_text; fi
else dispatch "$@"; fi
