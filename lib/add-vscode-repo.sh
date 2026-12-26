#!/usr/bin/env bash
# Adds Microsoft's VS Code repo with signature checks on. Run as root.
set -euo pipefail
K="$(mktemp)"; trap 'rm -f "$K"' EXIT
curl -fsS -o "$K" https://packages.microsoft.com/keys/microsoft.asc
gpg --show-keys --with-colons "$K" 2>/dev/null | grep -q '^fpr:.*:BC528686B50D79E339D3721CEB3E94ADBE1229CF:' || { echo "Unexpected signing key"; exit 1; }
rpm --import "$K"
[ -e /etc/yum.repos.d/vscode.repo ] || cat > /etc/yum.repos.d/vscode.repo <<'REPO'
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
autorefresh=1
type=rpm-md
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
REPO
