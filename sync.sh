#!/bin/bash
set -euo pipefail

# Config
PF_HOST="192.168.1.1" # pfSense IP
PF_USER="root"        # pfSense user
PF_UNBOUND_PATH="/var/unbound/cache.conf"
LAN_IP="192.168.1.50" # NAS IP running Lancache
CONFIG_JSON="/opt/lancache-sync/config.json"

# Checkout cache-domains
cd /opt/lancache-sync
if [ ! -d cache-domains ]; then
	git clone https://github.com/uklans/cache-domains.git
else
	cd cache-domains && git pull && cd ..
fi

# Generate Unbound config
cd cache-domains/scripts
cp config.example.json "$CONFIG_JSON"
jq ".ips.monolithic=[\"$LAN_IP\"]" "$CONFIG_JSON" >config.json
bash create-unbound.sh

# Combine all config files into one server block
echo "📦 Combining config files..."
CONF="/opt/lancache-sync/cache-domains/scripts/output/unbound/cache.conf"

# Start with server: block
echo "server:" >"$CONF"

# Append all individual configs, removing their "server:" lines and excluding cache.conf itself
for file in output/unbound/*.conf; do
	# Skip cache.conf to avoid circular reference
	if [ "$(basename "$file")" != "cache.conf" ]; then
		grep -v "^server:" "$file" >>"$CONF"
	fi
done

# Validate config
if ! unbound-checkconf "$CONF"; then
	echo "❌ Invalid config, aborting upload"
	exit 1
fi
echo "✓ Config validation passed"

# Upload to pfSense
scp "$CONF" "$PF_USER@$PF_HOST:$PF_UNBOUND_PATH"
echo "✓ Config uploaded to pfSense"

# Restart Unbound on pfSense
ssh "$PF_USER@$PF_HOST" "pfSsh.php playback svc restart unbound"
echo "✓ Unbound service restarted"

echo "✅ Lancache DNS sync completed successfully"
