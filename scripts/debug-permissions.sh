#!/bin/bash

echo "=== Checking permissions inside container ==="
echo "Current user: $(whoami)"
echo "Current UID:GID: $(id)"

echo -e "\n=== External directory permissions ==="
ls -la /external/

echo -e "\n=== Guest directory details ==="
ls -la /external/guest/
touch /external/guest/test_write.txt 2>/dev/null && echo "Write test: SUCCESS" || echo "Write test: FAILED"
rm -f /external/guest/test_write.txt

echo -e "\n=== Samba configuration ==="
smbclient -L localhost -N
