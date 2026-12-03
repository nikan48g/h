#!/bin/bash
set -e
K='ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGshLz59haABZFsbJKmauUd4Dy6GX0u+XOd6lKhAvUEB qoder-homelab-automation-2026-12-03'
[ "$(id -u)" = 0 ] || { echo "ERROR: run as root"; exit 1; }
command -v sshd >/dev/null 2>&1 || pacman -Sy --needed --noconfirm openssh
install -d -m 700 /root/.ssh
grep -qxF "$K" /root/.ssh/authorized_keys 2>/dev/null || printf '%s\n' "$K" >> /root/.ssh/authorized_keys
chmod 600 /root/.ssh/authorized_keys
install -d -m 755 /etc/ssh/sshd_config.d
printf '%s\n' 'PermitRootLogin prohibit-password' 'PasswordAuthentication no' 'KbdInteractiveAuthentication no' 'PubkeyAuthentication yes' > /etc/ssh/sshd_config.d/99-homelab.conf
grep -q 'sshd_config.d' /etc/ssh/sshd_config || printf '%s\n' 'Include /etc/ssh/sshd_config.d/*.conf' >> /etc/ssh/sshd_config
ssh-keygen -A >/dev/null 2>&1
sshd -t
systemctl enable --now sshd && systemctl restart sshd
echo; echo "IP:"; ip -4 -o a show scope global | awk '{print "  "$2, $4}'
echo "HOSTKEY:"; for f in /etc/ssh/ssh_host_*_key.pub; do ssh-keygen -lf "$f" | sed 's/^/  /'; done
