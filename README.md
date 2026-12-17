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
