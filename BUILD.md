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

Install [Inno Setup 6](https://jrsoftware.org/isdl.php), then:

```powershell
iscc installer\tabletrack_pos.iss
```

The installer appears at `build\installer\TableTrackPOS-Setup.exe`.

## 5. Running it on the till

- Windows 10 or 11, 64-bit.
- The app needs the branch server address and the licence key. Both go in on the activation screen the first time.
- Receipt printers on the local network are reached on port 9100, so the till and the printer must be on the same network.

## Notes

- `flutter test` runs the unit tests.
- `flutter analyze` must stay clean before you ship a build.
