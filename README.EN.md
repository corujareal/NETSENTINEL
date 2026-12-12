<div align="center">

[![English](assets/readme-lang/en.svg)](README.EN.md) [![Português](assets/readme-lang/pt.svg)](README.PT-BR.md)

<img src="assets/banner.svg" width="880" alt="NETSENTINEL">

# NETSENTINEL

**Linux server and network diagnostics**

[![MIT](assets/readme-lang/license.svg)](LICENSE)

![English documentation](assets/readme-lang/entry-en.svg)

[Language menu](README.md)

</div>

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

### Operational boundaries and tests

- External commands time out after 12 seconds, with up to 2 additional seconds for termination.
- Missing dependencies are reported by module; setup is optional and uses configured repositories. Unsupported package managers receive manual instructions. No hping3 or service command is required.
- Some process, journal and firewall information requires appropriate permissions. Do not run the entire toolkit as root by default.
- HTTP checks do not follow redirects or use proxies; 4xx/5xx statuses are displayed. Cached neighbors are not a complete inventory.
- Containers, Termux and systems without systemd may lack modules; OpenRC support is partial. A restart timeout does not prove that service state is unchanged.

```bash
bash -n netsentinel.sh
bash -n install-deps.sh
bash tests/smoke.sh
bash tests/setup.sh
```

Tests use mocked commands to avoid administrative actions and external connections.

---

## License

Original project code is licensed under [MIT](LICENSE). See the scope notice: [NOTICE](NOTICE).

<div align="center">

[Support development](https://livepix.gg/corujareal) · [Coruja](https://github.com/corujareal) · [Language menu](README.md)

<img src="assets/footer.svg" width="880" alt="Coruja">

</div>
