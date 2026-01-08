#!/bin/bash

# Ensure running as root
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root"
  exit 1
fi

# Variables
GRAYLOG_PATH="/etc/graylog"
GEOIP_PATH="$GRAYLOG_PATH/GeoLite2-City.mmdb"
ASN_PATH="$GRAYLOG_PATH/GeoLite2-ASN.mmdb"

# Create directories if missing
mkdir -p $GRAYLOG_PATH

# Download MaxMind databases
echo "Downloading GeoLite2 City and ASN databases..."
curl -L -o $GEOIP_PATH https://geolite.maxmind.com/download/geoip/database/GeoLite2-City.mmdb
curl -L -o $ASN_PATH https://geolite.maxmind.com/download/geoip/database/GeoLite2-ASN.mmdb

# Set permissions
chown graylog:graylog $GEOIP_PATH $ASN_PATH
chmod 644 $GEOIP_PATH $ASN_PATH

# Optional: Import content pack via Graylog API
# Adjust GRAYLOG_ADMIN_USER, PASSWORD, and URL
GRAYLOG_ADMIN_USER="admin"
GRAYLOG_ADMIN_PASSWORD="adminpassword"
GRAYLOG_URL="http://127.0.0.1:9000/api"

echo "Importing content pack via API..."
curl -u $GRAYLOG_ADMIN_USER:$GRAYLOG_ADMIN_PASSWORD -X POST -H 'Accept: application/json' -H 'Content-Type: application/json' -d @OPNsense_Full_SOC_Turnkey_Pack.json $GRAYLOG_URL/system/content_packs/import

echo "Installation completed."
