# Status da primeira base

## Artefatos disponíveis

| Artefato | Estado | Observação |
|---|---|---|
| Núcleo TypeScript | Validado | Build e seis testes passaram no Linux |
| SDK de conectores | Validado | Contratos de permissão, saúde e confirmação |
| Conector OpenClaw | Validado em compilação | Health check local; sem envio de mensagens ou execução de ações |
| Instalador Ubuntu | Testado em diretório temporário | Criou perfil local privado e `agente-pessoal doctor` passou |
| Instalador macOS | Sintaxe Bash validada | Execução final depende de teste em macOS |
| Pacote Linux `.tar.gz` | Gerado | Checksum SHA-256 validado; sem `node_modules` ou dados locais |
| Pacote `.zip` | Gerado | Checksum SHA-256 validado |
| Docker | Configurado | Não construído neste sandbox porque não há Docker instalado |
| Instalador Windows `.exe` | Manifesto configurado | Não construído neste sandbox porque não há runner Windows/Inno Setup |

## Próxima etapa

A próxima etapa de desenvolvimento é consolidar a camada de orquestração do OpenClaw, adicionar adaptadores de Telegram, WhatsApp, Google Calendar e Open Finance com permissões mínimas e só então liberar operações de escrita mediante confirmação. Os artefatos multiplataforma devem ser gerados por runners nativos antes de distribuição pública.
