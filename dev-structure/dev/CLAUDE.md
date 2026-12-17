# ~/dev — organização dos projetos

Toda a área de código fica aqui, separada por contexto. Esta pasta é a raiz: o Claude Code lê
este arquivo em qualquer projeto dentro dela.

## Estrutura

```
~/dev/
  thera/       trabalho (Thera): repos da empresa
  pessoal/     projetos pessoais e experimentos soltos
  faculdade/   trabalhos, projetos de extensão e disciplinas
  prisma/      laboratório (pesquisa e experimentos do Prisma)
~/tools/       SDKs, runtimes e ferramentas instaladas à mão (ver ~/tools/CLAUDE.md)
```

No Windows o espelho é `C:\dev` e `C:\tools`, com as mesmas subpastas.

## Regras

- Um repositório por pasta, direto dentro da área certa: `~/dev/thera/<repo>`. Nada de repo dentro de repo.
- Nomes em minúsculo com hífen (`meu-projeto`). Sem espaços nem acentos.
- Nunca criar projeto solto em `~`, `~/Downloads` ou `~/Desktop`. Clone sempre na área correta.
- Na dúvida sobre a área de um projeto, pergunte antes de criar ou mover.
- Cada área tem seu próprio `CLAUDE.md` com as regras daquele contexto. Leia o da área em que está trabalhando.

## Mover ou renomear repositórios

1. Confirme que está tudo commitado e que o push foi feito.
2. Pare processos que usam a pasta (dev server, bot, terminal aberto nela). O sistema bloqueia o move se houver algum.
3. Mova a pasta inteira.
4. Se o repo tem worktrees, rode `git worktree repair <caminhos-dos-worktrees>` a partir do repo principal.
5. Reabra o repo nas ferramentas que guardam caminho absoluto (Orca, IDEs).

Nunca apague a pasta antiga sem conferir que o destino abre com `git status`.

## Segredos

Nunca commitar `.env`, chaves, tokens ou dumps de banco. Eles ficam fora do git, em cada projeto.
