THE PIPE — Final Stat Sheet (v2, 28 Nov 2026)

Item	Value
Architecture	WARP DNS-only + MB VPN WireGuard (sole TUN) + Pipe (app-level, parallel)
Layers	5 ciphers. 3 entities. No plaintext visible to any single party.
PC → Internet	MB VPN WireGuard (ChaCha20) → MB Zurich (ChaCha20) → Internet
Pipe (parallel)	Clash 7890 → SSH 1080 → CF Tunnel (TLS) → VPS → MB Zurich (ChaCha20) → Internet

The 5 layers:

#	Layer	Cipher	Protects
1	WARP DNS-only	ChaCha20-Poly1305 (WireGuard)	DNS queries → Cloudflare Swiss edge
2	MB VPN WireGuard	ChaCha20-Poly1305	All non-DNS traffic → Zurich
3	SSH	Encrypted (ed25519 key)	PC → VPS
4	CF Tunnel	TLS 1.3	PC → VPS (port 22 dark)
5	MB Zurich	ChaCha20-Poly1305	VPS → Internet

Key design principle:

ONE TUN adapter on PC (MB VPN WireGuard). WARP is DNS-only. No conflict. No kill switch cascade.
Pipe is app-level. Clash is a local proxy. SSH is SOCKS5. CF Tunnel is TLS. None need a TUN. They coexist with MB VPN.
DNS is independent. WARP resolves through Cloudflare's backbone. If VPS dies, DNS still works. If MB VPN dies, DNS still works.
VPS:

Item	Value
IP	130.162.186.114
Location	Slough, UK
Provider	Oracle Cloud Always Free A1 (2 OCPU, 12GB)
OS	Ubuntu 26.04.1 LTS, kernel 7.0.0-1015-oracle
Open ports	ZERO
Firewall	UFW deny-in. ICMP blocked. Fail2ban active
DNS	1.1.1.1 (immutable, chattr +i)
Tunnel	Cloudflare Tunnel (ssh.unitybeing.xyz). 4 edges
MB VPN	ch-zrh-2. Endpoint 85.155.182.248. Split-default routing. Systemd + cron watchdog
Backup	95KB tar. 30-min rebuild.

PC side:

Item	Value
OS	Windows 10 IoT 2021, Build 19044.7846, fully patched
WARP	DNS-only. WireGuard. 1.1.1.1. Family filter off
MB VPN	WireGuard. Sole TUN. Auto-start ON
Clash	Verge. Mixed-port 7890. Auto Launch. DIRECT rule for unitybeing.xyz
SSH	-D 1080 -N -C. Bat file loop (5s). Domain-based
cloudflared	C:\cloudflared.exe. ProxyCommand in SSH config
Keepalive	ping -n 26 127.0.0.1 (25s WARP session keep)

Self-heal:

End	Mechanism	Gap
PC (SSH)	Bat file loop	5s
VPS (cloudflared)	systemd Restart=always	5s
VPS (mbvpn)	Cron watchdog */5	5min

Leak test:

Check	Result
ipleak IP	85.155.182.248 (Zurich, HostHatch)
ipleak IPv6	2a0e:dc0:...:248 (Zurich, HostHatch)
DNS	Cloudflare ×4. Zero PT. Zero MEO
WebRTC	Silent
Forwarded IP	None

Corp blindness:

Party	Sees	Can't see
Cloudflare (WARP DNS)	Encrypted DNS queries to 1.1.1.1	Content, browsing, PT origin
Cloudflare (Tunnel)	Encrypted packets to own tunnel	SSH payload, browsing
Oracle (VPS)	Packet sizes, timing	Content (SSH + MB encrypt)
Malwarebytes (Zurich)	Encrypted traffic from VPS IP + PC IP	Content, PT origin
Destination servers	Traffic from Zurich IP	PT IP, VPS IP, MEO, VPS IP

Single point of failure:

Oracle stops the instance. Mitigation: 95KB tar → 30-min rebuild. WARP DNS + MB VPN keep PC online. Only VPS-side MB Zurich exit is lost.

Cost:

Item	Cost
Oracle	Free (PAYG, €1 alert)
Domain	$12.30/yr (Cloudflare Registrar, WHOIS privacy)
MB Premium	Subscription
WARP	Free
Cloudflare Tunnel	Free

50/50 split:

Two VPS. Two pipes. Two hands. Cut one thread, the other holds.

Rebuild time: 30 minutes.

