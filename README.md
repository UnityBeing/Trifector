Search powered by [Brave Search API](https://brave.com/search/api/)

# Trifecta

5-cipher anonymous pipe. Zero open ports. Self-healing. 30-minute rebuild.

## Architecture

PC → WARP DNS (ChaCha20) → MB WireGuard (ChaCha20) → MB Zurich (ChaCha20) → Internet
PC → Clash 7890 → SSH 1080 → CF Tunnel (TLS) → VPS → MB Zurich (ChaCha20) → Internet

| # | Layer | Cipher | Role |
|---|-------|--------|------|
| 1 | WARP DNS-only | ChaCha20-Poly1305 | Encrypted DNS (independent) |
| 2 | MB VPN WireGuard | ChaCha20-Poly1305 | PC exit → Zurich |
| 3 | SSH | ed25519 | PC → VPS |
| 4 | Cloudflare Tunnel | TLS 1.3 | PC → VPS (port 22 dark) |
| 5 | MB Zurich | ChaCha20-Poly1305 | VPS → Internet |

## Key Design

- **ONE TUN adapter on PC** (MB VPN WireGuard). WARP is DNS-only. No conflict.
- **Pipe is app-level.** Clash (proxy) + SSH (SOCKS5) + CF Tunnel (TLS). No TUN needed.
- **DNS is independent.** WARP resolves via Cloudflare backbone. If VPS dies, DNS survives.
- **Zero open ports.** UFW deny-in. Port 22 dark. Cloudflare Tunnel inbound.
- **Self-heal both ends.** Bat file (5s) + cloudflared Restart=always (5s) + mbvpn cron (5min).

## Threat Model

| Party | Sees | Can't see |
|-------|------|----------|
| Cloudflare (DNS) | Encrypted DNS queries | Content, PT origin |
| Cloudflare (Tunnel) | Encrypted packets | SSH payload, browsing |
| Oracle (VPS) | Packet size, timing | Content |
| Malwarebytes (Zurich) | Encrypted traffic from VPS+PC IP | Content, PT origin |
| Destination | Traffic from Zurich IP | PT IP, VPS IP |

## Requirements

- Windows 10/11 (IoT LTSC recommended)
- Oracle Cloud Always Free A1 (2 OCPU, 12GB)
- Cloudflare account (free) + domain
- Malwarebytes Premium (Zurich exit)
- WARP (free)
- Clash Verge (free)
- cloudflared (free)

## Quick Start

1. Provision Oracle A1 instance (ARM64, Ubuntu 24.04+)
2. Run `vps-setup.sh` on the VPS
3. Create Cloudflare Tunnel → point to VPS
4. Install WARP (DNS-only mode) + MB VPN + Clash Verge on PC
5. Run `trifecta.bat` on PC
6. Verify: ipleak.net → should show Zurich IP, Cloudflare DNS, zero home ISP

## Files

| File | Purpose |
|------|---------|
| `trifecta.bat` | PC-side SSH loop + WARP route (self-healing) |
| `clash-config.yaml` | Clash Verge rules |
| `ssh-config` | SSH client config (ProxyCommand via cloudflared) |
| `vps-setup.sh` | Full VPS hardening (UFW, fail2ban, netplan, cloudflared, mbvpn, cron) |
| `hardening.bat` | Windows IoT LTSC hardening (services, registry, tasks) |
| `feather.bat` | Low latency stack (DPC, scheduler, interrupt affinity) |
| `THREAT_MODEL.md` | Full corp blindness analysis |

## License

MIT. Use it, fork it, break it. No warranty. No support. You are the hand.
