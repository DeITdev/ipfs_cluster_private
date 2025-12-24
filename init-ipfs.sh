#!/bin/sh
set -e

# Initialize IPFS if not already done
if [ ! -f /data/ipfs/config ]; then
    ipfs init
fi

# Copy swarm key for private network
if [ -f /swarm.key ]; then
    cp /swarm.key /data/ipfs/swarm.key
    echo "Swarm key installed"
fi

# Remove all default bootstrap nodes for private network
ipfs bootstrap rm --all

# Configure CORS for WebUI access (including external webui.ipfs.io)
ipfs config --json API.HTTPHeaders.Access-Control-Allow-Origin '["*", "https://webui.ipfs.io", "http://webui.ipfs.io", "http://localhost:5001", "http://127.0.0.1:5001"]'
ipfs config --json API.HTTPHeaders.Access-Control-Allow-Methods '["PUT", "POST", "GET"]'
ipfs config --json API.HTTPHeaders.Access-Control-Allow-Headers '["Authorization", "X-Requested-With", "Content-Type"]'
ipfs config --json API.HTTPHeaders.Access-Control-Expose-Headers '["Location"]'
ipfs config --json API.HTTPHeaders.Access-Control-Allow-Credentials '["true"]'

# Configure API to listen on all interfaces (needed for Docker)
ipfs config Addresses.API /ip4/0.0.0.0/tcp/5001
ipfs config Addresses.Gateway /ip4/0.0.0.0/tcp/8080

# Configure Swarm to listen on all interfaces
ipfs config --json Addresses.Swarm '["/ip4/0.0.0.0/tcp/4001", "/ip6/::/tcp/4001"]'

# Set announce addresses using container hostname for Docker DNS discovery
if [ -n "$IPFS_ANNOUNCE" ]; then
    ipfs config --json Addresses.Announce "[\"$IPFS_ANNOUNCE\"]"
    echo "Announce address set to: $IPFS_ANNOUNCE"
fi

# Enable mDNS for local peer discovery
ipfs config --json Discovery.MDNS.Enabled true

echo "IPFS configured for private network"

# Start IPFS daemon
exec ipfs daemon --migrate=true
