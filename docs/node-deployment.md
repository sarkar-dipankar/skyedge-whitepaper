# Node Deployment Plan

This document provides comprehensive guidance for deploying and operating Skyedge nodes.

## Node Overview

Skyedge utilizes a **unified multifunctional node architecture** where each node performs verification, storage, and retrieval functions. This design ensures network resilience and simplifies operations.

## Node Requirements

### Hardware Requirements

| Component | Minimum | Recommended | Enterprise |
|-----------|---------|-------------|-----------|
| **CPU** | 4 cores @ 2.5GHz | 8 cores @ 3.0GHz | 16 cores @ 3.5GHz |
| **RAM** | 16 GB | 32 GB | 64 GB |
| **Storage** | 500 GB SSD | 1 TB NVMe | 2 TB NVMe RAID |
| **Network** | 100 Mbps | 1 Gbps | 10 Gbps |
| **Bandwidth** | Unlimited or 10 TB/month | Unlimited | Unlimited |

### Software Requirements

- **Operating System**: Ubuntu 20.04 LTS or 22.04 LTS (recommended)
- **Docker**: Version 20.10+
- **Docker Compose**: Version 2.0+
- **Open Ports**:
  - 8080 (HTTP API)
  - 8443 (HTTPS API)
  - 30303 (P2P)
  - 9090 (Metrics)

### Financial Requirements

- **Stake**: 10,000 $SKYE tokens (locked during operation)
- **Operating Costs**: ~$50-200/month (cloud hosting)
- **Gas Costs**: ~$10-50/month (transaction fees)

## Node Deployment Timeline

### Phase 1: Genesis Nodes (Testnet)
**Timeline**: Months 6-8
**Target**: 10 nodes

**Selection Criteria**:
- Early community members
- Technical expertise
- Geographic distribution
- Commitment to testing

**Deployment**:
- Managed by core team
- Free testnet tokens provided
- Close collaboration and support

### Phase 2: Expanded Testnet
**Timeline**: Months 8-12
**Target**: 20-30 nodes

**Selection Criteria**:
- Community applications
- Technical capabilities
- Network diversity
- Staking readiness

### Phase 3: Mainnet Genesis
**Timeline**: Months 12-14
**Target**: 50 nodes

**Selection Criteria**:
- Proven testnet performance
- 10,000 $SKYE stake
- Infrastructure quality
- Geographic distribution

### Phase 4: Public Launch
**Timeline**: Months 14-18
**Target**: 100+ nodes

**Open to**: All qualified operators with stake

### Phase 5: Network Maturity
**Timeline**: Months 18-24
**Target**: 500+ nodes

**Growth**: Organic expansion based on network demand

### Phase 6: Scale
**Timeline**: Months 24+
**Target**: 1,000+ nodes globally

## Deployment Methods

### Method 1: Docker Deployment (Recommended)

**Prerequisites**:
```bash
# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

**Deployment Steps**:

1. **Clone Repository**
```bash
git clone https://github.com/skyedge/skyedge-node.git
cd skyedge-node
```

2. **Configure Environment**
```bash
cp .env.example .env
nano .env
```

`.env` Configuration:
```bash
# Network Configuration
NETWORK=mainnet  # or testnet
CHAIN_ID=10  # L2 chain ID

# Node Configuration
NODE_NAME=my-skyedge-node
NODE_WALLET_ADDRESS=0x...  # Your stake address
PRIVATE_KEY=0x...  # For signing (keep secure!)

# Storage Configuration
DATA_DIR=/data/skyedge
IPFS_REPO=/data/ipfs

# API Configuration
API_PORT=8080
API_HOST=0.0.0.0
API_KEY=generate_random_key_here

# RPC Configuration
ETH_RPC_URL=https://mainnet.optimism.io
FALLBACK_RPC_URL=https://optimism-mainnet.public.blastapi.io

# Monitoring
METRICS_PORT=9090
METRICS_ENABLED=true
```

3. **Start Node**
```bash
docker-compose up -d
```

4. **Verify Operation**
```bash
# Check logs
docker-compose logs -f

# Check health
curl http://localhost:8080/health

# Check metrics
curl http://localhost:9090/metrics
```

### Method 2: Binary Installation

**Download Binary**:
```bash
wget https://github.com/skyedge/skyedge-node/releases/latest/download/skyedge-node-linux-amd64
chmod +x skyedge-node-linux-amd64
sudo mv skyedge-node-linux-amd64 /usr/local/bin/skyedge-node
```

**Create Configuration**:
```bash
sudo mkdir -p /etc/skyedge
sudo nano /etc/skyedge/config.yaml
```

`config.yaml`:
```yaml
network: mainnet
chain_id: 10

node:
  name: my-skyedge-node
  wallet_address: "0x..."
  private_key: "0x..."

storage:
  data_dir: /var/lib/skyedge/data
  ipfs_repo: /var/lib/skyedge/ipfs
  max_storage: 500GB

api:
  port: 8080
  host: 0.0.0.0
  tls_enabled: true
  cert_file: /etc/skyedge/cert.pem
  key_file: /etc/skyedge/key.pem

rpc:
  primary: https://mainnet.optimism.io
  fallback: https://optimism-mainnet.public.blastapi.io

metrics:
  enabled: true
  port: 9090

logging:
  level: info
  file: /var/log/skyedge/node.log
```

**Create Systemd Service**:
```bash
sudo nano /etc/systemd/system/skyedge-node.service
```

```ini
[Unit]
Description=Skyedge Node
After=network.target

[Service]
Type=simple
User=skyedge
Group=skyedge
ExecStart=/usr/local/bin/skyedge-node --config /etc/skyedge/config.yaml
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

**Start Service**:
```bash
sudo systemctl daemon-reload
sudo systemctl enable skyedge-node
sudo systemctl start skyedge-node
sudo systemctl status skyedge-node
```

### Method 3: Kubernetes Deployment

**Helm Chart** (for advanced deployments):

```yaml
# values.yaml
replicaCount: 1

image:
  repository: skyedge/node
  tag: latest
  pullPolicy: IfNotPresent

config:
  network: mainnet
  chainId: 10
  walletAddress: "0x..."

resources:
  limits:
    cpu: 4000m
    memory: 16Gi
  requests:
    cpu: 2000m
    memory: 8Gi

persistence:
  enabled: true
  storageClass: fast-ssd
  size: 1Ti

service:
  type: LoadBalancer
  port: 8080

monitoring:
  enabled: true
  serviceMonitor: true
```

**Deploy**:
```bash
helm repo add skyedge https://charts.skyedge.io
helm install my-node skyedge/skyedge-node -f values.yaml
```

## Node Operations

### Staking

**Initial Stake**:
```bash
# Using CLI
skyedge-node stake --amount 10000

# Using smart contract
cast send $STAKING_CONTRACT "stake(uint256)" 10000ether \
  --private-key $PRIVATE_KEY \
  --rpc-url $RPC_URL
```

**Check Stake Status**:
```bash
skyedge-node stake status
```

### Monitoring

**Health Checks**:
```bash
# Basic health
curl http://localhost:8080/health

# Detailed status
curl http://localhost:8080/api/v1/status
```

**Expected Response**:
```json
{
  "status": "healthy",
  "version": "1.0.0",
  "uptime": 86400,
  "sync_status": {
    "synced": true,
    "current_block": 1234567,
    "highest_block": 1234567
  },
  "storage": {
    "used": "250GB",
    "available": "750GB",
    "data_blocks": 10000
  },
  "performance": {
    "verification_rate": "100/sec",
    "retrieval_latency": "150ms",
    "success_rate": "99.9%"
  },
  "rewards": {
    "earned": "150 SKYE",
    "pending": "10 SKYE"
  }
}
```

**Prometheus Metrics**:
```bash
# Key metrics exposed at :9090/metrics
skyedge_node_uptime_seconds
skyedge_block_height
skyedge_data_blocks_total
skyedge_verification_rate
skyedge_storage_used_bytes
skyedge_retrieval_latency_seconds
skyedge_rewards_earned_total
```

**Grafana Dashboard**:
- Import dashboard ID: 12345 (to be created)
- Pre-configured visualizations
- Alerts and notifications

### Maintenance

**Update Node Software**:
```bash
# Docker method
docker-compose pull
docker-compose up -d

# Binary method
wget https://github.com/skyedge/skyedge-node/releases/latest/download/skyedge-node-linux-amd64
sudo systemctl stop skyedge-node
sudo mv skyedge-node-linux-amd64 /usr/local/bin/skyedge-node
sudo systemctl start skyedge-node
```

**Backup Data**:
```bash
# Backup critical data
tar -czf skyedge-backup-$(date +%Y%m%d).tar.gz /var/lib/skyedge

# Backup to S3
aws s3 cp skyedge-backup-$(date +%Y%m%d).tar.gz s3://my-bucket/backups/
```

**Log Rotation**:
```bash
# Configure logrotate
sudo nano /etc/logrotate.d/skyedge-node
```

```
/var/log/skyedge/*.log {
    daily
    rotate 7
    compress
    delaycompress
    notifempty
    create 0640 skyedge skyedge
    sharedscripts
    postrotate
        systemctl reload skyedge-node > /dev/null 2>&1 || true
    endscript
}
```

## Performance Optimization

### Database Optimization

**PostgreSQL Tuning** (for metadata):
```sql
-- postgresql.conf
shared_buffers = 4GB
effective_cache_size = 12GB
maintenance_work_mem = 1GB
checkpoint_completion_target = 0.9
wal_buffers = 16MB
default_statistics_target = 100
random_page_cost = 1.1
effective_io_concurrency = 200
```

### IPFS Optimization

**Configuration**:
```json
{
  "Datastore": {
    "StorageMax": "500GB",
    "GCPeriod": "1h"
  },
  "Swarm": {
    "ConnMgr": {
      "HighWater": 900,
      "LowWater": 600
    }
  },
  "Reprovider": {
    "Interval": "12h"
  }
}
```

### Network Optimization

**Nginx Reverse Proxy** (for API):
```nginx
upstream skyedge_api {
    server localhost:8080;
}

server {
    listen 443 ssl http2;
    server_name node.example.com;

    ssl_certificate /etc/letsencrypt/live/node.example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/node.example.com/privkey.pem;

    location / {
        proxy_pass http://skyedge_api;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # Rate limiting
    limit_req_zone $binary_remote_addr zone=api:10m rate=10r/s;
    limit_req zone=api burst=20;
}
```

## Troubleshooting

### Common Issues

**Issue 1: Node Not Syncing**
```bash
# Check blockchain connection
curl http://localhost:8080/api/v1/sync-status

# Check RPC endpoint
curl -X POST $RPC_URL \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}'

# Solution: Update RPC endpoint in config
```

**Issue 2: High Memory Usage**
```bash
# Check memory
free -h
docker stats

# Solution: Adjust Docker memory limits
docker-compose.yml:
  services:
    node:
      mem_limit: 16g
```

**Issue 3: Storage Full**
```bash
# Check storage
df -h
du -sh /var/lib/skyedge/*

# Solution: Increase storage or enable pruning
skyedge-node prune --keep-last-30-days
```

**Issue 4: No Rewards**
```bash
# Check stake status
skyedge-node stake status

# Check performance
curl http://localhost:8080/api/v1/performance

# Solution: Ensure 99%+ uptime and proper operation
```

## Security Best Practices

### Key Management
- Never share private keys
- Use hardware security modules (HSM) for production
- Encrypt keys at rest
- Regular key rotation for API keys

### Network Security
- Configure firewall (UFW/iptables)
- Use VPN for management access
- Enable fail2ban
- Regular security updates

**Firewall Configuration**:
```bash
# UFW setup
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp    # SSH
sudo ufw allow 8080/tcp  # API
sudo ufw allow 30303/tcp # P2P
sudo ufw enable
```

### Access Control
- Use strong passwords
- Enable 2FA for server access
- Limit SSH to key-based auth
- Regular access audits

## Node Economics

### Revenue Model

**Earnings Sources**:
1. **Verification Rewards**: 2% APY
2. **Storage Rewards**: 1.5% APY
3. **Retrieval Fees**: Variable (1-2% APY)

**Example Monthly Revenue** (10,000 $SKYE stake):
```
Verification: 10,000 × 0.02 / 12 = 16.67 SKYE
Storage:      10,000 × 0.015 / 12 = 12.50 SKYE
Retrieval:    10,000 × 0.015 / 12 = 12.50 SKYE
---------------------------------------------
Total:        ~42 SKYE/month (~5% APY)
```

**Operating Costs**:
- Cloud hosting: $100/month
- Bandwidth: $20/month
- Gas fees: $30/month
- **Total**: ~$150/month

**Break-even Analysis**:
- Required $SKYE price: ~$3-4 per token
- At $10/SKYE: $420 revenue - $150 costs = $270 profit/month

### Penalties

**Slashing Conditions**:
- Downtime > 5%: 2% slash
- Data manipulation: 5% slash
- Repeated violations: Up to 100% slash

**Prevention**:
- Maintain 99.9% uptime
- Use monitoring and alerts
- Regular maintenance
- Backup infrastructure

## Support & Resources

### Documentation
- Technical docs: docs.skyedge.io
- API reference: api.skyedge.io
- Node operator guide: nodes.skyedge.io

### Community
- Discord: discord.gg/skyedge
- Telegram: t.me/skyedge_nodes
- Forum: forum.skyedge.io

### Technical Support
- Email: nodes@skyedge.io
- Office hours: Weekly (Tuesdays, 2PM UTC)
- Emergency: emergency@skyedge.io

---

*For the latest node software and updates, visit our [GitHub repository](https://github.com/skyedge/skyedge-node).*
