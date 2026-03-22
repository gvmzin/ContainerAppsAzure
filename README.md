# � Docker + Azure Container Apps - Blog Deployment

Documentação completa sobre containerização e deploy de uma aplicação (landing page) utilizando **Docker** e **Azure Container Apps**.
---

## 🎯 Resumo Executivo

Este projeto demonstra um **workflow completo de production** desde o desenvolvimento até o deploy em cloud:

```
📝 index.html (aplicação)
    ↓
🐳 Dockerfile (containerização)
    ↓
🔨 docker build (local)
    ↓
📤 docker push (Azure Registry)
    ↓
☁️ Azure Container Apps (deploy)
    ↓
🌐 https://blog-gustavo-app.bravecoast-409792a6.eastus.azurecontainerapps.io
```

**Resultado:** Aplicação online, escalável e pronta para produção ✅

---
## 📋 Visão Geral

Este projeto demonstra um workflow **production-ready** de:

- **📦 Containerização**: Docker para empacotar aplicações de forma consistente
- **☁️ Cloud Deployment**: Azure Container Apps para orquestração e escalabilidade
- **🔒 Registry Privado**: Azure Container Registry (ACR) para versionamento de imagens
- **🌐 Networking**: Exposição pública com ingress automático

### Aplicação de Exemplo
A aplicação sendo deployada é uma **landing page moderna** de blog (HTML5 + CSS3 + JS vanilla), servida via **Nginx**.

### 📚 Índice de Seções

- [🎯 Resumo Visual](#-resumo-visual)
- [🏗️ Arquitetura de Deployment](#-arquitetura-de-deployment)
- [🐳 Docker Fundamentals](#-docker-fundamentals)
- [☁️ Azure Container Apps](#-azure-container-apps)
- [🚀 Passo a Passo do Deploy](#-passo-a-passo-do-deploy)
- [📸 Galeria Visual](#-galeria-visual---passo-a-passo-do-deploy)
- [🔍 Monitoramento](#-monitoramento-e-troubleshooting)
- [💡 Decisões Técnicas](#-segurança-boas-práticas)

### URL de Produção
🔗 [blog-gustavo-app.bravecoast-409792a6.eastus.azurecontainerapps.io](https://blog-gustavo-app.bravecoast-409792a6.eastus.azurecontainerapps.io)

### 🎨 Landing Page em Produção

A aplicação está funcionando e acessível publicamente:

![Landing Page Funcionando](img/containerappsAplicacaoOnline.png)

---

## 🏗️ Arquitetura de Deployment

```
┌─────────────────────────────────────────────────────────┐
│           Azure Subscription                            │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  ┌──────────────────────────────────────────────────┐  │
│  │  Resource Group: cointainerappslabdio003gustavo  │  │
│  ├──────────────────────────────────────────────────┤  │
│  │                                                  │  │
│  │  ┌─────────────────────────────────────────┐   │  │
│  │  │ Azure Container Registry (ACR)          │   │  │
│  │  │ Name: cointainerappslabdiogustavo       │   │  │
│  │  │ SKU: Basic                              │   │  │
│  │  │ Image: blog-gustavo-app:latest          │   │  │
│  │  └─────────────────────────────────────────┘   │  │
│  │           ↓ (pull image)                        │  │
│  │  ┌─────────────────────────────────────────┐   │  │
│  │  │ Container App Environment                │   │  │
│  │  │ Name: cointainerappslabdio003gustavo-env│   │  │
│  │  │ Location: East US                       │   │  │
│  │  └─────────────────────────────────────────┘   │  │
│  │           ↓ (hosts)                            │  │
│  │  ┌─────────────────────────────────────────┐   │  │
│  │  │ Container App                           │   │  │
│  │  │ Name: blog-gustavo-app                  │   │  │
│  │  │ Port: 80 (HTTP)                         │  │  │
│  │  │ Ingress: External (Public IP)           │   │  │
│  │  └─────────────────────────────────────────┘   │  │
│  │                                                  │  │
│  └──────────────────────────────────────────────────┘  │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

---

## 🏗️ Stack Tecnológico

| Componente | Tecnologia | Versão |
|-----------|-----------|--------|
| **Base Image** | Nginx | latest |
| **Container Runtime** | Docker | 20.10+ |
| **Orquestração** | Azure Container Apps | - |
| **Registry** | Azure Container Registry | Basic SKU |
| **Aplicação** | HTML5 + CSS3 + JS | Vanilla (sem deps) |

### Estrutura de Arquivos do Projeto
```
blog/
├── index.html           # Conteúdo web servido pelo Nginx
├── Dockerfile           # Definição da imagem Docker
├── scripts.ps1          # Comandos de deployment
├── README.md            # Esta documentação
└── img/                 # Diretório para assets (futuro)
```

---

## � Docker Fundamentals

### O que é Docker?

Docker é uma plataforma de **containerização** que:
- 📦 Empacota a aplicação + dependências + runtime em uma unidade isolada
- 🔄 Garante consistência entre ambientes (dev → staging → prod)
- ⚡ Inicia containers em **milissegundos** (vs VMs em minutos)
- 🔒 Oferece isolamento de processos e recursos

### Conceitos-Chave

| Conceito | Descrição |
|---------|-----------|
| **Image** | Blueprint imutável (template) da aplicação. Contém código, dependências, configs. |
| **Container** | Instância em execução de uma Image. É isolado e efêmero. |
| **Dockerfile** | Arquivo de texto com instruções para construir uma Image. |
| **Registry** | Repositório centralizado de imagens (DockerHub, ACR, etc). |
| **Tag** | Versão/identificador de uma imagem (ex: `blog:v1.0`, `blog:latest`). |

### Por que Docker neste Projeto?

✅ **Reprodutibilidade**: Funciona em Windows, Mac, Linux identicamente  
✅ **Versionamento**: Cada build gera uma nova imagem com histórico completo  
✅ **CI/CD**: Integração perfeita com pipelines de automação  
✅ **Escalabilidade**: Fácil criar múltiplos containers da mesma imagem  
✅ **Isolamento**: Cada container tem seu próprio OS, sistema de arquivos, rede

---

## 📦 Dockerfile: Dissecação Linha a Linha

```dockerfile
FROM nginx:latest
```
**O quê:** Especifica a imagem base (parent image)  
**Por quê:** Nginx é leve (~150MB), otimizado para servir conteúdo estático  
**Alternativas:** httpd, lighttpd, php:apache  

```dockerfile
# Copia arquivos de configuração personalizados (opcional)
#COPY nginx.conf /etc/nginx/nginx.conf
```
**Comentado:** Permite customizar a configuração do Nginx (gzip, cache headers, etc)

```dockerfile
COPY index.html /usr/share/nginx/html/index.html
```
**O quê:** Copia arquivo do host para inside of the container  
**Contexo:** `/usr/share/nginx/html/` é a pasta default que Nginx serve

```dockerfile
EXPOSE 80
```
**O quê:** Documenta que o container escuta na porta 80  
**Nota:** Não publica a porta automaticamente, apenas documentação

### Build e Layering

Quando você executa `docker build`:

```
Step 1/4: FROM nginx:latest
↓
Creates Layer 1: Base Nginx image (~150MB)

Step 2/4: COPY index.html ...
↓
Creates Layer 2: HTML file (~50KB)

Step 3/4: EXPOSE 80
↓
Creates Layer 3: Metadata (porta)

Step 4/4: (final)
↓
Final Image: ~150MB
```

**Cada comando ADD/COPY/RUN = 1 Layer**

### Image vs Container

```
IMAGE (Dockerfile)          CONTAINER (runtime)
├─ Immutable              ├─ Ephemeral
├─ Template               ├─ Instance
├─ Stored no disk/registry ├─ Process em execução
└─ Compartilhado          └─Isolado (seu próprio filesystem)
```

---

## ☁️ Azure Container Apps: O que é?

Azure Container Apps é um serviço **serverless** que:

- 🎯 **Abstrai Kubernetes**: Você não gerencia clusters, nós, ou networking complexo
- 🔄 **Auto-scaling**: Cresce/encolhe baseado em demanda
- 🌍 **HTTPS automático**: Certificados Let's Encrypt integrados
- 💰 **Pricing justo**: Pague apenas pelo que usa
- 📊 **Observabilidade**: Logs, métricas, traces integrados
- 🚀 **Deploy rápido**: De código a produção em minutos

### Infraestrutura Criada no Azure

Todos os recursos foram criados com sucesso no portal Azure:

![Resource Group Azure](img/containerappsresourcegroup.png)

**Recursos visíveis:**
- ✅ Container App (`blog-gustavo-app`)
- ✅ Container Registry (`cointainerappslabdiogustavo`)
- ✅ Environment (`cointainerappslabdio003gustavo-env`)
- ✅ Log Analytics

### Container App em Execução

![Container App Running](img/containerappsAplicacao.png)

**Status:** 🟢 **Running** - Aplicação ativa e acessível

### Quando Usar Container Apps vs Alternativas?

| Serviço | Melhor Para | Trade-offs |
|---------|-----------|-----------|
| **Container Apps** | Apps containerizadas simples, APIs, workers | Menos controle que K8s |
| **App Service** | .NET, Node, Python sem containers | Menos flexível |
| **AKS** | Workloads complexos, múltiplos containers | Mais caro, complex |
| **Lambda/Functions** | Funções serverless, eventos | Timeout, stateless |

Para este projeto: **Container Apps é perfeito** ✅

---

## 🚀 Passo a Passo do Deploy

### Pré-requisitos Obrigatórios

```powershell
# 1. Azure CLI instalado e atualizado
az --version

# 2. Docker instalado localmente
docker --version

# 3. Logado no Azure (conta ativa)
az account show

# 4. Tenant ID disponível
# Usar: az login --tenant <TENANT_ID>
```

### **Etapa 1: Build da Imagem Docker Localmente**

```powershell
docker build -t blog-gustavo-app:latest .
```

**O que acontece:**
1. Docker processa o Dockerfile no diretório atual (`.`)
2. Executa cada instrução (FROM, COPY, EXPOSE) sequencialmente
3. Cria camadas (layers) que são cacheadas
4. Tagueia a imagem final como `blog-gustavo-app:latest`

**Resultado:**
```
Successfully built abc123def456
Successfully tagged blog-gustavo-app:latest
```

**Verificar:**
```powershell
docker images | grep blog-gustavo-app
# REPOSITORY             TAG      IMAGE ID      CREATED      SIZE
# blog-gustavo-app       latest   abc123def456  2 mins ago   150MB
```

### **Etapa 2: Teste Local com Docker (Opcional)**

```powershell
docker run -d -p 8080:80 --name blog-gustavo-app blog-gustavo-app:latest
```

**Flags explicadas:**
- `-d`: Detached mode (background)
- `-p 8080:80`: Map porta 8080 local → 80 do container
- `--name`: ID do container para referência futura

**Resultado:** Container em execução localmente  
**URL:** http://localhost:8080

**Verificar:**
```powershell
docker ps
# CONTAINER ID   IMAGE                    PORTS              STATUS
# xyz789abc123   blog-gustavo-app:latest  0.0.0.0:8080->80   Up 2 seconds

# Ver logs
docker logs blog-gustavo-app

# Parar
docker stop blog-gustavo-app
docker rm blog-gustavo-app
```

### **Etapa 3: Autenticação no Azure**

```powershell
az login --tenant 72f34dc3-a7b5-4207-ae4a-30230e3d6964
```

**O que faz:**
- Abre navegador com login interativo
- Redireciona para específico tenant ID
- Salva token de autenticação localmente

**Verificar:**
```powershell
az account show
# {
#   "id": "subscription-id",
#   "tenantId": "tenant-id",
#   "isDefault": true,
#   "name": "Your Subscription"
# }
```

### **Etapa 4: Criar Resource Group**

```powershell
az group create `
  --name cointainerappslabdio003gustavo `
  --location eastus
```

**O que é:** Container lógico de recursos Azure que:
- Agrupa recursos relacionados
- Define localização/região
- Herança de permissões
- Facilita limpeza (delete tudo de uma vez)

**Resultado:**
```json
{
  "id": "/subscriptions/.../resourceGroups/cointainerappslabdio003gustavo",
  "location": "eastus",
  "name": "cointainerappslabdio003gustavo",
  "properties": {
    "provisioningState": "Succeeded"
  }
}
```

### **Etapa 5: Criar Azure Container Registry (ACR)**

```powershell
az acr create `
  --resource-group cointainerappslabdio003gustavo `
  --name cointainerappslabdiogustavo `
  --sku Basic
```

**O que é:** Seu registry privado (tipo DockerHub, mas no Azure)

**SKU Comparação:**
| SKU | Armazenamento | Login Simultâneos | Preço |
|-----|---------------|------------------|-------|
| **Basic** | 10 GB | 1 | $5/mês |
| Standard | 100 GB | 3 | $25/mês |
| Premium | 1 TB | 100 | $250/mês |

**Resultado:** Registry criado  
**Login URL:** cointainerappslabdiogustavo.azurecr.io

### Container Registry no Azure

O registry foi criado e está armazenando suas imagens:

![Container Registry](img/containerappsContainerRegistry.png)

**Credenciais de acesso:**
- 🔑 **Admin User:** cointainerappslabdiogustavo
- 🔐 **Login Server:** cointainerappslabdiogustavo.azurecr.io

### **Etapa 6: Login no ACR**

```powershell
az acr login --name cointainerappslabdiogustavo
```

**O que faz:**
- Autentica Docker cliente contra seu ACR privado
- Salva credenciais localmente em `~/.docker/config.json`
- Permite fazer push de imagens

**Resultado:**
```
Login Succeeded
```

### **Etapa 7: Taguear a Imagem Docker**

```powershell
docker tag blog-gustavo-app:latest `
  cointainerappslabdiogustavo.azurecr.io/blog-gustavo-app:latest
```

**O que faz:** Cria um alias ponando para seu registry:
```
LOCAL:  blog-gustavo-app:latest
    ↓ (same image)
REMOTE: cointainerappslabdiogustavo.azurecr.io/blog-gustavo-app:latest
```

**Verificar:**
```powershell
docker images | grep blog-gustavo-app
# REPOSITORY                                              TAG      IMAGE ID
# blog-gustavo-app                                        latest   abc123...
# cointainerappslabdiogustavo.azurecr.io/blog-gustavo-app latest   abc123...  (same ID!)
```

### **Etapa 8: Push da Imagem para ACR**

```powershell
docker push cointainerappslabdiogustavo.azurecr.io/blog-gustavo-app:latest
```

**O que faz:** Envia a imagem + suas layers para o registry Azure

**Processo:**
1. Calcula hash de cada layer
2. Verifica quais layers já existem no registry (cache)
3. Push apenas das layers novas
4. Atualiza índice do repositório

**Resultado:**
```
Pushing [==================================================>] 100%
```

**Verificar:**
```powershell
az acr repository list --name cointainerappslabdiogustavo --output table
# REPOSITORY
# blog-gustavo-app

az acr repository show-tags --name cointainerappslabdiogustavo --repository blog-gustavo-app
# latest
```

### **Etapa 9: Criar Container App Environment**

```powershell
az containerapp env create `
  --name cointainerappslabdio003gustavo-env `
  --resource-group cointainerappslabdio003gustavo `
  --location eastus
```

**O que é:** Ambiente Kubernetes gerenciado que:
- Provê networking entre containers
- Gerencia ingress/loadbalancing
- Fornece observabilidade (logs, métricas)
- Suporta auto-scaling

**Paralelismo:** Você pode ter múltiplos Container Apps no mesmo environment, compartilhando infraestrutura.

### **Etapa 10: Criar Container App**

```powershell
az containerapp create `
  --name blog-gustavo-app `
  --resource-group cointainerappslabdio003gustavo `
  --environment cointainerappslabdio003gustavo-env `
  --image cointainerappslabdiogustavo.azurecr.io/blog-gustavo-app:latest `
  --target-port 80 `
  --ingress 'external' `
  --registry-server cointainerappslabdiogustavo.azurecr.io `
  --registry-username cointainerappslabdiogustavo `
  --registry-password $env:ACR_PASSWORD
```

**Parâmetros explicados:**

| Parâmetro | Significado |
|-----------|-----------|
| `--name` | ID único do container app |
| `--resource-group` | RG onde será criado |
| `--environment` | Ambiente Container Apps a usar |
| `--image` | URI completa da imagem no ACR |
| `--target-port 80` | Porta interna que app escuta |
| `--ingress external` | Expõe publicamente (vs internal) |
| `--registry-*` | Credenciais para pull do ACR |

**O que acontece no backend:**
1. Azure cria containers VM/pod no Kubernetes
2. Configura networking (VPC, service mesh)
3. Atribui IP público
4. Configura load balancer
5. Inicia o container com sua imagem

### Visão Geral dos Container Apps

Aqui está o painel de gerenciamento com todos os recursos:

![Container Apps Overview](img/containerapps.png)

**Recursos visíveis no painel:**
- 📦 **blog-gustavo-app** - Container App principal (Running)
- 📦 **Environment** - cointainerappslabdio003gustavo-env
- 🔒 **Container Registry** - cointainerappslabdiogustavo
- 📊 **Log Analytics** - Monitoramento automático

**Resultado:**
```json
{
  "name": "blog-gustavo-app",
  "id": "/subscriptions/.../containerApps/blog-gustavo-app",
  "configuration": {
    "ingress": {
      "fqdn": "blog-gustavo-app.bravecoast-409792a6.eastus.azurecontainerapps.io",
      "external": true
    }
  }
}
```

✅ **SUCESSO!** Sua aplicação está online 🎉

---

## � Galeria Visual - Passo a Passo do Deploy

### 1️⃣ Resource Group Criado

Todos os recursos organizados em um único resource group:

![Resource Group](img/containerappsresourcegroup.png)

### 2️⃣ Container Registry Configurado

Registry privado para armazenar imagens Docker:

![Container Registry Setup](img/containerappsContainerRegistry.png)

### 3️⃣ Container App Ambiente

Ambiente Kubernetes gerenciado configurado:

![Container App Environment](img/containerapps.png)

### 4️⃣ Container App em Execução

Aplicação rodando e pronta para servir tráfego:

![Container App Running](img/containerappsAplicacao.png)

### 5️⃣ Landing Page Online

Landing page acessível e funcionando em produção:

![Landing Page Production](img/containerappsAplicacaoOnline.png)

✨ **Todo o pipeline visual do deploy de início a fim!**

---

## �🔍 Monitoramento e Troubleshooting

### Verificar Status do Container App

```powershell
az containerapp show `
  --name blog-gustavo-app `
  --resource-group cointainerappslabdio003gustavo
```

**Procurar por:**
- `provisioningState`: "Succeeded" ✅
- `runningStatus`: "Running" ✅
- `outboundIpAddresses`: [ ... ]

### Ver Logs do Container

```powershell
az containerapp logs show `
  --name blog-gustavo-app `
  --resource-group cointainerappslabdio003gustavo `
  --stream
```

**Output esperado (Nginx):**
```
172.16.0.1 - - [22/Mar/2026:10:30:45 +0000] "GET / HTTP/1.1" 200 ...
```

---

## 💡 Decisões Técnicas e Aprendizados

### 1. **Por que Docker?**
- Garante que a aplicação funcione em qualquer ambiente
- Versionamento da aplicação completa
- Facilita CI/CD

### 2. **Por que Azure Container Apps?**
- Abstrai a complexidade do Kubernetes
- Auto-scaling automático
- HTTPS automático
- Suporte a container registry privado
- Preço competitivo

### 3. **Por que Nginx?**
- Específico para servir conteúdo estático
- Consumo mínimo de recursos
- Performance excelente

### 4. **Segurança Observada**
- ⚠️ **IMPORTANTE**: A senha do registry está hardcoded no script
  - **Solução Better**: Usar Azure Managed Identity ou Key Vault
  - Manter senhas em variáveis de ambiente

### 5. **Responsividade Mobile**
- Media queries para < 768px
- Menu hamburger com toggle JS
- Grid responsivo (grid auto-fit)

---

## 🔧 Comandos Úteis

### Verificar status do container app
```powershell
az containerapp show \
  --name blog-gustavo-app \
  --resource-group cointainerappslabdio003gustavo
```

### Ver logs
```powershell
az containerapp logs show \
  --name blog-gustavo-app \
  --resource-group cointainerappslabdio003gustavo \
  --stream
```

### Atualizar imagem
```powershell
docker push cointainerappslabdiogustavo.azurecr.io/blog-gustavo-app:v2

az containerapp update \
  --name blog-gustavo-app \
  --resource-group cointainerappslabdio003gustavo \
  --image cointainerappslabdiogustavo.azurecr.io/blog-gustavo-app:v2
```

### Deletar tudo (cuidado!)
```powershell
az group delete --name cointainerappslabdio003gustavo --yes
```

---

## 🎯 Performance e Otimizações

### CSS & JavaScript Otimizados
- ✅ CSS inline (sem requisições externas)
- ✅ JavaScript vanilla (sem dependências)
- ✅ Sem fontes externas (usando font-family system)
- ✅ Animações com `transform` (GPU accelerated)

### Intersection Observer
Reduz rerender desnecessários:
- Anima cards apenas quando visíveis
- Melhora performance em páginas longas

### Responsividade
- Mobile-first media queries
- Flexbox e Grid modernos
- Scroll behavior smooth

---

## 📱 Suporte a Dispositivos

✅ Desktop (1920px+)
✅ Tablet (768px - 1024px)
✅ Mobile (< 768px)

---

## 🚀 Próximos Passos (Roadmap)

1. **CI/CD Pipeline**: GitHub Actions para deploy automático
2. **Custom Domain**: blog.gustavo.com → URL bonitinha
3. **CMS Backend**: Painel administrativo para gerenciar posts
4. **Banco de Dados**: PostgreSQL com posts dinâmicos
5. **Comments**: Sistema de comentários
6. **Analytics**: Google Analytics / Plausible
7. **Search**: Busca de posts
8. **Dark Mode**: Toggle entre temas

---

## 📚 Referências

- [Azure Container Apps Docs](https://learn.microsoft.com/pt-br/azure/container-apps/)
- [Docker Documentation](https://docs.docker.com/)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [MDN Web Docs](https://developer.mozilla.org/)

---

## 📝 Notas Finais

Este projeto demonstra um workflow completo de:
- ✅ Desenvolvimento frontend moderno
- ✅ Containerização eficiente
- ✅ Cloud deployment escalável
- ✅ Best practices em DevOps

**Total de etapas até produção:** 10 passos bem definidos e reproduzíveis!

