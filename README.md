# 🚀 Ambiente Docker para Projeto Laravel + Vue3 + Soketi

Este projeto fornece um ambiente Docker completo para desenvolvimento local com **Laravel 12**, **Vue3 (Options API) + Vite**, **Soketi** e **Redis**.

O ambiente é configurável via `.env`, permitindo múltiplos projetos com nomes de pastas diferentes para backend e frontend.

---

> # 💻 Pré-requisitos e Instalação do WSL + Docker

Antes de subir o ambiente, siga estes passos:

## 1️⃣ Instalar WSL (Windows Subsystem for Linux)

1. Abra PowerShell como administrador e execute:
```
wsl --install
```
2. Escolha a distribuição Linux desejada (recomendo Ubuntu 22.04).
3. Reinicie o computador.
4. Configure seu usuário Linux e senha.

## 2️⃣ Atualizar WSL e pacotes
```
sudo apt update && sudo apt upgrade -y
```

## 3️⃣ Instalar Docker dentro do WSL

1. Adicione o repositório oficial Docker:
```
sudo apt install ca-certificates curl gnupg lsb-release -y
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list /dev/null
```
2. Instale o Docker:
```
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose
```
3. Teste a instalação, se os comandos não funcionarem tente reiniciar o wsl (passo 5):
```
docker --version
docker-compose version
```
4. Permita rodar Docker sem `sudo`:
```
sudo usermod -aG docker $USER
```
5. Reinicie o WSL (`wsl --shutdown`) e abra novamente.

---

> # 📂 Criar pasta raiz do projeto e clonar repositórios

1. Crie a pasta raiz do projeto, por exemplo:
```
mkdir ~/novaestrutura
cd ~/novaestrutura
```
2. Clone o backend:
```
git clone <URL_DO_BACKEND> backend-sales-performance-ia
```
3. Clone o frontend:
```
git clone <URL_DO_FRONTEND> frontend-sales-performance-ia-dev
```
4. Crie a pasta `docker` dentro da raiz e coloque os arquivos conforme estrutura abaixo.

---

> # 📁 Estrutura de Pastas

```
novaestrutura/
├─ backend-${PROJECT_NAME}/         # Código Laravel
│  ├─ app/
│  ├─ config/
│  └─ ... 
├─ frontend-${FRONTEND_FOLDER}/     # Código Vue3/Vite
│  ├─ src/
│  ├─ public/
│  └─ package.json
├─ docker/
│  ├─ php/
│  │  └─ Dockerfile
│  ├─ nginx/
│  │  ├─ Dockerfile
│  │  ├─ site.conf.template
│  │  └─ docker-entrypoint.sh
│  ├─ soketi/
│  │  ├─ Dockerfile
│  │  ├─ soketi.json.template
│  │  └─ docker-entrypoint.sh
│  ├─ node-helper/
│  │  └─ Dockerfile
│  └─ docker-compose.yml
└─ .env                             # Configurações de variáveis de ambiente
```
⚠️ Certifique-se que as pastas frontend e backend existem e que `package.json` do frontend esteja presente.

---

> # 📝 Configuração do .env

Crie ou ajuste o arquivo `.env` na raiz do docker, já existe um `.envExample` que pode ser renomeado para `.env`:

## Nome do projeto
```
PROJECT_NAME=sales-performance-ia
```

## Pastas do projeto
```
BACKEND_FOLDER=backend-sales-performance-ia
FRONTEND_FOLDER=frontend-sales-performance-ia-dev
```

## Portas do host
```
NGINX_HOST_PORT=8080
VITE_HOST_PORT=5173
REDIS_HOST_PORT=6379
SOKETI_HOST_PORT=6001
SOKETI_METRICS_HOST_PORT=9601
```

🔹 Dica: O nome das pastas deve refletir a estrutura real. O Docker monta volumes diretamente do host.

---

> # 🐳 Subindo o Ambiente

## Build e start dos containers
```
docker-compose up -d --build
```

⚠️ Se houver containers órfãos ou problemas de cache, use:
```
docker-compose down --remove-orphans
docker-compose up -d --build
```

## Verificar containers rodando
```
docker ps
```

Exemplo de saída esperada:
```
CONTAINER NAME                  PORTS
sales-performance-ia_nginx      0.0.0.0:8080->80
node-helper                      0.0.0.0:5173->5173
sales-performance-ia_php
sales-performance-ia_redis      0.0.0.0:6379->6379
sales-performance-ia_soketi     0.0.0.0:6001->6001
```

---

> # 🔧 Node Helper - Frontend Dinâmico

O container node-helper é responsável por rodar o frontend:

## Acessar o container
```
docker exec -ti nome-do-projeto_node_helper sh
```

## Instalar dependências
```
npm i
```

## Rodar Vite em modo dev (porta 5173)
```
npm run dev
```

---

> # 🔧 Servidor local - Backend Dinâmico

O container do php é responsável por rodar nos ajudar a rodar comandos artisan/composer:

## Acessar o container
```
docker exec -ti nome-do-projeto_php bash
```

## Instalar dependências
```
composer install
```

## Detalhes importantes
Para rodar Horizon, limpar cache, rodar migrations ou outros comandos Artisan/Composer voce deve estar dentro do container

```
php artisan horizon - php artisan config:cache ...
```

---

> # 🖥️ Configuração de Hosts no Windows (se necessário)

1. Abra o arquivo `C:\Windows\System32\drivers\etc\hosts` como administrador.
2. Adicione entradas para os hosts locais se estiver usando nomes customizados:
```
127.0.0.1   frontend.api-dev.local
127.0.0.1   backend.api-dev.local
```
3. Salve e feche o arquivo.
4. Reinicie o navegador ou limpe cache DNS: 
```
ipconfig /flushdns
```

---

> # ⚡ Dicas e Comportamentos Possíveis

- Se esquecer de criar o `.env` ou errar o nome das pastas, os volumes do Docker podem não montar corretamente.
- Se esquecer de `npm install` dentro do node-helper, `npm run dev` falhará.
- Para reiniciar containers e limpar cache: 
```
docker-compose down --remove-orphans
docker-compose up -d --build
```
- Caso portas estejam em uso, ajuste as variáveis de porta no `.env`.
- Sempre verificar que os containers estão rodando: `docker ps`
- Para debug de rede ou DNS, o container node-helper pode usar `ping` ou `nslookup` dentro do shell.

---

> # ✅ Finalizando

Seguindo esse passo a passo você terá o backend Laravel, frontend Vue3/Vite, Redis e Soketi rodando em containers separados, com volumes montados para desenvolvimento em tempo real.
