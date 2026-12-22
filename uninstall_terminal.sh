#!/bin/bash

echo "🧹 Iniciando a remoção das personalizações do terminal..."

# 1. Voltar o shell padrão para o Bash
echo "🔄 Restaurando o bash como shell padrão..."
BASH_PATH=$(which bash)
sudo usermod --shell "$BASH_PATH" "$USER" 2>/dev/null || sudo chsh -s "$BASH_PATH" "$USER" 2>/dev/null

# 2. Remover Oh My Zsh, temas, plugins e configs do Zsh
echo "🗑️ Removendo Oh My Zsh e configurações do Zsh..."
rm -rf "$HOME/.oh-my-zsh"
rm -f "$HOME/.zshrc"
rm -f "$HOME/.p10k.zsh"
rm -f "$HOME/.zcompdump"* # Remove o cache de autocompletar do zsh

# 3. Remover configurações do Kitty
echo "🐈 Removendo configurações do Kitty..."
# Isso apaga a pasta do kitty inteira. Se o Kitty for aberto de novo, 
# ele recria essa pasta automaticamente com as configurações de fábrica.
rm -rf "$HOME/.config/kitty"

# 4. Remover as fontes personalizadas (CaskaydiaCove)
echo "🔤 Removendo as fontes CaskaydiaCove..."
if [ -d "$HOME/.local/share/fonts" ]; then
  # Apaga apenas os arquivos que têm Caskaydia no nome para não quebrar outras fontes
  find "$HOME/.local/share/fonts" -name "*Caskaydia*" -type f -delete
  echo "Atualizando cache de fontes..."
  fc-cache -f -v
fi

# 5. Remover o hook, as skills 5.6 e as de frontend do Claude Code (o ~/.claude/CLAUDE.md é do usuário e fica)
echo "🧩 Removendo as skills 5.6 e de frontend do Claude Code..."
export PATH="$HOME/.local/bin:$PATH"
if command -v claude >/dev/null 2>&1; then
  claude plugin uninstall frontend-design@claude-plugins-official
  claude plugin uninstall frontend-slides@frontend-slides
fi
[ -f "$HOME/.claude/skills/ui-audit/.fedora-dotfiles" ] && rm -rf "$HOME/.claude/skills/ui-audit"
if [ -f "$HOME/.claude/.skills-5-6" ]; then
  while IFS= read -r name; do
    [ -n "$name" ] && rm -rf "$HOME/.claude/skills/$name"
  done < "$HOME/.claude/.skills-5-6"
  rm -f "$HOME/.claude/.skills-5-6"
fi
[ -s "$HOME/.nvm/nvm.sh" ] && \. "$HOME/.nvm/nvm.sh"
if [ -f "$HOME/.claude/settings.json" ]; then
  node -e '
const fs = require("fs");
const file = process.env.HOME + "/.claude/settings.json";
const s = JSON.parse(fs.readFileSync(file, "utf8"));
const command = "bash \"$HOME/.claude/hooks/instalar-skills.sh\"";
if (s.hooks?.SessionStart) {
  s.hooks.SessionStart = s.hooks.SessionStart.filter((h) => !h.hooks?.some((c) => c.command === command));
  fs.writeFileSync(file, JSON.stringify(s, null, 2) + "\n");
}
' && rm -f "$HOME/.claude/hooks/instalar-skills.sh" || echo "⚠️  Não foi possível remover o hook das skills do settings.json."
fi

echo "✅ Personalizações removidas com sucesso!"
echo "➡️  Feche o terminal e abra novamente para voltar a usar o Bash padrão."
