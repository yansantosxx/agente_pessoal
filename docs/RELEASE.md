# Releases e artefatos baixáveis

## Pacotes Linux/macOS

O script `scripts/build/package.sh` instala dependências, compila o workspace e monta um diretório limpo contendo os pacotes compilados, scripts de instalação, README, `.env.example` e documentação. Ele gera um `.tar.gz`, um `.zip` quando o utilitário estiver disponível e o arquivo `SHA256SUMS`.

Para validar um download:

```bash
cd release
sha256sum -c SHA256SUMS
```

O usuário deve extrair o pacote, executar o instalador correspondente e inicializar o perfil local. O pacote não inclui `node_modules`, dados pessoais, tokens, sessão WhatsApp, banco local ou arquivos de log.

## Instalador Windows

O build nativo usa NSIS no Linux. O script `scripts/build/package-windows-native.sh` instala as dependências, gera um bundle único da CLI, baixa o `node.exe` oficial compatível com a versão mínima do projeto, verifica o SHA-256 do download e chama `installer/windows/agente_pessoal.nsi`. O resultado é `release/agente_pessoal_setup_<versão>.exe`, acompanhado por um checksum portátil.

O instalador inclui o runtime Node, o bundle da CLI, o launcher, README e documentação. Assim, a máquina Windows não precisa ter Node instalado. O instalador cria o perfil em `%USERPROFILE%\\.agente_pessoal`; os dados não são colocados dentro do diretório do programa.

Também existe um script de build em runner Windows, `scripts/build/package-windows.ps1`, usando Inno Setup. A distribuição pública deverá assinar o instalador com certificado de código e publicar hashes. Antes da venda do produto, o instalador também deverá ter processo de atualização segura, rollback e política de suporte.

## GitHub Actions

O workflow de CI foi preparado em `ci.yml.pending` fora do repositório porque o token GitHub utilizado para o primeiro push não possuía a permissão `workflows`. Quando a permissão estiver habilitada, mova o arquivo para `.github/workflows/ci.yml`, faça commit separado e valide o workflow em um Pull Request ou branch de release.

O workflow testa Ubuntu, macOS e Windows, executa build e testes e, em tags `v*`, gera o instalador Windows e o anexa à release.

## Versionamento

A versão segue SemVer. A primeira base publicada é `0.1.0`. Mudanças incompatíveis de contrato de conector exigem aumento de versão major ou uma migração explícita. Toda release deve conter changelog, instruções de atualização, checksums e notas de segurança.
