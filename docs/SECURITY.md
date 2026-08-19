# Segurança e autorização

## Modelo de confiança

A primeira versão é single-user e local-first. O canal de entrada não deve ser considerado confiável apenas porque contém uma mensagem aparentemente enviada pelo proprietário. O Gateway, os conectores e o armazenamento devem validar a identidade do remetente, o escopo da ferramenta e a política da ação.

## Permissões padrão

| Domínio | Permissão inicial | Exigência |
|---|---|---|
| Finanças pessoais | Leitura | Revogação e sincronização idempotente |
| Impostos | Perguntas, checklist e rascunho | Revisão humana e profissional antes de uso |
| Agenda | Consulta; escrita confirmada | Prévia com título, horário, fuso e participantes |
| Ideias | Captura e organização | Possibilidade de corrigir ou excluir |
| Shell e sistema | Bloqueado | Nunca habilitar por mensagem no MVP |
| Pagamentos e investimentos | Bloqueado | Executar manualmente no banco ou corretora |

## Segredos

Tokens de OpenClaw, Telegram, Google, Open Finance e provedores de IA pertencem ao ambiente do usuário. Eles devem ser armazenados em variáveis protegidas, cofre do sistema operacional ou secret store do servidor. Nunca devem entrar no Git, no instalador, em capturas de tela, em logs ou em prompts.

## Dados financeiros e fiscais

O sistema deve armazenar somente o necessário para o serviço solicitado. Identificadores de contas devem ser mascarados nos logs. Extratos, documentos fiscais e histórico de conversas devem ficar fora do repositório e ter política de retenção configurável. O usuário deve conseguir revogar cada conector e remover os dados locais correspondentes.

## Confirmação

Toda escrita externa é uma operação de confirmação. A prévia deve informar o que será alterado, quando, em qual conta ou calendário e qual consequência ocorrerá. A confirmação deve expirar e não pode ser reaproveitada para outra ação.

Ações de alto impacto, como Pix, transferência, negociação, assinatura, protocolo ou envio de declaração, permanecem bloqueadas no MVP. O assistente pode explicar o procedimento e preparar um rascunho, mas não pode executá-lo.

## Futuro comercial

Antes de vender o produto para terceiros, será necessário implementar isolamento por usuário, autenticação forte, consentimento explícito, revogação, auditoria, backup e restauração, rotação de chaves, gestão de incidentes, atualização assinada, análise de dependências, proteção contra prompt injection e revisão jurídica de LGPD, Open Finance, WhatsApp e termos dos fornecedores.
