# TableTrack POS

Flutter point-of-sale client for restaurants. Windows desktop is the product;
the web build is a review build for looking at screens, not for running a till.

## Requirements

- Flutter 3.50.2 (stable) or newer
- Windows build: a Windows 10/11 host with Visual Studio 2022 and the
  "Desktop development with C++" workload. Flutter needs a Windows host;
  `flutter build windows` cannot run on Linux or macOS.
- Web build: any host with Chrome, for review

## Build

```bash
flutter pub get

# web (review build, no local database on web)
./tool/build_web.sh          # -> tabletrack_pos_web_<build>.zip

# windows (product build)
flutter build windows --release
# output: build/windows/x64/runner/Release/  (tabletrack_pos.exe + DLLs + data/)
```

Windows CI: `appveyor.yml` builds on `windows-latest` and uploads a zip of the
Release folder as an artifact.

## Configuration

The app talks to the Laravel backend at `https://<host>/api/application-integration`.
Sign-in uses a device activation code plus a staff PIN. Every screen reads from a
backend endpoint and uses the backend's own field names; money comes from the server.

## Layout

- `lib/core/` - API client, session, sync, shared widgets and theme
- `lib/features/<area>/` - `data/` repository, `domain/` models, `ui/` screens
- Screens never call the API directly: screen -> controller -> repository -> API
- `tool/` - build and inspection scripts
