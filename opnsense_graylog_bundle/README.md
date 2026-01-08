# OPNsense Graylog SOC Content Pack

This bundle includes a complete Graylog 7.0.2 content pack for OPNsense, including all streams, parsing pipelines, dashboards, alerts, enrichment, and notifications.

## Contents
- `OPNsense_Full_SOC_Turnkey_Pack.json`: The Graylog content pack.
- `install.sh`: Script to download GeoIP databases, place them in Graylog, and optionally import the content pack.

## Installation Steps

1. Copy the bundle to your Graylog server.
2. Ensure Graylog is running and you have admin API access.
3. Run the install script:
```bash
chmod +x install.sh
sudo ./install.sh
```
4. Once the script completes, you can import the JSON manually if not using API import:
   - Graylog -> System -> Content Packs -> Import -> `OPNsense_Full_SOC_Turnkey_Pack.json`

## Notes
- GeoIP databases are required for enrichment (City + ASN).
- Pipelines handle parsing and field extraction for all OPNsense log types.
- Dashboards are SOC-style with drilldowns and top N charts.
- Alerts include Firewall spikes and VPN failed logins (email notification configured).
