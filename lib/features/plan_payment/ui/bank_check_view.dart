import 'dart:async';

import 'package:flutter/material.dart';
import 'package:webview_windows/webview_windows.dart';

import '../../../core/theme/tokens.dart';

class BankCheckView extends StatefulWidget {
  const BankCheckView({super.key, required this.html, required this.onReturned});

  final String html;
  final VoidCallback onReturned;

  @override
  State<BankCheckView> createState() => _BankCheckViewState();
}

class _BankCheckViewState extends State<BankCheckView> {
  final _controller = WebviewController();
  StreamSubscription<String>? _urls;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      await _controller.initialize();
      // The bank sends the holder back to our finish page once the code is checked.
      _urls = _controller.url.listen((url) {
        if (url.contains('/geidea/plan/finish')) widget.onReturned();
      });
      await _controller.loadStringContent(widget.html);
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _urls?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    if (_failed) {
      return Center(
        child: Text(
          'تعذر فتح صفحة البنك. تأكد من تثبيت Microsoft Edge WebView2.',
          textAlign: TextAlign.center,
          style: T.body.copyWith(color: p.bad),
        ),
      );
    }
    if (!_ready) return Center(child: CircularProgressIndicator(color: Palette.accent));
    return ClipRRect(borderRadius: BorderRadius.circular(R.tile), child: Webview(_controller));
  }
}

// SUMMARY
// The bank's own confirmation page (the one-time code) shown inside the app, which reports back the
// moment the bank sends the holder to our finish address.
