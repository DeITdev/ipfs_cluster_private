# IPFS Private Network Cluster

A Docker-based IPFS private network cluster with 3 nodes.

## Prerequisites

- Docker and Docker Compose
- `xxd` command (for generating secrets)

## Quick Start

1. **Generate the cluster secret:**
   ```bash
   echo "CLUSTER_SECRET=$(head -c 32 /dev/urandom | xxd -p -c 32)" > .env
   ```

2. **Start the cluster:**
   ```bash
   docker compose up -d
   ```

3. **Wait ~30 seconds for peers to discover each other**

4. **Verify:**
   ```bash
   # Check IPFS swarm peers (should show 2 peers)
   docker exec ipfs0 ipfs swarm peers

   # Check cluster peers (should show 3 peers, each sees 2 others)
   docker exec cluster0 ipfs-cluster-ctl peers ls
   ```

## Access WebUI

1. Open **https://webui.ipfs.io** in incognito/private mode (or disable ad blockers)
2. Enter API address: `http://127.0.0.1:5001`
3. Click Submit

> **Note:** The local WebUI at `http://127.0.0.1:5001/webui` won't work because it tries to fetch content from public IPFS, which is blocked on a private network.

## Ports

| Port | Service | Description |
|------|---------|-------------|
| 5001 | ipfs0 API | IPFS API (for WebUI) |
| 8080 | ipfs0 Gateway | Content retrieval |
| 4001-4003 | Swarm | Peer connections |
| 9094 | cluster0 API | Cluster management |

## Files

- `docker-compose.yaml` - Container configuration
- `init-ipfs.sh` - IPFS initialization script
- `swarm.key` - Private network key (shared by all nodes)
- `.env` - Cluster secret (generated locally, not in git)

## Swarm Key

The `swarm.key` file enables private network isolation. All nodes must share the same key.

To generate a new swarm key (optional):
```bash
echo -e "/key/swarm/psk/1.0.0/\n/base16/\n$(head -c 32 /dev/urandom | xxd -p -c 32)" > swarm.key
```

## Add More Nodes

Copy the PEER 2 section in `docker-compose.yaml` and rename to ipfs3/cluster3.
