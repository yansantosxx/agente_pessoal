# Instalação do agente_pessoal

## Windows

A versão distribuível será o arquivo `agente_pessoal_setup_<versão>.exe`, gerado pelo workflow de release. O instalador cria o diretório do programa, instala o launcher e oferece a inicialização do perfil local. O arquivo de configuração e os segredos ficam no perfil do usuário, não no diretório de instalação.

## Ubuntu

No repositório local, execute:

```bash
bash scripts/install/install-ubuntu.sh
```

O instalador verifica Node.js 22 ou superior e pnpm 11, pergunta o diretório de instalação, compila os pacotes e cria o comando `agente-pessoal` em `~/.local/bin`. Depois, `agente-pessoal init` cria `~/.agente_pessoal` com diretórios privados para dados, logs e segredos.

## macOS

No repositório local, execute:

```bash
bash scripts/install/install-macos.sh
```

O comportamento é equivalente ao Ubuntu. O macOS poderá exigir aprovação do Terminal nas configurações de privacidade caso o usuário execute scripts baixados da internet; releases futuras deverão ser assinadas e notarizadas antes de distribuição pública.

## Diagnóstico

```bash
agente-pessoal status
agente-pessoal doctor
```

O diagnóstico confirma a existência da configuração, mantém shell, ações financeiras e protocolos fiscais bloqueados por padrão e lista apenas os IDs dos conectores ativos.

## Configuração de conectores

Copie `.env.example` para um arquivo local protegido apenas se precisar configurar um conector. Nunca cole tokens em issues, commits, mensagens ou arquivos públicos. Os conectores serão habilitados individualmente, com escopo mínimo e revisão do fluxo de revogação.

## Atualização

Antes de atualizar, faça backup de `~/.agente_pessoal`. Em desenvolvimento, sincronize o repositório, reinstale dependências e compile novamente:

```bash
git pull --ff-only
pnpm install --frozen-lockfile
pnpm build
pnpm test
```
