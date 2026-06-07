## AI Agent Sandbox 

```
agent-sandbox/
├── Dockerfile              # 主映像檔，基於 Ubuntu 24.04
├── docker-compose.yml      # 一鍵啟動，含 volume 持久化
├── entrypoint.sh           # 容器進入點
├── .dockerignore
├── config/
│   ├── zshrc               # zsh 設定 (aliases, fzf, prompt)
│   ├── tmux.conf           # tmux 設定
│   └── shell-init.sh       # runtime shell 初始化
└── workspace/              # 掛載到 /workspace
```

**Dockerfile 包含的工具總覽：**

| 類別 | 內容 |
|------|------|
| **系統工具** | curl, wget, git, git-lfs, gh, vim, tmux, jq, yq, tree, htop |
| **程式碼搜尋** | ripgrep, fd, fzf, silversearcher-ag, bat |
| **Runtime** | Python 3.12 (含 pip/venv), Node.js 22 LTS (含 npm), Go 1.24.4 |
| **LSP servers** | typescript-language-server, pyright, bash-language-server, vscode-langservers-extracted (html/css/json), gopls |
| **開發工具** | prettier, eslint, gofumpt, staticcheck, dlv (Go debugger) |

**使用方式：**

```bash
# 建置映像
docker compose build

# 啟動 sandbox (進入 zsh)
docker compose run --rm sandbox

# 或在背景跑，然後 exec 進去
docker compose up -d
docker compose exec sandbox zsh
```