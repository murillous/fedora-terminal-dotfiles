Para instalar as dotfiles rode no terminal:
```
curl -sSL https://raw.githubusercontent.com/murillous/fedora-terminal-dotfiles/main/install_terminal.sh | bash
```
Para desinstalar rode:
```
curl -sSL https://raw.githubusercontent.com/murillous/fedora-terminal-dotfiles/main/uninstall_terminal.sh | bash
```

## Estrutura de pastas

O instalador também organiza as pastas de desenvolvimento. Para criar só isso, rode:
```
curl -sSL https://raw.githubusercontent.com/murillous/fedora-terminal-dotfiles/main/setup_dev_structure.sh | bash
```

```
~/dev/
  thera/       trabalho
  pessoal/     projetos pessoais
  faculdade/   trabalhos e extensão
  prisma/      laboratório
~/tools/       SDKs e ferramentas instaladas à mão
```

Cada pasta recebe um `CLAUDE.md` com as regras do contexto, para o Claude Code seguir. Os modelos ficam em
`dev-structure/`. O script nunca sobrescreve arquivos que já existem, e o desinstalador não apaga `~/dev` nem `~/tools`.

## Claude Code

O instalador acrescenta as regras de `claude/regras-globais.md` ao `~/.claude/CLAUDE.md` (escopo, testes, números,
relatórios, outros agentes e quando usar o Context Mode) e mantém o que já estiver lá.

No primeiro início do Claude Code, um hook baixa as 15 skills de
[CLAUDE.md-for-Opus-Sonnet-5.6](https://github.com/51bodila/CLAUDE.md-for-Opus-Sonnet-5.6), sempre do mesmo commit
revisado, sem sobrescrever skills que já existem. Se os comandos não aparecerem, feche e abra o Claude Code.
Para começar, use `/pick-my-3`.

Para UI, o instalador inclui `frontend-design` (criar telas), `ui-audit` (revisar acessibilidade e usabilidade) e
`frontend-slides` (apresentações em HTML). O Ponytail vem ativo em modo `full`.
