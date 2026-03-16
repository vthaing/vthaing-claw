# OpenClaw Docker Setup — Server 142.93.68.155

> Setup date: 2026-03-17

## Overview

OpenClaw gateway deployed via Docker on the CyberPanel server, accessible through LiteSpeed reverse proxy at `clawbot.designnailbar.com` with basic authentication and SSL.

## Architecture

```
User → Telegram Bot (@thaictoclaw_bot)
         ↓
OpenClaw Gateway (Docker, port 18789)
         ↓
OpenAI GPT API

User → https://clawbot.designnailbar.com (LiteSpeed + Basic Auth + SSL)
         ↓ reverse proxy + WebSocket
OpenClaw Gateway (Docker, port 18789)
```

## Setup Summary

### 1. Docker Engine
- Docker Engine **29.3.0** + Docker Compose **v5.1.0**
- Pre-built image: `ghcr.io/openclaw/openclaw:latest`

### 2. OpenClaw Gateway
- Repo: `/opt/openclaw`
- Config: `/root/.openclaw/openclaw.json`
- Gateway mode: `local`, bind: `lan`
- Auth token stored in config

### 3. LiteSpeed Reverse Proxy
- Vhost config: `/usr/local/lsws/conf/vhosts/clawbot.designnailbar.com/vhost.conf`
- Reverse proxy to `127.0.0.1:18789`
- WebSocket proxy via dedicated `websocket /` block
- Basic auth: shared `/usr/local/lsws/conf/.htpasswd` (user: `admin`, same as staging)
- SSL: issued via acme.sh, auto-renewal configured

### 4. AI Provider
- OpenAI GPT configured in `models.providers.openai`
- Base URL: `https://api.openai.com/v1`

### 5. Telegram Channel
- Bot: `@thaictoclaw_bot`
- Mode: polling
- Status: enabled, configured, running ✅

## Key Details

| Item | Value |
|---|---|
| **Server** | `142.93.68.155` (4 GB RAM, 2 vCPU, Ubuntu 24.04) |
| **Web Dashboard** | `https://clawbot.designnailbar.com/` |
| **Telegram Bot** | `@thaictoclaw_bot` |
| **Docker Compose dir** | `/opt/openclaw` |
| **Config file** | `/root/.openclaw/openclaw.json` |
| **Container** | `openclaw-openclaw-gateway-1` |
| **Gateway port** | `18789` (internal) |

## Common Operations

```bash
# SSH into server
ssh root@142.93.68.155

# Container status
cd /opt/openclaw && docker compose ps

# View logs
docker compose logs -f openclaw-gateway

# Restart gateway
docker compose restart openclaw-gateway

# Channel status
docker compose run --rm openclaw-cli channels status --probe

# Health check
curl -fsS http://127.0.0.1:18789/healthz

# Config changes
docker compose run --rm openclaw-cli config set <key> <value>

# After config changes, restart:
docker compose restart openclaw-gateway
```

## Notes

- **DM policy**: open by default — anyone can chat with the bot
- **Group policy**: allowlist mode (currently empty) — group messages are silently dropped
- **SSL auto-renewal**: via acme.sh, restarts LiteSpeed automatically
- **Basic auth**: protects web dashboard only, Telegram access is independent
