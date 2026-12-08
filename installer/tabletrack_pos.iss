; Inno Setup script for the TableTrack POS till app.
; Build the app first:  flutter build windows --release
; Then compile:         iscc installer\tabletrack_pos.iss

#define AppName "TableTrack POS"
#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif
#define AppPublisher "TableTrack"
#define AppExeName "tabletrack_pos.exe"

[Setup]
AppId={{8E2C1B44-5F31-4E1B-9C3D-2B7A6C0E9D11}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
OutputDir=..\build\installer
OutputBaseFilename=TableTrackPOS-Setup-{#AppVersion}
VersionInfoVersion={#AppVersion}
SetupIconFile=..\assets\icon\app.ico
UninstallDisplayIcon={app}\{#AppExeName}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible
ArchitecturesAllowed=x64compatible
PrivilegesRequired=admin
MinVersion=10.0

[Languages]
Name: "arabic"; MessagesFile: "compiler:Languages\Arabic.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
; Everything the Flutter build produced, including the data folder and the
; Visual C++ runtime DLLs the build copies next to the exe, so a fresh Windows
; runs it without installing the redistributable.
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Run]
; Branch tills reach the main till on these ports; without the rule Windows blocks them.
Filename: "netsh"; Parameters: "advfirewall firewall add rule name=""TableTrack POS"" dir=in action=allow program=""{app}\{#AppExeName}"" enable=yes"; Flags: runhidden
Filename: "{app}\{#AppExeName}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "netsh"; Parameters: "advfirewall firewall delete rule name=""TableTrack POS"""; Flags: runhidden; RunOnceId: "RemoveFirewallRule"

[UninstallDelete]
; The till keeps its local database in the user profile, not here, so an
; uninstall does not wipe queued orders. Nothing extra to delete.
Type: filesandordirs; Name: "{app}"
