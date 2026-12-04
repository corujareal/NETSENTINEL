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
       NET // 02
</pre>

**Linux Server & Network Diagnostics Toolkit**

![Version](https://img.shields.io/badge/version-2.0.1-C40233?style=flat-square)
![Bash](https://img.shields.io/badge/Bash-101010?style=flat-square&logo=gnubash&logoColor=C40233)
![Linux](https://img.shields.io/badge/Linux-101010?style=flat-square&logo=linux&logoColor=C40233)

**Know your network. Understand your server.**

</div>

---

## 01 // Visão geral

NETSENTINEL reúne diagnósticos de servidores Linux e conectividade em um menu interativo em português e uma CLI utilizável em scripts. As consultas são somente leitura, exceto o comando explícito de reinício de serviço. Oferece instalação de dependências ausentes com confirmação explícita; não eleva privilégios sem autorização.

## 02 // Instalação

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

```bash
bash netsentinel.sh health
bash netsentinel.sh ports
bash netsentinel.sh tcp 127.0.0.1 80
bash netsentinel.sh http http://127.0.0.1:8080/
bash netsentinel.sh report > diagnostico.txt
```

Proteja o relatório: pode conter endereços, usuários, processos e outras informações internas. Consulte apenas sistemas e endpoints próprios ou autorizados. Não há varredura em massa, classificação de vulnerabilidades ou captura de credenciais.

## 05 // Comportamento e limitações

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

```bash
bash -n netsentinel.sh
bash -n install-deps.sh
bash tests/smoke.sh
bash tests/setup.sh
```

Os testes usam comandos simulados para validar entradas e evitar ações administrativas ou conexões externas.

---

<div align="center">

**NETSENTINEL // Know your network.**

[corujareal](https://github.com/corujareal)

</div>
