# fedora-terminal-dotfiles

Dotfiles e instalador do ambiente de terminal no Fedora (KDE Plasma): Zsh + Oh My Zsh + Powerlevel10k,
Kitty, fontes, NVM/Node, pnpm, Bun, Claude Code com skills, Docker, SSH e a estrutura de pastas de desenvolvimento.

## Arquivos

- `install_terminal.sh`: instalador principal. Roda via `curl | bash`.
- `uninstall_terminal.sh`: desfaz o que o instalador fez no terminal. Não remove `~/dev` nem `~/tools`.
- `setup_dev_structure.sh`: cria `~/dev` (thera, pessoal, faculdade, prisma) e `~/tools`, e instala os `CLAUDE.md`. Chamado pelo instalador e usável sozinho.
- `dev-structure/`: fonte dos `CLAUDE.md` copiados para `~/dev` e `~/tools`. Edite aqui, não em `~`.
- `claude/regras-globais.md`: regras acrescentadas ao `~/.claude/CLAUDE.md` pelo instalador, só se a seção `## Escopo` ainda não existir.
- `claude/instalar-skills.sh`: hook que baixa as skills 5.6 no primeiro início do Claude Code. O repositório delas é de terceiros e fica preso a um commit: leia o diff antes de trocar.
- `claude/skills/ui-audit/`: skill própria de auditoria de UI, copiada pelo instalador para `~/.claude/skills`.
- `terminal-setup.tar.gz`: `.zshrc`, `.p10k.zsh`, config do Kitty e fontes. Fica no Git LFS (`.gitattributes`).

## Regras para mexer aqui

- O repositório é **público**. Nunca coloque chaves, tokens, e-mails, nomes de clientes ou dados privados. As chaves SSH vêm de uma pasta local via `SSH_BACKUP_DIR`.
- Scripts em Bash, com fim de linha LF. O instalador roda por `curl | bash`, então não pode depender de ler o próprio arquivo nem de stdin. Perguntas leem de `/dev/tty`.
- Todo passo deve ser **idempotente**: rodar duas vezes não quebra nem duplica nada (`[ -d ... ]`, `grep -qxF`, `mkdir -p`).
- Nunca sobrescreva arquivo do usuário sem checar. `settings.json` do Claude é mesclado com `node`, não substituído.
- Se adicionar um passo ao instalador, adicione o inverso ao `uninstall_terminal.sh`, exceto para dados do usuário (`~/dev`, `~/tools`, `~/.ssh`), que nunca são apagados, e os plugins do Claude Code, que ficam.
- Mensagens e comentários em português, com emoji no mesmo estilo dos scripts existentes.
- Mudou o `terminal-setup.tar.gz`? Ele é LFS: `git lfs` precisa estar instalado antes do commit.
- Valide antes de commitar: `for f in install_terminal.sh setup_dev_structure.sh uninstall_terminal.sh claude/instalar-skills.sh; do bash -n "$f"; done`.

## Commits e PRs

Sem atribuição ao Claude: nada de `Co-Authored-By` nem "Generated with Claude Code". Mensagens em português, no estilo do histórico (frase curta no imperativo ou no presente).

## Estrutura de pastas (resumo)

```
~/dev/{thera,pessoal,faculdade,prisma}/<repo>
~/tools/<ferramenta>
```

As regras completas estão em `dev-structure/dev/CLAUDE.md` e `dev-structure/tools/CLAUDE.md`.
