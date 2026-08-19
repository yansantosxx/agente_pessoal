@echo off
setlocal
set "AGENTE_PESSOAL_HOME=%USERPROFILE%\.agente_pessoal"
set "AGENTE_PESSOAL_ROOT=%~dp0"
set "NODE_OPTIONS=--enable-source-maps"

where node >nul 2>nul
if errorlevel 1 (
  echo Node.js 22 ou superior nao foi encontrado.
  echo Instale Node.js e execute novamente.
  exit /b 1
)

node "%AGENTE_PESSOAL_ROOT%packages\core\dist\cli.js" %*
endlocal
