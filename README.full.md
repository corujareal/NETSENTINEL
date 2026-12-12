<div align="center">

<img src="assets/banner.svg" alt="NETSENTINEL" width="880">

# NETSENTINEL

**Linux Server & Network Diagnostics Toolkit**

![Version](assets/hud-tech-version.svg)
![Bash](assets/hud-tech-bash.svg)
![Linux](assets/hud-tech-linux.svg)

**Know your network. Understand your server.**

[![PORTUGUÊS](assets/hud-nav-pt.svg)](#documentação-em-português) [![ENGLISH](assets/hud-nav-en.svg)](#english-guide) [![PROFILE](assets/hud-nav-profile.svg)](https://github.com/corujareal)

</div>

> **SYSTEMS & NETWORK** — Linux server health and network diagnostics / Diagnóstico de redes e servidores Linux.

---

## Documentação em português

![Português — documentação](assets/section-pt.svg)

## 01 // Visão geral

![VISÃO GERAL](assets/hud-section-01.svg)

NETSENTINEL reúne diagnósticos de servidores Linux e conectividade em um menu interativo em português e uma CLI utilizável em scripts. As consultas são somente leitura, exceto o comando explícito de reinício de serviço. Oferece instalação de dependências ausentes com confirmação explícita; não eleva privilégios sem autorização.

## 02 // Instalação

![INSTALAÇÃO](assets/hud-section-02.svg)

```bash
git clone https://github.com/corujareal/NETSENTINEL.git
cd NETSENTINEL
./netsentinel.sh --help
./netsentinel.sh doctor
./netsentinel.sh
```

Bash 4+ e GNU coreutils (timeout) são necessários para os diagnósticos; os demais comandos são opcionais conforme o módulo. Não execute toda a ferramenta como root por padrão.

### Instalação inteligente de dependências

Ao abrir o menu, o programa detecta o gerenciador de pacotes e oferece a instalação apenas se comandos de diagnóstico estiverem ausentes. Também é possível executar manualmente:

```bash
./netsentinel.sh setup --plan
./netsentinel.sh setup
```

| Família | Gerenciador | Cliente TCP |
| --- | --- | --- |
| Arch / derivados | pacman | openbsd-netcat |
| Debian / Ubuntu / derivados | apt-get | netcat-openbsd |
| Fedora / derivados | dnf | nmap-ncat |
| Sistemas RPM legados | yum | nmap-ncat |

O instalador aceita nc ou ncat já disponível. Não exige hping3 nem o comando service; usa systemctl ou OpenRC quando existentes. Não instala firewalls ou sistemas de init. Gerenciadores não reconhecidos recebem instruções manuais, sem bloquear o menu.

No Arch, mantenha o sistema atualizado (`sudo pacman -Syu`, executado conscientemente por você). O setup usa `pacman -S --needed`, sem atualizar índices isoladamente ou realizar um upgrade completo sem autorização. Se a instalação falhar, o menu continua acessível; execute doctor para conferir as capacidades restantes.

## 03 // Módulos

![MÓDULOS](assets/hud-section-03.svg)

| Comando | Função |
| --- | --- |
| health | Identidade do host, uptime, carga, RAM, discos, inodes e processos por CPU |
| network | Interfaces, rotas IPv4/IPv6 e tabela local de vizinhos |
| ports | Sockets TCP/UDP em escuta |
| services | Serviços systemd ou OpenRC |
| failed | Serviços systemd com falha |
| status SERVICO | Estado de um serviço |
| logs [SERVICO] | Até 50 entradas do journal do boot atual |
| dns HOST | Resolução via getent/NSS |
| ping HOST | Teste ICMP limitado |
| tcp HOST PORTA | Teste de conexão a um endpoint específico |
| http URL | Código HTTP e tempos DNS, conexão e total |
| firewall | Consulta local nftables, UFW ou iptables, sem modificações |
| doctor | Disponibilidade de dependências |
| setup [--plan] | Detecta e instala dependências ausentes com confirmação; --plan apenas mostra a lista |
| report | Diagnóstico local em stdout |
| restart SERVICO | Reinício com root e confirmação interativa |

## 04 // Exemplos locais

![EXEMPLOS LOCAIS](assets/hud-section-04.svg)

```bash
bash netsentinel.sh health
bash netsentinel.sh ports
bash netsentinel.sh tcp 127.0.0.1 80
bash netsentinel.sh http http://127.0.0.1:8080/
bash netsentinel.sh report > diagnostico.txt
```

Proteja o relatório: pode conter endereços, usuários, processos e outras informações internas. Consulte apenas sistemas e endpoints próprios ou autorizados. Não há varredura em massa, classificação de vulnerabilidades ou captura de credenciais.

## 05 // Comportamento e limitações

![COMPORTAMENTO E LIMITAÇÕES](assets/hud-section-05.svg)

- Comandos externos têm limite de 12 segundos, com até 2 segundos adicionais para encerramento.
- Dependências ausentes são informadas por módulo; o menu permanece utilizável. A instalação é opcional e usa os repositórios configurados no sistema.
- Alguns dados de processos, logs e firewall exigem privilégios ou grupos específicos.
- Ausência de resposta ICMP não significa que o host esteja offline.
- O teste TCP confirma somente a conexão observada. Não determina se uma porta está filtrada.
- A consulta HTTP não segue redirecionamentos nem usa proxy; códigos 4xx/5xx são mostrados, não tratados como falha de transporte.
- O cache de vizinhos não é inventário completo da rede.
- Em contêineres, Termux e sistemas sem systemd, alguns módulos não estarão disponíveis. OpenRC tem suporte parcial.
- Um timeout no reinício não garante que o serviço não tenha sido alterado: verifique seu estado antes de repetir.

## 06 // Testes

![TESTES](assets/hud-section-06.svg)

```bash
bash -n netsentinel.sh
bash -n install-deps.sh
bash tests/smoke.sh
bash tests/setup.sh
```

Os testes usam comandos simulados para validar entradas e evitar ações administrativas ou conexões externas.

---

## English guide

![English — documentation](assets/section-en.svg)

NETSENTINEL is an interactive Bash toolkit for Linux server administration, system health and network diagnostics. Its command-line interface can also be used in scripts. Diagnostic operations are read-only; package installation and service restarts require explicit confirmation.

### Installation

```bash
git clone https://github.com/corujareal/NETSENTINEL.git
cd NETSENTINEL
./netsentinel.sh --help
./netsentinel.sh setup --plan
./netsentinel.sh
```

Bash 4+ and GNU coreutils are required for diagnostic commands. On interactive startup, the application detects missing utilities and offers to install them after confirmation. Run `./netsentinel.sh setup` to launch setup manually, or `setup --plan` to inspect the package list without installing anything.

| Package manager | TCP client package |
| --- | --- |
| Pacman (Arch and derivatives) | openbsd-netcat |
| APT (Debian/Ubuntu and derivatives) | netcat-openbsd |
| DNF/YUM (RPM-based systems) | nmap-ncat |

The tool accepts either nc or ncat and does not install an init system or firewall. On Arch, keep the system fully updated; setup uses `pacman -S --needed` and does not refresh package indexes separately.

### Command reference

| Command | Function |
| --- | --- |
| health | Host information, uptime, memory, disk and processes |
| network | Interfaces, IPv4/IPv6 routes and cached neighbors |
| ports | Local TCP/UDP listening sockets |
| services / failed | Service inventory and failed systemd services |
| status SERVICE | Inspect a service |
| logs [SERVICE] | Recent journal entries |
| dns HOST / ping HOST | Name resolution and ICMP connectivity |
| tcp HOST PORT | Test a single TCP endpoint |
| http URL | HTTP status and timing |
| firewall | Read-only local firewall inspection |
| doctor / setup | Dependency inspection and optional installation |
| report | Local diagnostic report to stdout |
| restart SERVICE | Requires root and interactive confirmation |

```bash
./netsentinel.sh health
./netsentinel.sh doctor
./netsentinel.sh report > diagnostics.txt
```

The interactive interface is currently in Portuguese. Service and journal support depends on the init system and permissions; OpenRC support is partial. Missing dependencies do not block other modules. External diagnostic commands have bounded execution times. ICMP failure does not establish that a host is offline; TCP failure does not identify the exact port state. Protect diagnostic reports, which can contain internal infrastructure details. Use only on systems you own or are authorized to administer.

---

<div align="center">

**NETSENTINEL // Know your network.**

[corujareal](https://github.com/corujareal)

</div>

---

<div align="center">

**SUPPORT // DEVELOPMENT**

Apoie voluntariamente o desenvolvimento e a manutenção deste projeto. / Voluntarily support the development and maintenance of this project.

[![LivePix — Support Development](https://img.shields.io/badge/LIVEPIX-SUPPORT_DEVELOPMENT-C40233?style=for-the-badge&labelColor=101014)](https://livepix.gg/corujareal)

</div>

---

<div align="center">

[![Coruja — Observe. Understand. Adapt.](assets/footer.svg)](https://github.com/corujareal)

[Back to top / Voltar ao início](#readme)

</div>
