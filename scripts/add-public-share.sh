#!/bin/bash

add_public_share() {
    local share_name=$1
    local share_path=$2
    local permissions=${3:-rw}
    
    if [ -z "$share_name" ] || [ -z "$share_path" ]; then
        echo "Usage: $0 <share_name> <share_path> [permissions]"
        echo "Example: $0 media /external/media rw"
        exit 1
    fi
    
    # Create the directory if it doesn't exist
    mkdir -p "$share_path"
    
    # Set permissions
    case "$permissions" in
        "ro")
            chmod 755 "$share_path"
            read_only="yes"
            ;;
        "rw")
            chmod 777 "$share_path"
            read_only="no"
            ;;
        *)
            chmod 777 "$share_path"
            read_only="no"
            ;;
    esac
    
    # Check if share already exists in config
    if grep -q "\[$share_name\]" /etc/samba/smb.conf; then
        echo "Share '$share_name' already exists in configuration"
        return 0
    fi
    
    # Add to Samba configuration
    cat >> /etc/samba/smb.conf << EOF

# Public Share: $share_name
[$share_name]
   path = $share_path
   browseable = yes
   read only = $read_only
   guest ok = yes
   create mask = 0777
   directory mask = 0777
   force user = nobody

EOF
    
    echo "Public share '$share_name' added at path '$share_path' (permissions: $permissions)"
}

# If script is called directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    add_public_share "$1" "$2" "$3"
fi
