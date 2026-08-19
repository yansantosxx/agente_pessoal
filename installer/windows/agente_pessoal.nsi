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

Page directory
Page instfiles
UninstPage uninstConfirm
UninstPage instfiles

Section "agente_pessoal" SecMain
  SectionIn RO
  SetOutPath "$INSTDIR"
  File /r "${APP_STAGE}/build"
  File /r "${APP_STAGE}/node-runtime"
  File "${APP_STAGE}/installer/windows/agente-pessoal.cmd"
  File "${APP_STAGE}/README.md"
  File /r "${APP_STAGE}/docs"

  WriteRegStr HKCU "Software\agente_pessoal" "InstallDir" "$INSTDIR"
  WriteUninstaller "$INSTDIR\uninstall.exe"

  CreateDirectory "$SMPROGRAMS\agente_pessoal"
  CreateShortCut "$SMPROGRAMS\agente_pessoal\agente_pessoal.lnk" "$INSTDIR\agente-pessoal.cmd"
  CreateShortCut "$DESKTOP\agente_pessoal.lnk" "$INSTDIR\agente-pessoal.cmd"

  ExecWait '"$INSTDIR\agente-pessoal.cmd" init'
SectionEnd

Section "Uninstall"
  Delete "$DESKTOP\agente_pessoal.lnk"
  Delete "$SMPROGRAMS\agente_pessoal\agente_pessoal.lnk"
  RMDir "$SMPROGRAMS\agente_pessoal"
  DeleteRegKey HKCU "Software\agente_pessoal"
  RMDir /r "$INSTDIR"
SectionEnd
