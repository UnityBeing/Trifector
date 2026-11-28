#!/bin/bash
# Trifecta VPS Setup - Run on fresh Oracle A1 (Ubuntu 24.04+)
# Zero open ports. UFW deny-in. Fail2ban. Cloudflare Tunnel. MB VPN. Cron watchdog.

set -e

# DNS (immutable)
cat > /etc/netplan/01-static.yaml <<EOF
network:
  version: 2
  ethernets:
    enp1s0:
      nameservers:
        addresses: [1.1.1.1]
EOF
netplan apply
chattr +i /etc/netplan/01-static.yaml

# UFW
ufw default deny incoming
ufw default allow outgoing
ufw --force enable

# Fail2ban
apt update && apt install -y fail2ban
systemctl enable fail2ban

# Cloudflared
curl -L https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-arm64 -o /usr/local/bin/cloudflared
chmod +x /usr/local/bin/cloudflared
cloudflared service install
# (Run 'cloudflared tunnel login' + 'cloudflared tunnel create vps-ssh' manually)

# MB VPN (Homebrew ARM64)
# Install Homebrew, then: brew install mbvpn
# Configure: mbvpn login (code)
# Create systemd service + cron watchdog

# Cron watchdog
cat > /home/ubuntu/mbvpn-watchdog.sh <<'WATCHDOG'
#!/bin/bash
if ! pgrep -f "mbvpn" > /dev/null; then
    /home/linuxbrew/.linuxbrew/bin/mbvpn connect
fi
WATCHDOG
chmod +x /home/ubuntu/mbvpn-watchdog.sh
(crontab -l 2>/dev/null; echo "*/5 * * * * /home/ubuntu/mbvpn-watchdog.sh") | crontab -

echo "Setup complete. Zero open ports. UFW active. Fail2ban active."   
