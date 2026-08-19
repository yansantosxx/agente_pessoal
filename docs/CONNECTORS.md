# Conectores

## Contrato

Os conectores implementam uma interface mínima de saúde e recebem um contexto com `requestId`, identidade do operador, permissão solicitada e sinal de cancelamento. O núcleo não deve chamar diretamente SDKs de fornecedores; cada fornecedor deve ficar atrás de um adaptador em `packages/connectors`.

O SDK distingue leitura, escrita reversível, escrita destrutiva, ação financeira e protocolo fiscal. Essa distinção é deliberada: ter um token válido não significa que o agente esteja autorizado a executar qualquer operação.

## OpenClaw

O pacote `@agente-pessoal/connector-openclaw` é a primeira ponte. Ele verifica o endpoint local `/healthz` e não executa comandos, não envia mensagens e não usa o token do Gateway no health check. O endpoint padrão é `http://127.0.0.1:18789`, ajustável por `OPENCLAW_GATEWAY_URL`.

A integração de mensagens será adicionada depois que o Gateway estiver instalado e validado isoladamente. O WhatsApp ficará vinculado a um número dedicado e o Telegram será restrito ao ID do proprietário. O painel administrativo permanecerá protegido por acesso privado.

## Open Finance

O adaptador financeiro deve iniciar em somente leitura. As credenciais ficam no ambiente local protegido e não no JSON de configuração versionado. O produto deve registrar apenas IDs e metadados mínimos, mascarar contas em logs e suportar revogação.

O fluxo pessoal do Meu Pluggy é adequado apenas às próprias contas do usuário. Para múltiplos usuários ou comercialização, deve ser contratado um provedor compatível com o uso pretendido e implementado isolamento por cliente.

## Google Calendar

O adaptador usará OAuth com escopos mínimos. Consultas podem ser automáticas. Criação, alteração e cancelamento de eventos devem produzir uma prévia e exigir confirmação. Canais de notificação devem ser renovados e reconciliados periodicamente.

## Ativação futura

A ativação não deve ocorrer por copiar um token para o chat. O fluxo previsto é:

1. O usuário cria a credencial no painel oficial do fornecedor.
2. A credencial é inserida localmente ou no secret store do servidor.
3. O agente verifica formato, escopo e conectividade sem exibir o valor.
4. O conector é habilitado explicitamente no perfil.
5. O diagnóstico confirma apenas o estado, nunca o segredo.
6. O usuário testa uma operação de leitura antes de liberar qualquer escrita confirmada.
