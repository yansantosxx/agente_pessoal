# agente_pessoal

`agente_pessoal` é um assistente pessoal modular, local-first e preparado para futura execução em nuvem. O produto será conectado ao OpenClaw e poderá incorporar WhatsApp, Telegram, Google Calendar e Open Finance por adaptadores controlados por permissões.

A primeira versão é destinada ao uso de um único operador. O foco inicial é estabelecer uma base segura e portátil: configuração local, diagnóstico, contratos de conectores, instaladores multiplataforma, backups e documentação. O agente financeiro começa em modo de leitura; o agente fiscal produz perguntas, checklists e rascunhos; o secretário pessoal organiza eventos com confirmação; e o organizador de ideias captura e estrutura conhecimento.

> **Regra de segurança:** o produto não executa Pix, transferências, operações de investimento, protocolos fiscais, assinaturas ou outras ações irreversíveis. Dados e documentos sensíveis não devem ser enviados para o Git.

## Estado atual

A versão `0.1.0` contém o workspace TypeScript inicial, o SDK de contratos dos conectores, configuração local tipada e a CLI com `init`, `doctor` e `status`. As integrações externas serão adicionadas atrás das interfaces do SDK, sem colocar tokens no código.

## Requisitos

É necessário Node.js 22.13 ou superior, pnpm 11 e Git. A instalação final terá três formas: instalador `.exe` para Windows, script guiado para Ubuntu e script guiado para macOS. A mesma base também terá Docker Compose para migração futura a VPS ou servidor próprio.

## Desenvolvimento

```bash
pnpm install
pnpm build
pnpm test
pnpm connector:init
pnpm connector:doctor
pnpm connector:status
```

A configuração local será criada em `~/.agente_pessoal`. O arquivo de exemplo de ambiente está em `.env.example`; o arquivo real nunca deve ser versionado.

## Estrutura

| Diretório | Finalidade |
|---|---|
| `packages/core` | Configuração, políticas, diagnóstico e CLI |
| `packages/connector-sdk` | Contratos e tipos para conectores |
| `apps/cli` | Entrada futura para distribuição do produto |
| `scripts/install` | Instalação guiada em Ubuntu e macOS |
| `installer/windows` | Build do instalador `.exe` |
| `docker` | Empacotamento e migração para servidor |
| `docs` | Arquitetura, operação, segurança e integrações |
| `.github/workflows` | Validação contínua e releases |

## Gerar artefatos

Em Linux ou macOS, o pacote reproduzível pode ser gerado com:

```bash
bash scripts/build/package.sh
```

O resultado ficará em `release/`, acompanhado de `SHA256SUMS`. O pacote contém o núcleo compilado, o SDK, o conector OpenClaw, os scripts de instalação e a documentação, mas não inclui `node_modules`, dados locais ou segredos.

O instalador Windows pode ser gerado diretamente em Linux com NSIS:

```bash
sudo apt-get install -y nsis
pnpm package:windows:native
```

O script baixa o `node.exe` oficial correspondente ao requisito do projeto, verifica o SHA-256, cria um bundle único da CLI e gera `release/agente_pessoal_setup_<versão>.exe`. O instalador leva o runtime Node empacotado, portanto o usuário Windows não precisa instalar Node separadamente.

Também existe o caminho de build em runner Windows:

```powershell
.\\scripts\\build\\package-windows.ps1
```

O workflow de CI para gerar o artefato em release está documentado em `docs/RELEASE.md`; ele depende da permissão GitHub para publicar workflows.

## Conectores previstos

A integração OpenClaw será o adaptador de orquestração. WhatsApp e Telegram serão canais autenticados e restritos ao proprietário. Google Calendar usará OAuth com escopo mínimo e confirmação para alterações. Open Finance será conectado inicialmente pelo fluxo pessoal do Meu Pluggy, somente para contas próprias e em modo de leitura, ou por um provedor comercial quando o produto evoluir para múltiplos usuários.

## Segurança para futura venda

Antes de comercializar o produto, será necessário separar completamente os dados por usuário, implementar cofre de segredos, consentimento e revogação, auditoria, política de retenção, backup e restauração, gestão de incidentes, assinatura dos instaladores, atualização segura, termos de uso, política de privacidade e revisão profissional de LGPD, Open Finance e regras dos canais de mensagens.

## Política de contribuição

Toda mudança funcional deve vir acompanhada de documentação e testes correspondentes. Não adicionar credenciais reais, dumps bancários, conversas privadas ou arquivos de sessão do WhatsApp ao repositório. Alterações de integração devem declarar as permissões mínimas necessárias e o fluxo de revogação.
