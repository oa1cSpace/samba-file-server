#!/bin/bash

echo "Starting Samba file server initialization..."

# Initialize from environment variables
/scripts/init-from-env.sh

# Generate Samba configuration
/scripts/generate-config.sh

# Start Samba in foreground
echo "Starting Samba file server..."
exec smbd -F --no-process-group --configfile=/etc/samba/smb.conf    
