TrueNAS SCALE → Graylog Full Setup

1. Copy the folder to your TrueNAS SCALE server.
2. Make the setup script executable:
   chmod +x truenas_graylog_allinone.sh
3. Edit the script and replace YOUR_GRAYLOG_IP with your Graylog server IP.
4. Run the script as root:
   sudo ./truenas_graylog_allinone.sh
5. Import the Graylog content pack:
   - Graylog → System → Content Packs → Import → truenas_graylog_allinone_content_pack.json
6. After a few minutes, dashboards and alerts will start populating automatically.
7. Reboots are fully supported; all log forwarding services will start automatically.
