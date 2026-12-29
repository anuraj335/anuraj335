#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UNIT_DIR="${HOME}/.config/systemd/user"

mkdir -p "$UNIT_DIR"

cat > "$UNIT_DIR/thm-badge.service" <<EOF
[Unit]
Description=Refresh TryHackMe profile badge

[Service]
Type=oneshot
WorkingDirectory=$REPO_DIR
ExecStart=/usr/bin/bash $REPO_DIR/scripts/update-thm-badge.sh
EOF

cat > "$UNIT_DIR/thm-badge.timer" <<'EOF'
[Unit]
Description=Refresh TryHackMe badge daily

[Timer]
OnCalendar=daily
Persistent=true
RandomizedDelaySec=10m

[Install]
WantedBy=timers.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now thm-badge.timer

echo "Enabled daily TryHackMe badge refresh."
echo "Check schedule with: systemctl --user list-timers thm-badge.timer"
echo "Check last run with: journalctl --user -u thm-badge.service"
