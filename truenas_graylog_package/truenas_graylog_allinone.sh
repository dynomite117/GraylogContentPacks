#!/bin/bash
# -------------------------------------------------------
# TrueNAS SCALE → Graylog All-in-One Setup
# -------------------------------------------------------
# Usage: sudo bash truenas_graylog_allinone.sh
# Replace GRAYLOG_IP with your Graylog server IP
# -------------------------------------------------------

GRAYLOG_IP="YOUR_GRAYLOG_IP"

echo "[+] Starting TrueNAS SCALE full Graylog setup..."

# Journald → syslog
mkdir -p /etc/systemd/journald.conf.d
cat <<EOF >/etc/systemd/journald.conf.d/forward.conf
[Journal]
ForwardToSyslog=yes
EOF
systemctl restart systemd-journald

# SMB audit logging
SMB_CONF="/etc/samba/smb.conf"
if ! grep -q "vfs objects = full_audit" $SMB_CONF; then
    cp $SMB_CONF ${SMB_CONF}.bak
    sed -i '/\[global\]/a vfs objects = full_audit\nfull_audit:prefix = %u|%I|%m|%S\nfull_audit:success = all\nfull_audit:failure = none\nfull_audit:facility = LOCAL7' $SMB_CONF
    systemctl restart smbd
fi

# NFS logging
NFS_CONF="/etc/exports"
if ! grep -q "log" $NFS_CONF; then
    cp $NFS_CONF ${NFS_CONF}.bak
    sed -i 's/^\(.*\)$/\1,log/' $NFS_CONF
    exportfs -r
    systemctl restart nfs-server
fi

# ZFS event forwarding script
cat <<'EOF' >/usr/local/sbin/zpool-events-to-syslog.sh
#!/bin/bash
while true; do
    zpool events -w | while read line; do
        logger -t zpool "$line"
    done
    sleep 5
done
EOF
chmod +x /usr/local/sbin/zpool-events-to-syslog.sh

# ZFS systemd service
cat <<EOF >/etc/systemd/system/zpool-events.service
[Unit]
Description=Forward ZFS events to syslog
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/sbin/zpool-events-to-syslog.sh
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now zpool-events.service

# Rsyslog forwarding
cat <<EOF >/etc/rsyslog.d/50-graylog-truenas.conf
module(load="imfile")

*.* @$GRAYLOG_IP:514

input(type="imfile"
      File="/var/log/messages"
      Tag="zpool"
      Severity="info"
      Facility="local7")

input(type="imfile"
      File="/var/log/samba/log.*"
      Tag="SMB"
      Severity="info"
      Facility="local7")

input(type="imfile"
      File="/var/log/messages"
      Tag="NFS"
      Severity="info"
      Facility="local7")

input(type="imfile"
      File="/var/log/libvirt/qemu/*.log"
      Tag="VM"
      Severity="info"
      Facility="local7")

input(type="imfile"
      File="/var/log/containers/*.log"
      Tag="container"
      Severity="info"
      Facility="local7")

*.* @$GRAYLOG_IP:514
EOF

systemctl enable rsyslog
systemctl restart rsyslog

echo "[+] ✅ TrueNAS SCALE log forwarding setup complete and persistent!"
echo "Next: import the Graylog content pack."
