@echo off
setlocal
set "AGENTE_PESSOAL_HOME=%USERPROFILE%\.agente_pessoal"
set "AGENTE_PESSOAL_ROOT=%~dp0"
set "BUNDLED_NODE=%AGENTE_PESSOAL_ROOT%node-runtime\node.exe"
set "BUNDLED_CLI=%AGENTE_PESSOAL_ROOT%build\agente-pessoal.js"

if exist "%BUNDLED_NODE%" if exist "%BUNDLED_CLI%" (
  "%BUNDLED_NODE%" "%BUNDLED_CLI%" %*
  exit /b %errorlevel%
)

where node >nul 2>nul
if errorlevel 1 (
  echo Node.js 22 ou superior nao foi encontrado.
  echo Use o instalador oficial do agente_pessoal ou instale Node.js 22.
  exit /b 1
)

if exist "%AGENTE_PESSOAL_ROOT%packages\core\dist\cli.js" (
  node "%AGENTE_PESSOAL_ROOT%packages\core\dist\cli.js" %*
  exit /b %errorlevel%
)

echo Arquivo principal do agente_pessoal nao foi encontrado.
exit /b 1
