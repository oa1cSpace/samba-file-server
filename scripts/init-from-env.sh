#!/bin/bash

echo "Initializing from environment variables..."

# Process user shares (format: username=password:/external/path)
env | grep ^SAMBA_USER_ | while IFS='=' read -r key value; do
    username=${key#SAMBA_USER_}
    username=$(echo "$username" | tr '[:upper:]' '[:lower:]')
    
    # Parse value: password:/external/path
    IFS=':' read -r password share_path <<< "$value"
    
    if [ -z "$username" ] || [ -z "$password" ] || [ -z "$share_path" ]; then
        echo "Error: Invalid user format for $username"
        continue
    fi
    
    echo "Creating user: $username with share at $share_path"
    /scripts/user-manager.sh add "$username" "$password" "$share_path"
done

echo "Initialization complete"
