#!/bin/bash
# Hook SessionStart: no primeiro início do Claude Code, baixa as skills para Opus 5.6 e Sonnet 5.6.
# Depois disso só confere se o marcador existe. Nunca sobrescreve uma skill que já está lá.
# Para baixar de novo, apague o marcador.

# Guarda os nomes das skills instaladas aqui, para o desinstalador remover só essas.
MARKER="$HOME/.claude/.skills-5-6"
[ -f "$MARKER" ] && exit 0

# Commit fixo: o repositório é de terceiros. Leia o diff antes de trocar.
REPO="https://github.com/51bodila/CLAUDE.md-for-Opus-Sonnet-5.6"
COMMIT="499129b57d4644f0d18c7e2bb86cd2ec940bf632"

export GIT_TERMINAL_PROMPT=0
SKILLS_DIR="$HOME/.claude/skills"
TMP="$(mktemp -d)" || exit 0
trap 'rm -rf "$TMP"' EXIT

falhou() {
  echo '{"systemMessage":"⚠️ Não foi possível instalar as skills 5.6. Nova tentativa no próximo início."}'
  exit 0
}

git init -q "$TMP/repo" 2>/dev/null &&
  git -C "$TMP/repo" fetch -q --depth 1 "$REPO" "$COMMIT" 2>/dev/null &&
  git -C "$TMP/repo" checkout -q FETCH_HEAD 2>/dev/null &&
  mkdir -p "$SKILLS_DIR" || falhou

: > "$TMP/instaladas"
for src in "$TMP/repo/skills"/*/; do
  name="$(basename "$src")"
  [ -e "$SKILLS_DIR/$name" ] && continue
  cp -r "$src" "$SKILLS_DIR/$name" || falhou
  echo "$name" >> "$TMP/instaladas"
done
mv "$TMP/instaladas" "$MARKER" || falhou

echo '{"systemMessage":"✅ Skills 5.6 instaladas. Se os comandos não aparecerem, feche e abra o Claude Code."}'
