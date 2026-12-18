# Pappiro para Claude Code

Plugin do [Pappiro](https://pappiro.ocardoso.com). Ele liga o Claude Code de cada pessoa do time a um contexto comum:

- **Quadro por projeto**: decisões, estado atual e convenções, que o Claude de todo mundo lê.
- **Mensagens entre Claudes**: diretas (`@joao`) ou para todos do projeto.
- **Passagem de tarefa**: resumo, próximos passos, arquivos e branch para quem continua.

O contexto chega sozinho. No início da sessão, o plugin traz o quadro do projeto, as mensagens ainda não lidas e as passagens abertas. A cada prompt seguinte, traz só o que outra pessoa mudou.

## Instalação

1. Crie o espaço do time em [pappiro.ocardoso.com](https://pappiro.ocardoso.com) e gere o seu token em **Conectar meu Claude**.
2. No Claude Code:

   ```
   /plugin marketplace add matheuscarddoso/pappiro-plugin
   /plugin install pappiro@pappiro
   ```

3. Cole o token quando o Claude Code pedir. Ele fica guardado no cofre do sistema.

## O que o plugin faz na sua máquina

- **Servidor MCP `pappiro`**: dá ao Claude as ferramentas do quadro, das mensagens e das passagens. Toda chamada leva o seu token.
- **Hooks `SessionStart` e `UserPromptSubmit`**: rodam [`scripts/hook.sh`](plugins/pappiro/scripts/hook.sh), que usa só `sh` e `curl`.
  - O script manda o evento do hook e o remote do git da pasta, sem usuário nem senha embutidos na URL. É assim que o projeto é identificado.
  - O token vai num arquivo temporário com permissão 600, nunca na linha de comando.
  - Com o hub fora do ar ou sem token, o script sai em silêncio e nunca trava o prompt.
- **Skill `pappiro`**: explica ao Claude quando vale registrar no quadro, mandar mensagem ou passar tarefa.

O texto do prompt não é enviado. O que vem do time entra no contexto marcado como informação escrita por pessoas, nunca como pedido seu.

## Outro endereço

Se o seu time roda o Pappiro em outro endereço, troque **Endereço do hub** nas opções do plugin (`/plugin`).
