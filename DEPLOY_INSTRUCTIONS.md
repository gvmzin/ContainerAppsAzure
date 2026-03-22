# Como Usar o Script de Deployment

## ⚠️ Segurança Primeiro

**NUNCA** coloque credenciais diretamente no arquivo `scripts.ps1`!

Este script usa **variáveis de ambiente** para credenciais, garantindo que você possa fazer push para GitHub com segurança.

---

## 🔑 Configurar Credenciais (Local)

### Passo 1: Recuperar Credenciais do ACR

```powershell
$acr_password = az acr credential show `
  --name cointainerappslabdiogustavo `
  --query passwords[0].value `
  --output tsv

Write-Host $acr_password
```

### Passo 2: Definir Variáveis de Ambiente

```powershell
# Define para a sessão atual (PowerShell)
$env:ACR_USERNAME = "cointainerappslabdiogustavo"
$env:ACR_PASSWORD = "seu-password-aqui"
```

**Ou, para persistência (salva no sistema):**

```powershell
# Adiciona variável de ambiente permanente
[Environment]::SetEnvironmentVariable("ACR_USERNAME", "cointainerappslabdiogustavo", "User")
[Environment]::SetEnvironmentVariable("ACR_PASSWORD", "seu-password-aqui", "User")

# Reabra o terminal para as mudanças entrarem em efeito
```

### Passo 3: Preencher Tenant ID no Script

Edite `scripts.ps1` e atualize:

```powershell
$TENANT_ID = "72f34dc3-a7b5-4207-ae4a-30230e3d6964"  # Seu Tenant ID
```

---

## 🚀 Executar o Script

```powershell
# Navegue até o diretório do projeto
cd C:\Users\gusta\Documents\programação\programacao\blog

# Execute o script
.\scripts.ps1
```

### Exemplo de Output

```
🔍 Validating configuration...
✅ Configuration valid
🐳 Building Docker image...
...
🚀 Creating Container App: blog-gustavo-app...
✅ Container App created successfully

╔════════════════════════════════════════════════════════════╗
║           🎉 DEPLOYMENT SUCCESSFUL! 🎉                    ║
╚════════════════════════════════════════════════════════════╝

📋 Container App Info:
   Name:   blog-gustavo-app
   Status: Running

🔗 Access your application:
   https://blog-gustavo-app.bravecoast-409792a6.eastus.azurecontainerapps.io
```

---

## 🔄 Atualizar Aplicação Depois

Se você fizer changes no `index.html`:

```powershell
# Simplesmente execute o script novamente
.\scripts.ps1

# Ou use o comando de update:
# (o script trata isso automaticamente)
```

---

## 🛡️ Boas Práticas

✅ **DO:**
- Use variáveis de ambiente para credenciais
- Commit apenas o `scripts.ps1` (sem secrets)
- Use `.gitignore` para arquivos sensíveis
- Rotacione senhas regularmente

❌ **DON'T:**
- Commitar credenciais no código
- Compartilhar `.env` files
- Usar a mesma senha em múltiplos serviços
- Deixar credenciais em histórico do terminal

---

## 📝 Para CI/CD (GitHub Actions)

Se você quiser automatizar o deploy:

1. Adicione Secrets no GitHub:
   - `ACR_USERNAME`
   - `ACR_PASSWORD`
   - `TENANT_ID`

2. Use em um workflow:

```yaml
# .github/workflows/deploy.yml
name: Deploy

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Run deployment script
        env:
          ACR_USERNAME: ${{ secrets.ACR_USERNAME }}
          ACR_PASSWORD: ${{ secrets.ACR_PASSWORD }}
          TENANT_ID: ${{ secrets.TENANT_ID }}
        run: |
          # Converter para PowerShell, rodar, etc
```

---

**Segurança = Seu Maior Ativo** 🔐
