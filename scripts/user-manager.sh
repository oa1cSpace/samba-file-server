#!/bin/bash

add_user() {
    local username=$1
    local password=$2
    local share_path=$3
    
    # Validate input
    if [ -z "$username" ] || [ -z "$password" ] || [ -z "$share_path" ]; then
        echo "Error: username, password, and share_path are required"
        return 1
    fi
    
    # Check if user already exists
    if id "$username" &>/dev/null; then
        echo "User $username already exists"
    else
        # Create system user
        adduser -D -s /bin/bash "$username"
        echo "$username:$password" | chpasswd
        echo "System user $username created"
    fi
    
    # Ensure share directory exists (but don't change permissions on external mounts)
    mkdir -p "$share_path"
    
    # Only set permissions if it's not an external mount
    if [[ "$share_path" != "/external/"* ]]; then
        chown "$username:$username" "$share_path"
        chmod 770 "$share_path"
        echo "Set permissions for $share_path"
    else
        echo "External mount detected, skipping permission changes for $share_path"
    fi
    
    # Add to samba (or update if exists)
    if smbpasswd -e "$username" 2>/dev/null; then
        echo "User $username already exists in Samba, updating password"
        (echo "$password"; echo "$password") | smbpasswd -s "$username"
    else
        (echo "$password"; echo "$password") | smbpasswd -a -s "$username"
        smbpasswd -e "$username"
    fi
    
    echo "User $username configured with share at $share_path"
}

remove_user() {
    local username=$1
    
    if [ -z "$username" ]; then
        echo "Error: username is required"
        return 1
    fi
    
    # Disable samba user
    smbpasswd -x "$username" 2>/dev/null || true
    
    # Remove system user (but keep directory)
    deluser "$username" 2>/dev/null || true
    
    echo "User $username removed"
}

list_users() {
    echo "=== User Shares ==="
    env | grep ^SAMBA_USER_ | while IFS='=' read -r key value; do
        username=${key#SAMBA_USER_}
        username=$(echo "$username" | tr '[:upper:]' '[:lower:]')
        IFS=':' read -r password share_path <<< "$value"
        echo "  $username: $share_path"
    done
    
    echo -e "\n=== System Users ==="
    getent passwd | grep -E ":(/bin/bash|/bin/sh)" | cut -d: -f1,3 | while read user; do
        echo "  $user"
    done
    
    echo -e "\n=== Samba Users ==="
    pdbedit -L 2>/dev/null | cut -d: -f1 | while read user; do
        echo "  $user"
    done || echo "  No Samba users found"
}

change_password() {
    local username=$1
    local password=$2
    
    if [ -z "$username" ] || [ -z "$password" ]; then
        echo "Error: username and password are required"
        return 1
    fi
    
    # Change system password
    echo "$username:$password" | chpasswd
    
    # Change Samba password
    (echo "$password"; echo "$password") | smbpasswd -s "$username"
    
    echo "Password changed for user $username"
}

case "$1" in
    add)
        add_user "$2" "$3" "$4"
        ;;
    remove)
        remove_user "$2"
        ;;
    list)
        list_users
        ;;
    password)
        change_password "$2" "$3"
        ;;
    *)
        echo "Usage: $0 {add|remove|list|password} [username] [password] [share_path]"
        echo "Examples:"
        echo "  $0 add alice password123 /external/alice"
        echo "  $0 remove alice"
        echo "  $0 password alice newpassword123"
        echo "  $0 list"
        ;;
esac
