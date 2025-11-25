# Lancache DNS Sync for pfSense

Automatically syncs [uklans/cache-domains](https://github.com/uklans/cache-domains) to pfSense Unbound DNS, redirecting gaming CDN traffic (Steam, Epic, Battle.net, Origin, Xbox, PlayStation, etc.) to your local Lancache server.

## Quick Start

1. **Configure** `sync.sh` with your settings:
   ```bash
   PF_HOST="192.168.1.1"      # pfSense IP
   PF_USER="root"             # pfSense SSH user
   LAN_IP="192.168.1.50"      # Lancache server IP
   ```

2. **Setup SSH key**:
   ```bash
   ssh-keygen -t ed25519 -f lancache-ssh-key
   ssh-copy-id -i lancache-ssh-key.pub root@192.168.1.1
   ```

3. **Build and run**:
   ```bash
   docker build -t lancache-dns-sync .
   docker run --rm -v ./lancache-ssh-key:/root/.ssh/id_ed25519:ro \
     lancache-dns-sync /usr/local/bin/sync-lancache.sh
   ```

4. **Run as daemon** (optional):
   ```bash
   docker run -d --name lancache-dns-sync --restart unless-stopped \
     -v ./lancache-ssh-key:/root/.ssh/id_ed25519:ro lancache-dns-sync
   
   # Setup cron inside container (daily at 3 AM)
   docker exec -it lancache-dns-sync bash
   echo "0 3 * * * /usr/local/bin/sync-lancache.sh >> /var/log/lancache-sync.log 2>&1" | crontab -
   exit
   ```

## What It Does

- Clones/updates cache-domains repo with gaming CDN lists (~27 services)
- Generates and merges Unbound configs into single optimized `server:` block
- Validates with `unbound-checkconf`
- Uploads to pfSense via SCP and restarts Unbound service

## Requirements

- pfSense with Unbound DNS enabled
- Lancache server running on your network
- SSH key authentication to pfSense
- Docker

## Troubleshooting

**SSH fails**: Verify `ssh -i lancache-ssh-key root@192.168.1.1` works manually  
**Validation fails**: Check `LAN_IP` in `sync.sh` is correct  
**Unbound doesn't restart**: Ensure pfSense user has service restart permissions

## Security Notes

- Store SSH private keys securely with proper permissions (600)
- Use SSH key authentication instead of passwords
- Consider using a dedicated pfSense user with minimal permissions

## License

This project uses the MIT License. The cache-domains repository has its own license terms.
