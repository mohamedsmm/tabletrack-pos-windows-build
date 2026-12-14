import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/api/api_client.dart';
import '../../../core/config/app_config.dart';
import '../../../core/json.dart';

typedef AppRelease = ({String version, String notes, bool mandatory, String url, String sha256});

class AppUpdater {
  AppUpdater(this._api);

  final ApiClient _api;

  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

  Future<AppRelease?> newerRelease() async {
    final data = asMap(await _api.get('/pos/app-version'));
    final version = asString(data['version']);
    final windows = asMap(data['windows']);
    final url = asString(windows['url']);
    final sha256 = asString(windows['sha256']);
    if (version == null || url == null || sha256 == null) return null;
    if (!isNewerVersion(version, AppConfig.appVersion)) return null;
    // An installer runs with full rights, so it is only taken from the server this till already signs in to.
    if (Uri.tryParse(url)?.host != Uri.tryParse(_api.baseUrl)?.host) return null;
    return (
      version: version,
      notes: asString(data['notes_ar']) ?? '',
      mandatory: data['mandatory'] == true,
      url: url,
      sha256: sha256.toLowerCase(),
    );
  }

  Future<File> download(AppRelease release) async {
    final folder = await getTemporaryDirectory();
    final file = File('${folder.path}${Platform.pathSeparator}iCodetPOS-Setup-${release.version}.exe');
    if (await file.exists() && await _matches(file, release.sha256)) return file;
    await Dio().download(release.url, file.path);
    if (await _matches(file, release.sha256)) return file;
    await file.delete();
    throw StateError('The downloaded installer does not match the published one.');
  }

  // The installer closes this window itself, so a refused Windows prompt leaves the till running.
  Future<void> install(File installer) => Process.start(
        installer.path,
        const ['/SP-', '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/CLOSEAPPLICATIONS', '/FORCECLOSEAPPLICATIONS'],
        mode: ProcessStartMode.detached,
      );

  Future<bool> _matches(File file, String sha256) async {
    final hash = await Sha256().hash(await file.readAsBytes());
    return hash.bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join() == sha256;
  }
}

bool isNewerVersion(String candidate, String current) {
  List<int> parts(String version) => version.split('.').map((part) => int.tryParse(part) ?? 0).toList();
  final a = parts(candidate);
  final b = parts(current);
  for (var i = 0; i < a.length || i < b.length; i++) {
    final x = i < a.length ? a[i] : 0;
    final y = i < b.length ? b[i] : 0;
    if (x != y) return x > y;
  }
  return false;
}

// SUMMARY
// The till's self-updater: asks the server for the published version, downloads a newer installer
// from that same server, checks it byte for byte against the published fingerprint and runs it silently.
