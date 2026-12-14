import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'widgets.dart';

Future<String?> askText(
  BuildContext context, {
  required String title,
  required String label,
  String initial = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _TextDialog(title: title, label: label, initial: initial),
  );
}

Future<bool> askConfirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'حذف',
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AdminDialog(
      title: title,
      actionLabel: confirmLabel,
      onAction: () => Navigator.of(context).pop(true),
      child: Text(message, style: T.small.copyWith(color: Palette.of(context).t3, height: 1.6)),
    ),
  );
  return confirmed ?? false;
}

class AdminDialog extends StatelessWidget {
  const AdminDialog({
    super.key,
    required this.title,
    required this.child,
    required this.actionLabel,
    required this.onAction,
    this.width = 430,
  });

  final String title;
  final Widget child;
  final String actionLabel;
  final VoidCallback? onAction;
  final double width;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PopIn(child: Dialog(
        backgroundColor: p.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.card)),
        child: Container(
          width: width,
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 14),
              Flexible(child: SingleChildScrollView(child: child)),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: SoftButton(
                      label: 'رجوع',
                      height: 44,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PrimaryButton(
                      label: actionLabel,
                      height: 44,
                      onTap: onAction,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      )),
    );
  }
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({required this.title, required this.label, required this.initial});

  final String title;
  final String label;
  final String initial;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminDialog(
      title: widget.title,
      actionLabel: 'حفظ',
      onAction: () => Navigator.of(context).pop(_text.text.trim()),
      child: PosField(label: widget.label, controller: _text),
    );
  }
}

// SUMMARY
// Shared dialogs for the admin screens: a styled dialog frame with back and
// action buttons, a one-field text prompt, and a yes/no confirmation.
