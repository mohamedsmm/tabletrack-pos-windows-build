; Inno Setup script for the iCodet POS till app, laid out as the installer design:
; welcome and language, terms, place and options, installing, done.
; Build the app first:  flutter build windows --release
; Then compile:         iscc installer\tabletrack_pos.iss

#define AppName "iCodet POS"
#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif
#define AppPublisher "iCodet"
#define AppExeName "tabletrack_pos.exe"

[Setup]
AppId={{8E2C1B44-5F31-4E1B-9C3D-2B7A6C0E9D11}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={autopf}\Restaurant POS
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
DisableWelcomePage=no
DisableDirPage=no
ShowLanguageDialog=no
LanguageDetectionMethod=none
UsePreviousLanguage=no
DisableReadyPage=yes
OutputDir=..\build\installer
OutputBaseFilename=iCodetPOS-Setup-{#AppVersion}
VersionInfoVersion={#AppVersion}
SetupIconFile=..\assets\icon\app.ico
; The site's mark on the site's paper: the same picture the download page shows.
WizardImageFile=..\installer\banner.bmp
WizardSmallImageFile=..\installer\banner-small.bmp
UninstallDisplayIcon={app}\{#AppExeName}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
WizardSizePercent=120
WizardResizable=no
ArchitecturesInstallIn64BitMode=x64compatible
ArchitecturesAllowed=x64compatible
PrivilegesRequired=admin
MinVersion=10.0

[Languages]
Name: "arabic"; MessagesFile: "compiler:Languages\Arabic.isl"; LicenseFile: "terms-ar.txt"
Name: "english"; MessagesFile: "compiler:Default.isl"; LicenseFile: "terms-en.txt"

[Messages]
arabic.WelcomeLabel1=أهلاً بك
arabic.WelcomeLabel2=سيتم تثبيت برنامج كاشير المطاعم على هذا الجهاز. البرنامج يعمل بدون إنترنت، ويحتاج اتصالاً مرة واحدة فقط لربطه بفرعك.%n%nالإصدار {#AppVersion} · Windows 10 أو أحدث
arabic.WizardLicense=شروط الاستخدام
arabic.LicenseAccepted=قرأت الشروط وأوافق عليها
arabic.WizardSelectDir=مكان التثبيت والخيارات
arabic.FinishedHeadingLabel=تم التثبيت
arabic.FinishedLabel=عند فتح البرنامج لأول مرة سيطلب منك كود تفعيل من لوحة التحكم لربط الجهاز بالفرع.
arabic.FinishedLabelNoIcons=عند فتح البرنامج لأول مرة سيطلب منك كود تفعيل من لوحة التحكم لربط الجهاز بالفرع.
arabic.ClickFinish=
english.WelcomeLabel1=Welcome
english.WelcomeLabel2=The restaurant till will be installed on this device. It works without internet and needs a connection only once, to link it to your branch.%n%nVersion {#AppVersion} · Windows 10 or later
english.WizardLicense=Terms of use
english.LicenseAccepted=I have read the terms and accept them
english.WizardSelectDir=Install location and options
english.FinishedHeadingLabel=Installed
english.FinishedLabel=The first time you open the program it asks for an activation code from the dashboard to link this device to the branch.
english.FinishedLabelNoIcons=The first time you open the program it asks for an activation code from the dashboard to link this device to the branch.
english.ClickFinish=

[CustomMessages]
arabic.DesktopTask=اختصار على سطح المكتب — لفتح البرنامج بسرعة
arabic.StartupTask=تشغيل البرنامج مع بدء ويندوز — يُنصح به لجهاز الكاشير الرئيسي
arabic.FirewallTask=السماح عبر جدار الحماية — ليتصل الجهاز بباقي أجهزة الفرع على الشبكة المحلية
arabic.OptionsGroup=الخيارات
arabic.FirewallStatus=إعداد جدار الحماية…
arabic.LaunchNow=تشغيل البرنامج الآن
arabic.StepWelcome=البداية
arabic.StepTerms=الشروط
arabic.StepOptions=الخيارات
arabic.StepInstall=التثبيت
arabic.StepDone=النهاية
arabic.SidebarVersion=الإصدار {#AppVersion} · Windows 10 أو أحدث
english.DesktopTask=Desktop shortcut — to open the program quickly
english.StartupTask=Start the program with Windows — recommended for the main till
english.FirewallTask=Allow through the firewall — so this device reaches the branch's other devices on the local network
english.OptionsGroup=Options
english.FirewallStatus=Setting up the firewall…
english.LaunchNow=Run the program now
english.StepWelcome=Start
english.StepTerms=Terms
english.StepOptions=Options
english.StepInstall=Install
english.StepDone=Finish
english.SidebarVersion=Version {#AppVersion} · Windows 10 or later

[Tasks]
Name: "desktopicon"; Description: "{cm:DesktopTask}"; GroupDescription: "{cm:OptionsGroup}"
Name: "startup"; Description: "{cm:StartupTask}"; GroupDescription: "{cm:OptionsGroup}"
Name: "firewall"; Description: "{cm:FirewallTask}"; GroupDescription: "{cm:OptionsGroup}"

[Files]
; Everything the Flutter build produced, including the data folder and the
; Visual C++ runtime DLLs the build copies next to the exe, so a fresh Windows
; runs it without installing the redistributable.
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[InstallDelete]
; Shortcuts from before the iCodet rename, so an update leaves one icon, not two.
Type: files; Name: "{group}\TableTrack POS.lnk"
Type: files; Name: "{autodesktop}\TableTrack POS.lnk"
Type: files; Name: "{autostartup}\TableTrack POS.lnk"

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon
Name: "{autostartup}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: startup

[Run]
; Removed first so an update does not leave a second copy of the rule.
Filename: "netsh"; Parameters: "advfirewall firewall delete rule name=""iCodet POS"""; Flags: runhidden; Tasks: firewall
; Branch tills reach the main till on these ports; without the rule Windows blocks them.
Filename: "netsh"; Parameters: "advfirewall firewall add rule name=""iCodet POS"" dir=in action=allow program=""{app}\{#AppExeName}"" enable=yes"; StatusMsg: "{cm:FirewallStatus}"; Flags: runhidden; Tasks: firewall
Filename: "{app}\{#AppExeName}"; Description: "{cm:LaunchNow}"; Flags: nowait postinstall skipifsilent
; The till's own updater installs silently; reopen it as the signed-in user, whose profile holds its database.
Filename: "{app}\{#AppExeName}"; Flags: nowait runasoriginaluser; Check: WizardSilent

[UninstallRun]
Filename: "netsh"; Parameters: "advfirewall firewall delete rule name=""{#AppName}"""; Flags: runhidden; RunOnceId: "RemoveFirewallRule"

[UninstallDelete]
; The till keeps its local database in the user profile, not here, so an
; uninstall does not wipe queued orders. Nothing extra to delete.
Type: filesandordirs; Name: "{app}"

[Code]
// The installer design: a teal side bar naming the five steps, the pages beside it.
const
  AccentColor = $008B7E08;
  AccentDark = $00706607;
  StepCount = 5;

var
  StepLabels: array[0..4] of TNewStaticText;
  StepNames: array[0..4] of String;
  StepHighlight: TPanel;

function StepOf(PageID: Integer): Integer;
begin
  case PageID of
    wpWelcome: Result := 0;
    wpLicense: Result := 1;
    wpInstalling, wpPreparing: Result := 3;
    wpFinished: Result := 4;
  else
    Result := 2;
  end;
end;

function SidebarText(Parent: TWinControl; Caption: String; Top, Size: Integer; Bold: Boolean): TNewStaticText;
begin
  Result := TNewStaticText.Create(WizardForm);
  Result.Parent := Parent;
  Result.AutoSize := False;
  Result.SetBounds(ScaleX(24), Top, Parent.Width - ScaleX(48), ScaleY(Size * 2 + 6));
  Result.Caption := Caption;
  Result.Color := AccentColor;
  Result.Font.Color := clWhite;
  Result.Font.Size := Size;
  if Bold then Result.Font.Style := [fsBold];
end;

procedure WidenLabel(Control: TControl; Page: TWinControl);
begin
  Control.Left := ScaleX(28);
  Control.Width := Page.Width - ScaleX(56);
end;

procedure InitializeWizard;
var
  Sidebar: TPanel;
  Width, I: Integer;
  Version: TNewStaticText;
begin
  Width := ScaleX(210);
  Sidebar := TPanel.Create(WizardForm);
  Sidebar.Parent := WizardForm;
  Sidebar.SetBounds(0, 0, Width, WizardForm.ClientHeight);
  Sidebar.BevelOuter := bvNone;
  Sidebar.ParentBackground := False;
  Sidebar.Color := AccentColor;

  SidebarText(Sidebar, '{#AppName}', ScaleY(26), 15, True);

  StepHighlight := TPanel.Create(WizardForm);
  StepHighlight.Parent := Sidebar;
  StepHighlight.BevelOuter := bvNone;
  StepHighlight.ParentBackground := False;
  StepHighlight.Color := AccentDark;
  StepHighlight.SetBounds(ScaleX(12), 0, Width - ScaleX(24), ScaleY(36));

  StepNames[0] := CustomMessage('StepWelcome');
  StepNames[1] := CustomMessage('StepTerms');
  StepNames[2] := CustomMessage('StepOptions');
  StepNames[3] := CustomMessage('StepInstall');
  StepNames[4] := CustomMessage('StepDone');
  for I := 0 to StepCount - 1 do
    StepLabels[I] := SidebarText(Sidebar, StepNames[I], ScaleY(84) + I * ScaleY(40), 10, False);

  Version := SidebarText(Sidebar, CustomMessage('SidebarVersion'), WizardForm.ClientHeight - ScaleY(52), 8, False);
  Version.Height := ScaleY(40);
  Version.Font.Color := $00E5E0C8;

  WizardForm.OuterNotebook.Left := Width;
  WizardForm.OuterNotebook.Width := WizardForm.ClientWidth - Width;
  WizardForm.Bevel.Left := Width;
  WizardForm.Bevel.Width := WizardForm.ClientWidth - Width;

  WizardForm.WizardBitmapImage.Visible := False;
  WizardForm.WizardBitmapImage2.Visible := False;
  WizardForm.WizardSmallBitmapImage.Visible := False;

  WidenLabel(WizardForm.WelcomeLabel1, WizardForm.WelcomePage);
  WidenLabel(WizardForm.WelcomeLabel2, WizardForm.WelcomePage);
  WidenLabel(WizardForm.FinishedHeadingLabel, WizardForm.FinishedPage);
  WidenLabel(WizardForm.FinishedLabel, WizardForm.FinishedPage);
  WidenLabel(WizardForm.RunList, WizardForm.FinishedPage);
  WizardForm.WelcomeLabel1.Font.Size := 18;
  WizardForm.FinishedHeadingLabel.Font.Size := 18;
  WizardForm.PageNameLabel.Width := WizardForm.MainPanel.Width - WizardForm.PageNameLabel.Left * 2;
  WizardForm.PageDescriptionLabel.Width := WizardForm.MainPanel.Width - WizardForm.PageDescriptionLabel.Left * 2;
end;

procedure CurPageChanged(CurPageID: Integer);
var
  Current, I: Integer;
begin
  Current := StepOf(CurPageID);
  StepHighlight.Top := StepLabels[Current].Top - ScaleY(8);
  for I := 0 to StepCount - 1 do
  begin
    if I = Current then
    begin
      StepLabels[I].Font.Style := [fsBold];
      StepLabels[I].Color := AccentDark;
    end else begin
      StepLabels[I].Font.Style := [];
      StepLabels[I].Color := AccentColor;
    end;
    if I <= Current then
      StepLabels[I].Font.Color := clWhite
    else
      StepLabels[I].Font.Color := $00D5D0B0;
    if I < Current then
      StepLabels[I].Caption := #$2713 + '   ' + StepNames[I]
    else
      StepLabels[I].Caption := IntToStr(I + 1) + '   ' + StepNames[I];
  end;
end;
