<div align="center">

# NETSENTINEL

<pre>
       .--------.
      / .------. \
     | /   |    \ |
     | |---+--* | |
     | \   |    / |
      \ '------' /
       '--------'
       NET // 01
</pre>

**Network & System Diagnostics Toolkit**

![Bash](https://img.shields.io/badge/Bash-101010?style=flat-square&logo=gnubash&logoColor=C40233)
![Linux](https://img.shields.io/badge/Linux-101010?style=flat-square&logo=linux&logoColor=C40233)
![CLI](https://img.shields.io/badge/interface-CLI-C40233?style=flat-square)

Previously known as IP Decoder.

</div>

---

## 01 // Overview

NetSentinel is an interactive Bash toolkit for Linux network discovery and local system diagnostics. It consolidates common utilities into a menu rather than acting as a standalone IP decoder.

The new name is used in this documentation; the repository, script filename and internal IP DECODER banner remain unchanged.

## 02 // Modules

| Menu | Module | Function |
| --- | --- | --- |
| 1 | System | Displays uptime, current directory and current user |
| 2 | Services | Restarts a selected local service and inspects processes and listening TCP ports |
| 3 | IPnet | Discovers ICMP-responsive hosts within an IPv4 /24-style range |
| 4 | Network port check | Sends TCP probes for one selected port across that range |
| 5 | HTML parsing | Extracts candidate domains from page links and resolves IPv4 addresses |
| 0 | Exit | Closes the program |

## 03 // Installation

```bash
git clone https://github.com/corujareal/ipdecoder
cd ipdecoder
chmod +x ipdecoder.sh
./ipdecoder.sh
```

The script checks dependencies and asks before installing missing packages. It recognizes APT, Pacman, DNF, YUM, Zypper and APK. Package availability varies by distribution. Linux and Bash are required; the interface is currently in Portuguese.

### Dependencies

| Utility | Purpose |
| --- | --- |
| figlet | Terminal banners |
| ping | ICMP discovery |
| hping3 | TCP probes |
| ss | Listening sockets |
| wget | HTML retrieval |
| host | DNS resolution |
| service / systemctl | Service administration |
| ps, grep, awk, cut, rm, head, mktemp | Process inspection and text/file utilities |

For manual installation, use your distribution's packages for these commands. The script can request sudo for installation, service restarts, socket inspection and TCP probes.

Manual install examples (if you skip auto‑install):

```bash
# Debian/Ubuntu
sudo apt update && sudo apt install figlet hping3 wget dnsutils iproute2 procps grep iputils-ping gawk coreutils

# Fedora
sudo dnf install figlet hping3 wget bind-utils iproute initscripts procps-ng grep iputils gawk coreutils

# Arch
sudo pacman -S figlet hping3 wget bind-tools iproute2 systemd-sysvcompat procps-ng grep iputils gawk coreutils
```

## 04 // Limitations

- IPv4-oriented, sequential discovery; the interface accepts the first three octets rather than arbitrary CIDR ranges.
- An ICMP nonresponse does not establish that a host is offline.
- A TCP response alone does not establish that a port is open; the script's response parsing is not a reliable TCP-state classifier.
- HTML extraction is text-based rather than a complete HTML parser.
- Restarting services changes local system state and may interrupt workloads.
- No runtime testing or compatibility certification is implied by this documentation.

## 05 // Responsible use

Use only on your own systems and explicitly authorized networks. Run with the minimum privileges required. Report issues or suggestions through GitHub.

---

<div align="center">

**NETSENTINEL // Know your network.**

[corujareal](https://github.com/corujareal)

</div>
