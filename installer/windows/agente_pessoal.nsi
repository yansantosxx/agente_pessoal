!include "MUI2.nsh"

Unicode True
RequestExecutionLevel user

!ifndef APP_VERSION
  !define APP_VERSION "0.1.0"
!endif
!ifndef APP_STAGE
  !define APP_STAGE "."
!endif
!ifndef APP_OUT
  !define APP_OUT "${APP_STAGE}/../agente_pessoal_setup_${APP_VERSION}.exe"
!endif

Name "agente_pessoal"
Caption "agente_pessoal ${APP_VERSION}"
OutFile "${APP_OUT}"
InstallDir "$LOCALAPPDATA\agente_pessoal"
InstallDirRegKey HKCU "Software\agente_pessoal" "InstallDir"

SetCompressor /SOLID lzma
ShowInstDetails show
ShowUninstDetails show

!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "Bem-vindo ao agente_pessoal"
!define MUI_WELCOMEPAGE_TEXT "Este assistente irá instalar o agente_pessoal no seu computador.$\r$\n$\r$\nA instalação inclui o runtime necessário, cria o perfil local e registra um log detalhado."
!define MUI_DIRECTORYPAGE_TEXT_TOP "Escolha onde o programa será instalado. Seus dados pessoais ficarão no perfil do usuário, separados desta pasta."
!define MUI_INSTFILESPAGE_FINISHHEADER_TEXT "Instalação concluída"
!define MUI_INSTFILESPAGE_FINISHHEADER_SUBTEXT "O agente_pessoal foi instalado e o perfil local foi inicializado."
!define MUI_FINISHPAGE_TITLE "O agente_pessoal está instalado"
!define MUI_FINISHPAGE_TEXT "Você pode abrir o diagnóstico para confirmar a instalação.$\r$\n$\r$\nO log do instalador fica em:$\r$\n$INSTDIR\install.log$\r$\n$\r$\nO log do aplicativo fica em:$\r$\n%USERPROFILE%\\.agente_pessoal\\logs\\app.log"
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_TEXT "Executar diagnóstico agora"
!define MUI_FINISHPAGE_RUN_FUNCTION "LaunchDiagnostic"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_LANGUAGE "PortugueseBR"

Function LogLine
  Exch $0
  FileOpen $1 "$INSTDIR\install.log" a
  FileWrite $1 "[${__DATE__} ${__TIME__}] $0$\r$\n"
  FileClose $1
  Pop $0
FunctionEnd

Function LaunchDiagnostic
  ExecShell "open" "$INSTDIR\agente-pessoal.cmd" "doctor"
FunctionEnd

Function .onInit
  SetShellVarContext current
FunctionEnd

Section "agente_pessoal" SecMain
  SectionIn RO
  SetOutPath "$INSTDIR"
  Push "Instalação iniciada."
  Call LogLine
  DetailPrint "Copiando o núcleo do agente_pessoal..."
  File /r "${APP_STAGE}/build"
  File /r "${APP_STAGE}/node-runtime"
  File "${APP_STAGE}/installer/windows/agente-pessoal.cmd"
  File "${APP_STAGE}/README.md"
  File /r "${APP_STAGE}/docs"
  Push "Arquivos do programa copiados."
  Call LogLine
  DetailPrint "Criando atalhos e diretórios..."
  CreateDirectory "$SMPROGRAMS\agente_pessoal"
  CreateShortCut "$SMPROGRAMS\agente_pessoal\agente_pessoal.lnk" "$INSTDIR\agente-pessoal.cmd"
  CreateShortCut "$DESKTOP\agente_pessoal.lnk" "$INSTDIR\agente-pessoal.cmd"
  Push "Atalhos criados."
  Call LogLine
  WriteRegStr HKCU "Software\agente_pessoal" "InstallDir" "$INSTDIR"
  WriteUninstaller "$INSTDIR\uninstall.exe"
  Push "Registro e desinstalador criados."
  Call LogLine
  DetailPrint "Inicializando o perfil local..."
  Push "Inicializando o perfil local."
  Call LogLine
  ExecWait '"$INSTDIR\node-runtime\node.exe" "$INSTDIR\build\agente-pessoal.js" init' $0
  StrCmp $0 "0" InitOk
  Push "Falha na inicialização do perfil local."
  Call LogLine
  DetailPrint "Falha na inicialização. Código de saída: $0"
  MessageBox MB_OK|MB_ICONSTOP "A instalação não foi concluída.$\r$\n$\r$\nCódigo de saída: $0$\r$\n$\r$\nConsulte o log em:$\r$\n$INSTDIR\install.log"
  Abort

InitOk:
  Push "Perfil local inicializado com sucesso."
  Call LogLine
  DetailPrint "Perfil local inicializado com sucesso."
  MessageBox MB_OK|MB_ICONINFORMATION "O agente_pessoal foi instalado com sucesso.$\r$\n$\r$\nLog do instalador:$\r$\n$INSTDIR\install.log$\r$\n$\r$\nClique em Concluir para abrir o diagnóstico."
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  Delete "$DESKTOP\agente_pessoal.lnk"
  Delete "$SMPROGRAMS\agente_pessoal\agente_pessoal.lnk"
  RMDir "$SMPROGRAMS\agente_pessoal"
  DeleteRegKey HKCU "Software\agente_pessoal"
  RMDir /r "$INSTDIR"
  ; O perfil %USERPROFILE%\\.agente_pessoal não é apagado automaticamente.
SectionEnd
