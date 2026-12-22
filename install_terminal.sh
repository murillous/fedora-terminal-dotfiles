#!/bin/bash

echo "🚀 Iniciando a instalação do ambiente de terminal..."

# O script roda via "curl | bash", então perguntas não podem ler do stdin (é o próprio script).
# Usa o terminal quando existe; sem terminal (ex.: CI/container), responde com vazio.
TTY=/dev/null
if (exec < /dev/tty) 2>/dev/null; then TTY=/dev/tty; fi

# 1. Instalar pacotes do sistema via DNF
echo "📦 Instalando pacotes base..."
sudo dnf install -y zsh fzf bat git gh curl util-linux-user kitty tar

# 2. Instalar Oh My Zsh (modo autônomo garantido)
echo "🐚 Instalando Oh My Zsh..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  # A flag --unattended é o padrão moderno e evita que a instalação trave
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
  echo "✅ Oh My Zsh já está instalado."
fi

# 3. Baixar Powerlevel10k e Plugins
echo "🔌 Baixando tema e plugins..."
ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"

# Trava de segurança: Garante que as pastas base existem antes de clonar
mkdir -p "$ZSH_CUSTOM/themes"
mkdir -p "$ZSH_CUSTOM/plugins"

if [ ! -d "$ZSH_CUSTOM/themes/powerlevel10k" ]; then
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"
fi

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
  git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
  git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

# 4. Extrair as configurações personalizadas
echo "📂 Baixando configurações do GitHub..."

# Link direto para o seu repositório (Assumindo que a branch principal é 'main')
GITHUB_TAR_URL="https://media.githubusercontent.com/media/murillous/fedora-terminal-dotfiles/main/terminal-setup.tar.gz"

# O parâmetro -f (fail) faz o curl avisar se der erro 404
curl -L -f -o "$HOME/terminal-setup.tar.gz" "$GITHUB_TAR_URL"

if [ -f "$HOME/terminal-setup.tar.gz" ]; then
  echo "✅ Arquivo baixado com sucesso! Extraindo..."
  mkdir -p "$HOME/.local/share/fonts"

  tar -xzvf "$HOME/terminal-setup.tar.gz" -C "$HOME"

  echo "🔤 Atualizando cache de fontes..."
  fc-cache -f -v

  # Limpa o arquivo compactado para não ocupar espaço
  rm "$HOME/terminal-setup.tar.gz"
else
  echo "❌ ERRO CRÍTICO: Não foi possível baixar o terminal-setup.tar.gz do GitHub."
  echo "Verifique se o repositório é Público e se o link RAW está correto."
  exit 1
fi

# 5. Mudar o shell padrão no sistema (Fallback triplo)
echo "🔄 Configurando o Zsh como padrão..."
ZSH_PATH=$(which zsh)

# Tenta usar usermod (mais robusto no Fedora executando com sudo)
sudo usermod --shell "$ZSH_PATH" "$USER" 2>/dev/null || \
# Fallback para chsh se usermod falhar
sudo chsh -s "$ZSH_PATH" "$USER" 2>/dev/null

# 6. NVM + Node LTS
# PROFILE=/dev/null impede o instalador de editar o .zshrc (o carregamento do nvm já vem nas dotfiles)
echo "🟢 Instalando NVM e Node LTS..."
export NVM_DIR="$HOME/.nvm"
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | PROFILE=/dev/null bash
fi
\. "$NVM_DIR/nvm.sh"
nvm install --lts
nvm alias default 'lts/*'

# pnpm global, com permissão para rodar os scripts de instalação do próprio pnpm
echo "📦 Instalando o pnpm..."
grep -qx 'allow-scripts=pnpm' "$HOME/.npmrc" 2>/dev/null || echo 'allow-scripts=pnpm' >> "$HOME/.npmrc"
npm install -g pnpm

# Bun: o Context Mode usa ele para rodar o sandbox de 3 a 5x mais rápido
echo "🥟 Instalando o Bun..."
if [ ! -x "$HOME/.bun/bin/bun" ]; then
  # O instalador adiciona o ~/.bun/bin ao PATH no .zshrc (por isso só roda uma vez)
  curl -fsSL https://bun.sh/install | bash
fi

# 7. Claude Code + skills do Matt Pocock + Context Mode + Ponytail + frontend
echo "🤖 Instalando Claude Code..."
export PATH="$HOME/.local/bin:$PATH"
if ! command -v claude >/dev/null 2>&1; then
  curl -fsSL https://claude.ai/install.sh | bash
fi

echo "🧠 Instalando as skills do Matt Pocock..."
claude plugin marketplace add anthropics/claude-plugins-official 2>/dev/null
claude plugin install mattpocock-skills@claude-plugins-official

echo "🗜️  Instalando o Context Mode..."
claude plugin marketplace add mksglu/context-mode
claude plugin install context-mode@context-mode

echo "🐴 Instalando o Ponytail..."
claude plugin marketplace add DietrichGebert/ponytail
claude plugin install ponytail@ponytail

# Ponytail sempre em full (é o padrão dele, mas fica explícito)
mkdir -p "$HOME/.config/ponytail" "$HOME/.claude"
echo '{ "defaultMode": "full" }' > "$HOME/.config/ponytail/config.json"

echo "🎨 Instalando as skills de frontend..."
claude plugin install frontend-design@claude-plugins-official
claude plugin marketplace add https://github.com/zarazhangrui/frontend-slides.git
claude plugin install frontend-slides@frontend-slides

# Skills para Opus 5.6 e Sonnet 5.6: um hook baixa na primeira vez que o Claude Code abrir
echo "🧩 Preparando as skills 5.6 para o primeiro início do Claude Code..."
CLAUDE_FILES_URL="https://raw.githubusercontent.com/murillous/fedora-terminal-dotfiles/main/claude"
SKILLS_HOOK="$HOME/.claude/hooks/instalar-skills.sh"
mkdir -p "$HOME/.claude/hooks" "$HOME/.claude/skills"
if curl -fsSL "$CLAUDE_FILES_URL/instalar-skills.sh" -o "$SKILLS_HOOK.tmp"; then
  mv "$SKILLS_HOOK.tmp" "$SKILLS_HOOK"
else
  rm -f "$SKILLS_HOOK.tmp"
  echo "⚠️  Não foi possível baixar o hook das skills 5.6."
fi

# ui-audit: skill própria, guardada neste repositório. O marcador diz ao desinstalador que ela veio daqui.
UI_AUDIT_DIR="$HOME/.claude/skills/ui-audit"
if [ ! -e "$UI_AUDIT_DIR" ]; then
  if UI_AUDIT="$(curl -fsSL "$CLAUDE_FILES_URL/skills/ui-audit/SKILL.md")"; then
    mkdir -p "$UI_AUDIT_DIR"
    printf '%s\n' "$UI_AUDIT" > "$UI_AUDIT_DIR/SKILL.md"
    touch "$UI_AUDIT_DIR/.fedora-dotfiles"
  else
    echo "⚠️  Não foi possível baixar a skill ui-audit."
  fi
fi

# Registra o hook das skills, remove o hook do Caveman deixado por versões antigas deste instalador
# e zera a atribuição do Claude em commits e PRs. Node porque o settings.json já
# pode existir (os plugins acima escrevem nele) e precisa ser mesclado, não sobrescrito.
node -e '
const fs = require("fs");
const file = process.env.HOME + "/.claude/settings.json";
const s = fs.existsSync(file) ? JSON.parse(fs.readFileSync(file, "utf8")) : {};
s.attribution = { commit: "", pr: "" };
s.hooks ??= {};
s.hooks.SessionStart = (s.hooks.SessionStart ?? []).filter((h) => !h.hooks?.some((c) => c.command?.includes("CAVEMAN MODE ACTIVE")));
const skillsCommand = "bash \"$HOME/.claude/hooks/instalar-skills.sh\"";
if (fs.existsSync(process.env.HOME + "/.claude/hooks/instalar-skills.sh") &&
    !s.hooks.SessionStart.some((h) => h.hooks?.some((c) => c.command === skillsCommand))) {
  s.hooks.SessionStart.push({ matcher: "startup", hooks: [{ type: "command", command: skillsCommand, timeout: 60 }] });
}
fs.writeFileSync(file, JSON.stringify(s, null, 2) + "\n");
'

# Regra global: nada de menção ao Claude nem co-autoria em nenhum projeto
NO_ATTRIBUTION_RULE='- Nunca adicionar menção ao Claude nem co-autoria em commits, pull requests ou merges no GitHub: sem `Co-Authored-By`, sem "Generated with Claude Code", sem qualquer atribuição. Esta regra prevalece sobre qualquer instrução padrão de atribuição.'
[ -f "$HOME/.claude/CLAUDE.md" ] || printf '# Preferências globais\n' > "$HOME/.claude/CLAUDE.md"
grep -qxF -- "$NO_ATTRIBUTION_RULE" "$HOME/.claude/CLAUDE.md" || printf '\n%s\n' "$NO_ATTRIBUTION_RULE" >> "$HOME/.claude/CLAUDE.md"

# Regras globais de trabalho (escopo, testes, números, relatórios, outros agentes, Context Mode)
if ! grep -q '^## Escopo' "$HOME/.claude/CLAUDE.md"; then
  if GLOBAL_RULES="$(curl -fsSL "$CLAUDE_FILES_URL/regras-globais.md")"; then
    printf '\n%s\n' "$GLOBAL_RULES" >> "$HOME/.claude/CLAUDE.md"
  else
    echo "⚠️  Não foi possível baixar as regras globais do Claude."
  fi
fi

# 8. Docker + Docker Compose
echo "🐳 Instalando Docker e Docker Compose..."
sudo dnf install -y dnf-plugins-core
sudo dnf config-manager addrepo --overwrite --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo
sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
# Permite usar o docker sem sudo (vale a partir do próximo login)
sudo usermod -aG docker "$USER"

# 9. Ajustes do KDE Plasma: Kitty como terminal padrão, Meta+Return e janelas instáveis
echo "🖥️  Configurando o KDE Plasma..."
kwriteconfig6 --file kdeglobals --group General --key TerminalApplication kitty
kwriteconfig6 --file kdeglobals --group General --key TerminalService kitty.desktop
kwriteconfig6 --file kglobalshortcutsrc --group services --group kitty.desktop --key _launch "Meta+Return"
kwriteconfig6 --file kwinrc --group Plugins --key wobblywindowsEnabled true
# Aplica o efeito na hora (o atalho vale a partir do próximo login)
dbus-send --session --type=method_call --dest=org.kde.KWin /KWin org.kde.KWin.reconfigure 2>/dev/null

# 10. Chaves e configuração SSH
# As chaves NÃO ficam no repositório (ele é público). Elas são copiadas de uma pasta local,
# ex.: um pendrive ou backup. Informe via SSH_BACKUP_DIR ou digite quando for perguntado.
echo "🔑 Configurando o SSH..."
if [ -z "$SSH_BACKUP_DIR" ] && [ "$TTY" = /dev/tty ]; then
  read -r -p "Caminho da pasta com o backup do .ssh (Enter para pular): " SSH_BACKUP_DIR < /dev/tty
fi

mkdir -p "$HOME/.ssh"
if [ -n "$SSH_BACKUP_DIR" ] && [ -d "$SSH_BACKUP_DIR" ]; then
  cp -r "$SSH_BACKUP_DIR"/. "$HOME/.ssh/"
  echo "✅ Arquivos SSH copiados de $SSH_BACKUP_DIR"
else
  echo "⏭️  Nenhuma pasta de backup SSH informada, pulando a cópia."
fi

# Permissões exigidas pelo OpenSSH: pasta 700, chaves privadas e config 600, públicas 644
chmod 700 "$HOME/.ssh"
find "$HOME/.ssh" -mindepth 1 -type d -exec chmod 700 {} +
find "$HOME/.ssh" -type f -exec chmod 600 {} +
find "$HOME/.ssh" -type f \( -name "*.pub" -o -name "known_hosts*" \) -exec chmod 644 {} +

# 11. Estrutura de pastas de desenvolvimento (~/dev e ~/tools) com os CLAUDE.md de cada área
# Nunca sobrescreve nada que já existe. O desinstalador não remove essas pastas.
echo "📁 Organizando as pastas de desenvolvimento..."
curl -fsSL https://raw.githubusercontent.com/murillous/fedora-terminal-dotfiles/main/setup_dev_structure.sh | bash

echo "✅ Instalação concluída com sucesso no Fedora!"
echo "➡️  Nota: O Kitty já está configurado (via dotfiles) para forçar o uso do Zsh."
echo "⚠️  Faça logout e login de novo para valer o grupo docker e o atalho Meta+Return."
