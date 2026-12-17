#!/bin/bash
# Cria a estrutura de pastas de desenvolvimento (~/dev e ~/tools) e os CLAUDE.md que orientam o Claude Code.
#
# Seguro para rodar de novo: nunca sobrescreve um arquivo que já existe e nunca apaga nada.
# Pode rodar sozinho:
#   curl -sSL https://raw.githubusercontent.com/murillous/fedora-terminal-dotfiles/main/setup_dev_structure.sh | bash
# Variáveis opcionais: DEV_DIR (padrão ~/dev), TOOLS_DIR (padrão ~/tools), DEV_STRUCTURE_URL (origem dos arquivos).

DEV_DIR="${DEV_DIR:-$HOME/dev}"
TOOLS_DIR="${TOOLS_DIR:-$HOME/tools}"
BASE_URL="${DEV_STRUCTURE_URL:-https://raw.githubusercontent.com/murillous/fedora-terminal-dotfiles/main/dev-structure}"

# Se o script roda de dentro de um clone do repositório, usa os arquivos locais em vez de baixar.
LOCAL_SRC=""
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd)"
if [ -n "$SCRIPT_DIR" ] && [ -d "$SCRIPT_DIR/dev-structure" ]; then
  LOCAL_SRC="$SCRIPT_DIR/dev-structure"
fi

echo "📁 Criando a estrutura de pastas em $DEV_DIR e $TOOLS_DIR..."
mkdir -p "$DEV_DIR/thera" "$DEV_DIR/pessoal" "$DEV_DIR/faculdade" "$DEV_DIR/prisma" "$TOOLS_DIR"

# install_file <origem relativa a dev-structure/> <destino>
install_file() {
  local src="$1" dest="$2"
  if [ -e "$dest" ]; then
    echo "⏭️  $dest já existe, mantido."
    return 0
  fi
  if [ -n "$LOCAL_SRC" ]; then
    cp "$LOCAL_SRC/$src" "$dest"
  else
    curl -fsSL "$BASE_URL/$src" -o "$dest.tmp" && mv "$dest.tmp" "$dest" || { rm -f "$dest.tmp"; echo "⚠️  Não foi possível baixar $src"; return 1; }
  fi
  echo "✅ $dest"
}

install_file "dev/CLAUDE.md"           "$DEV_DIR/CLAUDE.md"
install_file "dev/thera/CLAUDE.md"     "$DEV_DIR/thera/CLAUDE.md"
install_file "dev/pessoal/CLAUDE.md"   "$DEV_DIR/pessoal/CLAUDE.md"
install_file "dev/faculdade/CLAUDE.md" "$DEV_DIR/faculdade/CLAUDE.md"
install_file "dev/prisma/CLAUDE.md"    "$DEV_DIR/prisma/CLAUDE.md"
install_file "tools/CLAUDE.md"         "$TOOLS_DIR/CLAUDE.md"

echo "✅ Estrutura de desenvolvimento pronta em $DEV_DIR."
