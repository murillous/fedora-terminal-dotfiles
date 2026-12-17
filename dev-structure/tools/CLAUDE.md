# ~/tools — SDKs e ferramentas instaladas à mão

Aqui ficam runtimes, SDKs e utilitários que vêm em `.tar.gz` ou `.zip` e não passam pelo gerenciador de pacotes.
Projetos NÃO ficam aqui. Eles ficam em `~/dev`.

## Regras

- Uma pasta por ferramenta, com a versão no nome quando houver mais de uma: `jdk-21`, `jdk-25`, `ghidra`.
- Prefira o gerenciador de pacotes (`dnf`, `winget`) para o que ele cobre. Use `~/tools` só para o resto.
- Antes de mover ou renomear uma ferramenta, procure onde o caminho antigo é usado: variáveis de ambiente, `PATH`, configuração do IDE e do Gradle. Mover sem ajustar quebra o build.
- Ferramentas que o instalador coloca em `~` por convenção (`.cargo`, `.rustup`, `.m2`, `.gradle`, `.nvm`, `.bun`, `.ssh`) ficam onde estão. Só mova ajustando `CARGO_HOME`, `RUSTUP_HOME`, `GRADLE_USER_HOME` e equivalentes.

## Java

- O padrão do sistema é o JDK 25: `JAVA_HOME` e `PATH` apontam para ele.
- Para projetos que ainda usam o JDK 21, a variável `JAVA_HOME_21` aponta para `~/tools/jdk-21`. Use-a no Gradle (`org.gradle.java.home`), no IDE ou ao rodar o comando: `JAVA_HOME="$JAVA_HOME_21" ./gradlew build`.
- No Windows, `JAVA_HOME` da máquina exige administrador. `JAVA_HOME_21` é variável de usuário.

## Quando instalar algo novo

Descompacte em `~/tools/<nome>`, anote aqui (uma linha) o que é e para quê, e só então exporte variáveis ou mexa no `PATH`.
