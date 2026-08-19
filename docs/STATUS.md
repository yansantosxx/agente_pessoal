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
| Instalador Windows `.exe` | Gerado e validado | NSIS nativo no Linux; PE32/NSIS, header MZ e SHA-256 verificados |

## Instalador Windows gerado

O arquivo `release/agente_pessoal_setup_0.1.0.exe` foi gerado com NSIS, contém o bundle da CLI, `node.exe` oficial para Windows x64, launcher e documentação. O instalador agora possui páginas gráficas de boas-vindas, diretório, progresso e finalização, além de mensagens de sucesso/erro, `install.log` persistente e opção de executar o diagnóstico. O conteúdo interno foi inspecionado com 7-Zip. A assinatura de código ainda não foi aplicada; antes de distribuição pública, o arquivo deve ser assinado e publicado com hash.

## Próxima etapa

A próxima etapa de desenvolvimento é consolidar a camada de orquestração do OpenClaw, adicionar adaptadores de Telegram, WhatsApp, Google Calendar e Open Finance com permissões mínimas e só então liberar operações de escrita mediante confirmação. Os artefatos multiplataforma devem ser gerados por runners nativos antes de distribuição pública.
