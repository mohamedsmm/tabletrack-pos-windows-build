# Building the Windows app

## 1. Install the tools

1. Flutter SDK 3.50.2 (stable), unpacked somewhere without spaces, for example `C:\src\flutter`.
   Add `C:\src\flutter\bin` to your PATH.
2. Visual Studio 2022 (Community is fine) with the workload **Desktop development with C++**.
   In the installer make sure these individual components are ticked:
   - MSVC v143 C++ build tools
   - Windows 10 or 11 SDK
   - C++ CMake tools for Windows
3. Open a new PowerShell window and check everything:

```powershell
flutter --version
flutter doctor
```

`flutter doctor` must show a green tick for "Visual Studio - develop Windows apps". Fix anything red before going on.

## 2. Get the code and the packages

```powershell
cd C:\src
git clone <your-repo-url> tabletrack_pos
cd tabletrack_pos
flutter pub get
```

## 3. Build

```powershell
flutter build windows --release
```

The app lands in:

```
build\windows\x64\runner\Release\
```

That folder is the whole program. `tabletrack_pos.exe` is the entry point; keep the `data\` folder next to it.

## 4. Make an installer

Install [Inno Setup 6](https://jrsoftware.org/isdl.php) with its Arabic language file, copy the Visual C++ runtime
(`msvcp140*.dll`, `vcruntime140*.dll` from `C:\Windows\System32`) into the Release folder, then:

```powershell
iscc /DAppVersion=1.0.0 installer	abletrack_pos.iss
```

The installer appears at `build\installer\TableTrackPOS-Setup-1.0.0.exe`. AppVeyor does all of this on every push and
publishes the installer and a zip, numbered `1.0.<build>`; the same number shows on the lock screen and in settings.

## 5. Running it on the till

- Windows 10 or 11, 64-bit. The installer carries the Visual C++ runtime, so nothing else is needed.
- First start: type the server address and an activation code from the dashboard (MultiPOS settings, or Devices on
  another till). The code is single-use and the branch's device limit comes from the plan.
- The device id is kept in the Windows Credential Manager of the signed-in Windows user: reinstalling keeps it, another
  Windows user counts as another device.
- Queued orders and the local cache live in `%APPDATA%`, so uninstalling or upgrading does not lose them. A new version
  installs over the old one.
- Receipt printers on the local network are reached on port 9100, so the till and the printer must be on the same network.

## Notes

- `flutter test` runs the unit tests.
- `flutter analyze` must stay clean before you ship a build.
