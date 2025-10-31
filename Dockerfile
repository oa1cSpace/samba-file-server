FROM alpine:3.18

# Install Samba and necessary tools
RUN apk add --no-cache \
    samba \
    samba-common-tools \
    bash \
    shadow \
    sudo \
    && rm -rf /var/cache/apk/*

# Create directory structure
RUN mkdir -p /scripts /config /etc/samba /external

# Copy scripts and config
COPY scripts/ /scripts/
COPY config/ /config/
RUN chmod +x /scripts/*.sh

# Create samba directories
RUN mkdir -p /var/lib/samba/private \
    && mkdir -p /var/log/samba

# Create external directory with proper permissions
RUN mkdir -p /external && chmod 755 /external

# Expose Samba ports
EXPOSE 137/udp 138/udp 139 445

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 \
    CMD smbclient -L //localhost -N -m SMB2 > /dev/null || exit 1

# Start script
CMD ["/scripts/start.sh"]
