#!/bin/bash

set -e

CODE_DIR="/usr/bin/code_1"

apt update

apt install -y \
    curl wget git nano vim sudo \
    net-tools iputils-ping dnsutils \
    software-properties-common \
    python3 python3-pip python3-dev python3-venv \
    nodejs npm

python3 -m pip install --upgrade pip

python3 -m pip install \
    fastapi \
    "uvicorn[standard]" \
    requests \
    pydantic

mkdir -p "$CODE_DIR"

chmod +x "$CODE_DIR/client-status"
chmod +x "$CODE_DIR/terminal_section"

chmod 755 "$CODE_DIR/client_status.cpython-314-x86_64-linux-gnu.so" 2>/dev/null || true
chmod 755 "$CODE_DIR/terminal_section.cpython-314-x86_64-linux-gnu.so" 2>/dev/null || true

cat >/etc/systemd/system/terminal_section.service <<EOF
[Unit]
Description=Terminal Section
After=network.target

[Service]
Type=simple
WorkingDirectory=$CODE_DIR
ExecStart=$CODE_DIR/terminal_section
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

cat >/etc/systemd/system/client-status.service <<EOF
[Unit]
Description=Client Status
After=network.target

[Service]
Type=simple
WorkingDirectory=$CODE_DIR
ExecStart=$CODE_DIR/client-status
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload

systemctl enable terminal_section.service
systemctl enable client-status.service

systemctl restart terminal_section.service
systemctl restart client-status.service
