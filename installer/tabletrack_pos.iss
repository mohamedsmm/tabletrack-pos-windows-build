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
ShowLanguageDialog=yes
OutputDir=..\build\installer
OutputBaseFilename=iCodetPOS-Setup-{#AppVersion}
VersionInfoVersion={#AppVersion}
SetupIconFile=..\assets\icon\app.ico
UninstallDisplayIcon={app}\{#AppExeName}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern dark hidebevels includetitlebar
WizardImageFile=wizard-large-100.bmp,wizard-large-125.bmp,wizard-large-150.bmp
WizardSmallImageFile=wizard-small-100.bmp,wizard-small-125.bmp,wizard-small-150.bmp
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
english.DesktopTask=Desktop shortcut — to open the program quickly
english.StartupTask=Start the program with Windows — recommended for the main till
english.FirewallTask=Allow through the firewall — so this device reaches the branch's other devices on the local network
english.OptionsGroup=Options
english.FirewallStatus=Setting up the firewall…
english.LaunchNow=Run the program now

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
; Branch tills reach the main till on these ports; without the rule Windows blocks them.
Filename: "netsh"; Parameters: "advfirewall firewall add rule name=""iCodet POS"" dir=in action=allow program=""{app}\{#AppExeName}"" enable=yes"; StatusMsg: "{cm:FirewallStatus}"; Flags: runhidden; Tasks: firewall
Filename: "{app}\{#AppExeName}"; Description: "{cm:LaunchNow}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "netsh"; Parameters: "advfirewall firewall delete rule name=""TableTrack POS"""; Flags: runhidden; RunOnceId: "RemoveFirewallRule"

[UninstallDelete]
; The till keeps its local database in the user profile, not here, so an
; uninstall does not wipe queued orders. Nothing extra to delete.
Type: filesandordirs; Name: "{app}"
