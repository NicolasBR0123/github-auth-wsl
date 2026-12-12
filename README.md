# github-auth-wsl

Script universal para autenticar o Git no GitHub pelo navegador usando o **GitHub CLI (`gh`)** no WSL 2 (Ubuntu/Debian), Linux ou macOS, configurar as credenciais do Git e enviar a branch atual para o `origin`.

## O que o `conf-github.sh` faz

1. **Proteção contra `root`:** impede execução direta como `root` (se chamado com `sudo`, retorna automaticamente para o usuário original via `$SUDO_USER`).
2. **Validação do repositório:** verifica se o diretório atual é um repositório Git e se o remote `origin` está configurado.
3. **Detecção automática:** identifica a branch atual e a URL de destino do `origin` (sem caminhos, usuários ou nomes de branch fixos).
4. **Instalação automática do `gh`:** instala o GitHub CLI caso ainda não esteja presente (`apt-get`, `dnf`, `pacman` ou `brew`).
5. **Login sob demanda:** executa `gh auth login --web` (HTTPS) apenas se você ainda não estiver autenticado no `github.com`.
6. **Integração com o Git:** configura o `gh` como gerenciador de credenciais (`gh auth setup-git`) e faz `git push -u origin <branch-atual>`.

## Pré-requisitos

- `git` instalado
- Repositório Git local com o remote `origin` configurado
- Acesso à internet para autenticação no GitHub

## Como usar

### 1. Clone este repositório

```bash
git clone https://github.com/NicolasBR0123/github-auth-wsl.git
cd github-auth-wsl
chmod +x conf-github.sh
```

### 2. Execute dentro de qualquer repositório Git

Você pode chamar o script apontando para o caminho dele a partir da pasta do projeto que deseja enviar:

```bash
cd ~/seu-projeto
~/git_projects/github-auth-wsl/conf-github.sh
```

### 3. (Opcional) Deixar disponível como comando global

Crie um link simbólico em `/usr/local/bin` para rodar `conf-github` em qualquer pasta:

```bash
sudo ln -sf ~/git_projects/github-auth-wsl/conf-github.sh /usr/local/bin/conf-github
```

Depois disso, basta entrar em qualquer repositório Git e executar:

```bash
conf-github
```

## Solução de problemas

- **`Permission denied` ao executar `./conf-github.sh`**
  Dê permissão de execução ao arquivo:
  ```bash
  chmod +x conf-github.sh
  ```
  Se retornar `Operation not permitted` (arquivo criado como `root`), corrija o dono antes:
  ```bash
  sudo chown -R "$USER:$USER" .
  chmod +x conf-github.sh
  ```

- **`Nenhum remote 'origin' configurado neste repositório`**
  Adicione o endereço do seu repositório no GitHub:
  ```bash
  git remote add origin https://github.com/<usuario>/<repositorio>.git
  ```

- **Preciso trocar a conta do GitHub autenticada**
  Faça logout da conta atual e rode o script novamente:
  ```bash
  gh auth logout --hostname github.com
  ./conf-github.sh
  ```
