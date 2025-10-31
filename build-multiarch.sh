#!/usr/bin/env bash
set -euo pipefail
IMAGE="${1:-soer42/samba-file-server}"


# Check if required directories exist
if [ ! -d "scripts" ]; then
    echo "ERROR: 'scripts' directory not found!"
    echo "Please ensure the following directory structure exists:"
    echo "  ./scripts/ (with all the .sh files)"
    echo "  ./config/ (with smb.conf)"
    exit 1
fi

if [ ! -d "config" ]; then
    echo "ERROR: 'config' directory not found!"
    exit 1
fi

echo "Directory structure looks good. Starting build..."


docker buildx create --name smb_builder --use >/dev/null 2>&1 || true
docker buildx inspect --bootstrap >/dev/null
#docker buildx build --platform linux/amd64,linux/arm64/v8 -t "${IMAGE}:latest" --load . # for local work
docker buildx build --platform linux/amd64,linux/arm64/v8 -t "${IMAGE}:latest" --push . # push to DockerHub

echo "Build completed successfully!"
