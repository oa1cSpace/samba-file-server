#!/bin/bash

echo "Generating Samba configuration..."

# Check if base config exists
if [ ! -f /config/smb.conf ]; then
    echo "Error: Base config file /config/smb.conf not found!"
    echo "Creating minimal config..."
    
    # Create minimal config
    cat > /etc/samba/smb.conf << 'EOF'
[global]
   workgroup = WORKGROUP
   server string = Docker Samba Server
   server role = standalone server
   security = user
   map to guest = bad user
   dns proxy = no
   log file = /var/log/samba/log.%m
   max log size = 1000
   logging = file
   server min protocol = SMB2

# Guest Share
[guest]
   path = /external/guest
   browseable = yes
   read only = no
   guest ok = yes
   guest only = yes
   create mask = 0777
   directory mask = 0777
   force user = nobody
EOF
else
    # Start with base config
    cat /config/smb.conf > /etc/samba/smb.conf
    echo "Using base config from /config/smb.conf"
fi

# Add user shares from environment variables
env | grep ^SAMBA_USER_ | while IFS='=' read -r key value; do
    username=${key#SAMBA_USER_}
    username=$(echo "$username" | tr '[:upper:]' '[:lower:]')
    IFS=':' read -r password share_path <<< "$value"
    
    if [ -n "$share_path" ]; then
        # Check if share already exists in config
        if ! grep -q "\[$username\]" /etc/samba/smb.conf; then
            cat >> /etc/samba/smb.conf << EOF

# $username's Share
[$username]
   path = $share_path
   valid users = $username
   browseable = yes
   read only = no
   create mask = 0760
   directory mask = 0770
   force user = $username
   force group = $username

EOF
            echo "Configured user share: $username -> $share_path"
        else
            echo "User share $username already exists in config"
        fi
    fi
done

echo "Samba configuration generated successfully at /etc/samba/smb.conf"
