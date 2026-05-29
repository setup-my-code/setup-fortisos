#!/bin/bash

set -e

CODE_DIR="/usr/bin/code_1"
SOURCE_DIR="/root/testdir"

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

cp "$SOURCE_DIR/client-status" "$CODE_DIR/"
cp "$SOURCE_DIR/terminal_section" "$CODE_DIR/"
cp "$SOURCE_DIR/client_status.cpython-314-x86_64-linux-gnu.so" "$CODE_DIR/"
cp "$SOURCE_DIR/terminal_section.cpython-314-x86_64-linux-gnu.so" "$CODE_DIR/"

chmod +x "$CODE_DIR/client-status"
chmod +x "$CODE_DIR/terminal_section"

chmod 755 "$CODE_DIR/client_status.cpython-314-x86_64-linux-gnu.so"
chmod 755 "$CODE_DIR/terminal_section.cpython-314-x86_64-linux-gnu.so"

cat >/etc/systemd/system/terminal_section.service <<'EOF'
[Unit]
Description=Terminal Section
After=network.target

[Service]
Type=simple
WorkingDirectory=/usr/bin/code_1
ExecStart=/usr/bin/code_1/terminal_section
Restart=always
RestartSec=5
User=root

[Install]
WantedBy=multi-user.target
EOF

cat >/etc/systemd/system/client-status.service <<'EOF'
[Unit]
Description=Client Status
After=network.target

[Service]
Type=simple
WorkingDirectory=/usr/bin/code_1
ExecStart=/usr/bin/code_1/client-status
Restart=always
RestartSec=5
User=root

[Install]
WantedBy=multi-user.target
EOF

grep -q "$CODE_DIR" /etc/profile || cat >> /etc/profile <<EOF

export PATH=$CODE_DIR:\$PATH
export PYTHONPATH=$CODE_DIR:\$PYTHONPATH
export LD_LIBRARY_PATH=$CODE_DIR:\$LD_LIBRARY_PATH
EOF

systemctl daemon-reload

systemctl enable terminal_section.service
systemctl enable client-status.service

systemctl restart terminal_section.service
systemctl restart client-status.service
rm setup.sh
clear
echo "====================================="
echo "Setup Complete"
echo "====================================="

systemctl --no-pager --full status terminal_section.service || true
systemctl --no-pager --full status client-status.service || true
