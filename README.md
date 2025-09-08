# 🚀 Ultimate AI LaunchKit by Jude

<div align="center">

**Complete Self-Hosted AI Development Platform**  
*Deploy 58+ AI services locally with one command*

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)
[![Based on](https://img.shields.io/badge/Inspired%20by-ai--launchkit-green)](https://github.com/freddy-schuetz/ai-launchkit)
[![Archon](https://img.shields.io/badge/Powered%20by-Archon%20OS-blue)](https://github.com/coleam00/Archon)

[Quick Start](#-quick-start) • [Features](#-whats-included) • [Installation](#-installation) • [Services](#-all-services) • [Troubleshooting](#-troubleshooting)

</div>

---

## 🎯 What is Ultimate AI LaunchKit?

Ultimate AI LaunchKit is a comprehensive, **100% locally-hosted** AI development platform that deploys **58+ pre-configured AI services** with a single command. No cloud dependencies, no external APIs required (unless you want them). Everything runs on your machine or local server.

This project is inspired by the amazing work of:
- **[AI LaunchKit](https://github.com/freddy-schuetz/ai-launchkit)** by Friedemann Schuetz - The original comprehensive AI service launcher
- **[Archon OS](https://github.com/coleam00/Archon)** by Cole Medin - The powerful AI agent platform with MCP support
- **[n8n-installer](https://github.com/kossakovsky/n8n-installer)** by Kossakovsky - Installation automation expertise

The Ultimate AI LaunchKit enhances these projects with:
- ✅ **Windows Batch Installer** - Single .bat file, no dependencies needed
- ✅ **58+ AI Services** - Most comprehensive local AI stack available
- ✅ **Number-Based Selection** - Easy service selection with number input
- ✅ **Auto-Generated Credentials** - Secure passwords generated automatically
- ✅ **Local-First Philosophy** - Your local version always takes precedence
- ✅ **Unified Supabase** - Single database instance serving all services

### 🎬 Quick Demo

```bash
# Windows (Run as Administrator)
ULTIMATE-INSTALLER-BY-JUDE.bat

# You'll be presented with a numbered list of 58 services
# Simply type the numbers of the services you want (e.g., 1,3,5,10)
```

**That's it!** Select your services and have your AI stack ready in minutes.

---

## ✨ What's Included

### 🤖 Core AI Platforms

| Service | Description | Port |
|---------|-------------|------|
| **[Archon OS](https://github.com/opendevin/archon)** | AI Agent orchestration platform with MCP | 3737 |
| **[n8n](https://n8n.io)** | Workflow automation with 400+ integrations | 5678 |
| **[Flowise](https://flowiseai.com)** | No-code AI agent builder | 3000 |
| **[Langflow](https://langflow.org)** | Visual AI flow builder | 7860 |
| **[Dify](https://dify.ai)** | LLMOps platform for AI applications | 3001 |

### 🧠 Large Language Models

| Service | Description | Port |
|---------|-------------|------|
| **[Ollama](https://ollama.com)** | Run LLMs locally | 11434 |
| **[Open WebUI](https://openwebui.com)** | ChatGPT-like interface | 8080 |
| **[LocalAI](https://localai.io)** | OpenAI compatible API | 8003 |
| **[Text Generation WebUI](https://github.com/oobabooga/text-generation-webui)** | Advanced text generation | 7861 |
| **[LiteLLM](https://litellm.ai)** | LLM proxy and gateway | 4000 |
| **[AnythingLLM](https://anythingllm.com)** | Document chat system | 3002 |

### 💾 Vector Databases & Storage

| Service | Description | Port |
|---------|-------------|------|
| **[Qdrant](https://qdrant.tech)** | High-performance vector database | 6333 |
| **[Chroma](https://trychroma.com)** | Embeddings database | 8001 |
| **[Weaviate](https://weaviate.io)** | AI-native vector database | 8002 |
| **[Milvus](https://milvus.io)** | Scalable vector database | 19530 |
| **[Neo4j](https://neo4j.com)** | Graph database | 7474 |
| **[Supabase](https://supabase.com)** | PostgreSQL + REST API | 54321 |

### 🎨 AI Development Tools

| Service | Description | Port |
|---------|-------------|------|
| **[bolt.diy](https://github.com/stackblitz-labs/bolt.diy)** | Build full-stack apps with AI | 3003 |
| **[ComfyUI](https://github.com/comfyanonymous/ComfyUI)** | Stable Diffusion node interface | 3004 |
| **[OpenHands](https://github.com/All-Hands-AI/OpenHands)** | AI developer assistant | 3010 |
| **[OpenUI](https://github.com/wandb/openui)** | Generate UI components | 3011 |
| **[AutoGen Studio](https://github.com/microsoft/autogen)** | Multi-agent framework | 8081 |
| **[Continue Dev](https://continue.dev)** | AI coding assistant | 3008 |
| **[Aider](https://aider.chat)** | AI pair programmer | 3009 |

### 🤝 AI Chat Interfaces

| Service | Description | Port |
|---------|-------------|------|
| **[BIG-AGI](https://github.com/enricoros/big-agi)** | Advanced AI chat | 3015 |
| **[AgentGPT](https://agentgpt.reworkd.ai)** | Autonomous AI agents | 3016 |
| **[Chatbot UI](https://chatbotui.com)** | Clean chat interface | 3017 |
| **[LibreChat](https://librechat.ai)** | Multi-model chat | 3018 |
| **[LobeChat](https://lobehub.com)** | Modern chat UI | 3019 |
| **[MemGPT](https://memgpt.ai)** | Memory-enhanced chat | 8283 |
| **[Letta](https://letta.com)** | Agent server | 8284 |

### 🔧 Low-Code Platforms

| Service | Description | Port |
|---------|-------------|------|
| **[Appsmith](https://appsmith.com)** | Low-code platform | 8084 |
| **[ToolJet](https://tooljet.io)** | Internal tools builder | 8085 |
| **[Budibase](https://budibase.com)** | Low-code apps | 10000 |
| **[NocoDB](https://nocodb.com)** | Airtable alternative | 8086 |
| **[Baserow](https://baserow.io)** | No-code database | 8087 |
| **[Directus](https://directus.io)** | Data platform | 8055 |
| **[Strapi](https://strapi.io)** | Headless CMS | 1337 |

### 🤖 Chatbot Builders

| Service | Description | Port |
|---------|-------------|------|
| **[Typebot](https://typebot.io)** | Conversational apps | 3020 |
| **[Botpress](https://botpress.com)** | Chatbot platform | 3021 |
| **[Rasa](https://rasa.com)** | ML chatbot framework | 5005 |
| **[RAGApp](https://ragapp.io)** | RAG application builder | 3005 |

### 📊 Data & Analytics

| Service | Description | Port |
|---------|-------------|------|
| **[Metabase](https://metabase.com)** | Business intelligence | 3012 |
| **[Superset](https://superset.apache.org)** | Data exploration | 8088 |
| **[Grafana](https://grafana.com)** | Metrics visualization | 3013 |
| **[Prometheus](https://prometheus.io)** | Monitoring system | 9090 |
| **[MLflow](https://mlflow.org)** | ML lifecycle | 5000 |
| **[ClearML](https://clear.ml)** | ML operations | 8093 |
| **[Label Studio](https://labelstud.io)** | Data labeling | 8092 |
| **[Langsmith](https://langsmith.com)** | LLM observability | 8005 |
| **[Langfuse](https://langfuse.com)** | AI observability | 8006 |

### 🔄 Workflow Orchestration

| Service | Description | Port |
|---------|-------------|------|
| **[Temporal](https://temporal.io)** | Workflow engine | 8089 |
| **[Airflow](https://airflow.apache.org)** | Workflow platform | 8090 |
| **[Prefect](https://prefect.io)** | Dataflow automation | 4200 |
| **[Dagster](https://dagster.io)** | Data orchestrator | 3014 |
| **[Windmill](https://windmill.dev)** | Developer platform | 8091 |

### 🛠️ Infrastructure

| Service | Description | Port |
|---------|-------------|------|
| **[Portainer](https://portainer.io)** | Docker management | 9000 |
| **[Redis](https://redis.io)** | Cache & queue | 6379 |
| **[RabbitMQ](https://rabbitmq.com)** | Message broker | 15672 |
| **[Jupyter](https://jupyter.org)** | Notebooks | 8888 |
| **[Gotenberg](https://gotenberg.dev)** | Document API | 3030 |
| **[SearXNG](https://searxng.org)** | Meta search engine | 8003 |
| **[Crawl4AI](https://crawl4ai.com)** | Web crawler | API |
| **[Mailpit](https://mailpit.axllent.org)** | Email testing | 8025 |

### 🎯 Specialized AI Tools

| Service | Description | Port |
|---------|-------------|------|
| **[Postiz](https://postiz.com)** | Social media AI | 3006 |
| **[PrivateAI](https://private-ai.com)** | Privacy-preserving AI | 8004 |
| **[BentoML](https://bentoml.com)** | Model serving | 3031 |

---

## 🚀 Installation

### Prerequisites

- **OS**: Windows 10/11, Ubuntu 20.04+, macOS 12+
- **RAM**: Minimum 8GB (16GB+ recommended for all services)
- **Storage**: 50GB+ free space
- **Docker**: Will be installed automatically if not present

### Quick Start

#### Windows Installation

1. **Download the installer**:
   ```batch
   git clone https://github.com/judetelan/ai-launchkit
   cd ai-launchkit
   ```

2. **Run as Administrator**:
   ```batch
   AI-LAUNCHKIT-INSTALLER.bat
   ```

3. **Select services**:
   - Use arrow keys to navigate
   - Press SPACE to toggle selection
   - Press ENTER to confirm

4. **Wait for installation** (10-15 minutes)

#### Linux/Mac Installation

1. **Clone and run**:
   ```bash
   git clone https://github.com/judetelan/ai-launchkit
   cd ai-launchkit
   chmod +x archon-installer.sh
   ./archon-installer.sh
   ```

2. **Follow the interactive menu**

### Service Selection Modes

The installer offers multiple installation modes:

- **Quick Install** - Essential services (Archon, n8n, Ollama, Qdrant)
- **Custom** - Choose exactly what you need
- **Full** - Install all 50+ services (requires 32GB+ RAM)
- **Minimal** - Core services only
- **AI Development** - Development-focused stack
- **Data Science** - Analytics and ML tools
- **Automation** - Workflow and automation tools
- **Chat & LLM** - All chat interfaces and LLMs

### Post-Installation

1. **Add API Keys** (optional):
   ```bash
   nano .env
   # Add your keys:
   OPENAI_API_KEY=sk-...
   ANTHROPIC_API_KEY=sk-ant-...
   ```

2. **Restart services**:
   ```bash
   docker compose restart
   ```

3. **Access services**:
   - Check `CREDENTIALS.txt` for all URLs
   - Default: http://localhost:[PORT]

---

## 📋 Configuration

### Environment Variables

All configuration is in `.env`:

```bash
# Core Settings
TZ=UTC
POSTGRES_PASSWORD=postgres
REDIS_PASSWORD=redis

# API Keys (Optional)
OPENAI_API_KEY=
ANTHROPIC_API_KEY=
GROQ_API_KEY=
GOOGLE_API_KEY=
HUGGINGFACE_TOKEN=

# Service Ports
ARCHON_UI_PORT=3737
N8N_PORT=5678
FLOWISE_PORT=3000
# ... etc
```

### Database Access

- **PostgreSQL**: `localhost:5432`
  - User: `postgres`
  - Password: `postgres`
  - Databases: Created automatically for each service

- **Supabase Studio**: `http://localhost:54323`
  - Full database management UI
  - REST API at `http://localhost:54321`

### Shared Volumes

```
./shared/   → /data/shared   # Shared between all services
./media/    → /data/media    # Media files
./temp/     → /data/temp     # Temporary processing
./volumes/  → Service-specific persistent data
```

---

## 🔧 Troubleshooting

### Common Issues

#### Services Not Starting

```bash
# Check status
docker ps -a

# View logs
docker logs [container-name]

# Restart specific service
docker compose restart [service-name]

# Full restart
docker compose down
docker compose up -d
```

#### Archon Server Unhealthy

This is usually due to database migration not running:

```bash
# Run migration manually
docker exec -i supabase-db psql -U postgres -d postgres < archon/migration/complete_setup.sql

# Restart Archon
docker compose restart archon-server
```

#### Port Conflicts

If you get "port already in use" errors:

1. Check what's using the port:
   ```bash
   # Windows
   netstat -ano | findstr :PORT

   # Linux/Mac
   lsof -i :PORT
   ```

2. Either stop the conflicting service or change the port in `.env`

#### Memory Issues

For systems with limited RAM:

1. Start with minimal services:
   ```bash
   docker compose up -d supabase-db supabase-kong archon-server
   ```

2. Add services gradually:
   ```bash
   docker compose up -d n8n
   docker compose up -d ollama
   ```

### Reset Everything

```bash
# Stop all services
docker compose down

# Remove all data (WARNING: This deletes everything!)
rm -rf volumes/

# Start fresh
./archon-installer.sh
```

---

## 🛡️ Security Notes

- **Default Passwords**: Change them in production!
- **Firewall**: Services are exposed on localhost only by default
- **API Keys**: Store securely, never commit to git
- **Network**: All services share an isolated Docker network

---

## 📚 Documentation

### Service Documentation

- [Archon OS Docs](https://github.com/opendevin/archon)
- [n8n Documentation](https://docs.n8n.io)
- [Flowise Docs](https://docs.flowiseai.com)
- [Ollama Guide](https://ollama.com/library)
- [Supabase Docs](https://supabase.com/docs)

### Useful Commands

```bash
# View all services
docker compose ps

# Stop a specific service
docker compose stop [service-name]

# View service logs
docker compose logs -f [service-name]

# Execute commands in container
docker exec -it [container-name] bash

# Update all images
docker compose pull

# Clean up unused resources
docker system prune -a
```

---

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

---

## 📜 License

This project is licensed under the Apache License 2.0 - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

Special thanks to the original authors and maintainers whose work inspired this project:

- **[Friedemann Schuetz](https://github.com/freddy-schuetz)** - Creator of the original [AI LaunchKit](https://github.com/freddy-schuetz/ai-launchkit), which provided the foundation and comprehensive service collection for this project
- **[Cole Medin](https://github.com/coleam00)** - Creator of [Archon OS](https://github.com/coleam00/Archon), the powerful AI agent platform that powers the core functionality
- **[Kossakovsky](https://github.com/kossakovsky)** - Creator of [n8n-installer](https://github.com/kossakovsky/n8n-installer), whose installation patterns influenced the batch installer design
- All the amazing open-source AI projects included in this platform

This project stands on the shoulders of giants. The Ultimate AI LaunchKit is a tribute to the incredible open-source AI community and aims to make their combined work more accessible to everyone.

---

<div align="center">

**Ready to launch your local AI platform?**

[⭐ Star this repo](https://github.com/judetelan/ai-launchkit) • [🐛 Report issues](https://github.com/judetelan/ai-launchkit/issues) • [💬 Get help](https://github.com/judetelan/ai-launchkit/discussions)

</div>