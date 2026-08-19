#define AppName "agente_pessoal"
#define AppVersion "0.1.0"
#define AppPublisher "agente_pessoal"
#define AppExeName "agente-pessoal.cmd"

[Setup]
AppId={{9D0D1E4A-1AB8-4A65-9D0C-AGENTEPESSOAL01}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={autopf}\agente_pessoal
DefaultGroupName={#AppName}
OutputDir=output
OutputBaseFilename=agente_pessoal_setup_{#AppVersion}
Compression=lzma
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest
ArchitecturesInstallIn64BitMode=x64compatible

[Files]
Source: "..\..\packages\core\dist\*"; DestDir: "{app}\packages\core\dist"; Flags: recursesubdirs ignoreversion
Source: "..\..\packages\connector-sdk\dist\*"; DestDir: "{app}\packages\connector-sdk\dist"; Flags: recursesubdirs ignoreversion
Source: "..\..\packages\connectors\openclaw\dist\*"; DestDir: "{app}\packages\connectors\openclaw\dist"; Flags: recursesubdirs ignoreversion
Source: "..\..\installer\windows\agente-pessoal.cmd"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\docs\*"; DestDir: "{app}\docs"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{group}\agente_pessoal"; Filename: "{app}\agente-pessoal.cmd"
Name: "{userdesktop}\agente_pessoal"; Filename: "{app}\agente-pessoal.cmd"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "Criar atalho na área de trabalho"; GroupDescription: "Atalhos adicionais:"

[Run]
Filename: "{app}\agente-pessoal.cmd"; Parameters: "init"; Description: "Inicializar o perfil local"; Flags: postinstall nowait skipifsilent
