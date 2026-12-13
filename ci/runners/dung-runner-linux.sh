#!/bin/bash
# Dung runner GitHub Actions cho locphamnguyen/Zshot (nhan zshot-ci) tren may nay.
# Doc token dang ky tu stdin (khong in ra). Khong dung runner/nhan/thu muc cua zcrm/zprofile/andinh.
set -euo pipefail
read -r TOKEN
TOKEN=${TOKEN//[$'\r\n ']/}
HOST=$(hostname -s | tr 'A-Z' 'a-z')
U=ghrunner-zshot
D=/home/$U/actions-runner
VER=2.338.2
BK=/root/backups/zshot-runner-$(date +%Y%m%d-%H%M%S)

# 1) sao luu trang thai truoc khi doi
mkdir -p "$BK"
ls -la /etc/systemd/system > "$BK/systemd-system.txt"
getent group docker > "$BK/group-docker.txt"
getent passwd > "$BK/passwd.txt"
echo "sao luu: $BK"

# 2) user thuong, vao nhom docker nhu cac runner khac tren may
id $U >/dev/null 2>&1 || useradd -m -s /bin/bash $U
usermod -aG docker $U

# 3) slice rieng cua Zshot: tran nho, uu tien thap (khong dung zcrmci.slice)
cat > /etc/systemd/system/zshotci.slice <<'EOF'
[Unit]
Description=CI Zshot (locphamnguyen/Zshot) - tran 2 nhan / 4 GB, uu tien thap
Before=slices.target
[Slice]
CPUAccounting=yes
CPUQuota=200%
CPUWeight=20
MemoryAccounting=yes
MemoryHigh=3584M
MemoryMax=4G
MemorySwapMax=1G
IOAccounting=yes
IOWeight=20
TasksMax=2048
EOF

# 4) runner
if [ ! -x "$D/config.sh" ]; then
  TGZ=/home/$U/actions-runner-linux-x64-$VER.tar.gz
  [ -f "$TGZ" ] || curl -fsSL -o "$TGZ" "https://github.com/actions/runner/releases/download/v$VER/actions-runner-linux-x64-$VER.tar.gz"
  mkdir -p "$D" && tar -xzf "$TGZ" -C "$D" && rm -f "$TGZ"
  chown -R $U:$U /home/$U
fi
if [ ! -f "$D/.runner" ]; then
  sudo -u $U -H bash -c "cd '$D' && ./config.sh --unattended --url https://github.com/locphamnguyen/Zshot \
    --token '$TOKEN' --name 'zshot-$HOST' --labels zshot-ci --work _work --replace" | grep -v -i token
fi
unset TOKEN
cd "$D"
UNIT=$(cat .service 2>/dev/null || true)
if [ -z "$UNIT" ]; then ./svc.sh install $U >/dev/null; UNIT=$(cat .service); fi

# 5) drop-in: slice rieng, nice/ionice thap, mau zcrm#514 (KillMode=mixed + chan listener trung)
mkdir -p "/etc/systemd/system/$UNIT.d"
cat > "/etc/systemd/system/$UNIT.d/zshot-ci.conf" <<EOF
# Runner Zshot (13/12/2026): slice rieng zshotci.slice, uu tien thap de khong tranh CI/deploy zcrm.
[Service]
Slice=zshotci.slice
Nice=15
IOSchedulingClass=idle
KillMode=mixed
InaccessiblePaths=/root
ExecStartPre=+/usr/local/sbin/runner-chan-trung.sh $D
EOF
systemctl daemon-reload
systemctl enable "$UNIT" >/dev/null 2>&1
systemctl restart "$UNIT"
sleep 5
systemctl is-active "$UNIT"
echo "unit: $UNIT"
