import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

const _backupType = XTypeGroup(label: 'TableTrack POS', extensions: ['sqlite']);

class DatabaseBackupCard extends ConsumerStatefulWidget {
  const DatabaseBackupCard({super.key});

  @override
  ConsumerState<DatabaseBackupCard> createState() => _DatabaseBackupCardState();
}

class _DatabaseBackupCardState extends ConsumerState<DatabaseBackupCard> {
  bool _busy = false;

  void _notice(String message, {bool error = false}) =>
      ref.read(noticeProvider.notifier).show(message, isError: error, isSuccess: !error);

  Future<void> _backup() async {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    final location = await getSaveLocation(
      suggestedName: 'tabletrack-pos-${now.year}${two(now.month)}${two(now.day)}-${two(now.hour)}${two(now.minute)}.sqlite',
      acceptedTypeGroups: const [_backupType],
    );
    if (location == null) return;
    final path = location.path.toLowerCase().endsWith('.sqlite') ? location.path : '${location.path}.sqlite';
    setState(() => _busy = true);
    try {
      final services = ref.read(servicesProvider);
      await services.db.backupTo(path);
      // وقت آخر نسخة يتخزن على الجهاز، فالقسم يقوله حتى بدون إنترنت.
      await KvCache(services.db).write('backup.last', {
        'path': path,
        'at': DateTime.now().toIso8601String(),
      });
      _notice('تم حفظ النسخة الاحتياطية في $path');
    } catch (error) {
      _notice('تعذّر حفظ النسخة الاحتياطية: $error', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final file = await openFile(acceptedTypeGroups: const [_backupType]);
    if (file == null || !mounted) return;
    final services = ref.read(servicesProvider);
    final waiting = await services.sync.pendingOrders() + await services.sync.pendingOutbox();
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _RestoreDialog(fileName: file.name, waiting: waiting),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await services.db.stageRestore(file.path);
      await services.db.restartApp();
    } on FormatException catch (error) {
      _notice(error.message, error: true);
    } catch (error) {
      _notice('تعذّر استرجاع النسخة: $error', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: p.w04, borderRadius: BorderRadius.circular(R.field)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('قاعدة بيانات الجهاز', style: T.small.copyWith(color: p.t1)),
                Text('نسخة احتياطية من الطلبات والمدفوعات والإعدادات المحفوظة على هذا الجهاز، أو استرجاع نسخة سابقة.',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SoftButton(label: 'نسخة احتياطية', icon: Icons.download_outlined, height: 40, onTap: _busy ? null : _backup),
          const SizedBox(width: 8),
          SoftButton(label: 'استرجاع نسخة', icon: Icons.upload_outlined, height: 40, onTap: _busy ? null : _restore),
        ],
      ),
    );
  }
}

class _RestoreDialog extends StatelessWidget {
  const _RestoreDialog({required this.fileName, required this.waiting});

  final String fileName;
  final int waiting;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Dialog(
      child: SizedBox(
        width: 420,
        child: Panel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('استرجاع نسخة احتياطية', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 8),
              Text(
                'ستُستبدل بيانات هذا الجهاز بالنسخة «$fileName» ثم يُعاد تشغيل البرنامج. '
                'تُحفظ البيانات الحالية بجوارها باسم before-restore.',
                style: T.small.copyWith(color: p.t3, height: 1.7),
              ),
              if (waiting > 0) ...[
                const SizedBox(height: 8),
                Text(
                  'تنبيه: يوجد $waiting من الطلبات والمدفوعات على هذا الجهاز لم تُرفع للسيرفر بعد، وستضيع إن لم تكن في النسخة المختارة.',
                  style: T.small.copyWith(color: p.bad, height: 1.7),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GhostButton(label: 'إلغاء', height: 46, onTap: () => Navigator.of(context).pop(false)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PrimaryButton(label: 'استرجاع وإعادة التشغيل', height: 46, onTap: () => Navigator.of(context).pop(true)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// SUMMARY
// Settings card for the till's local database: saves a backup copy to a file the cashier picks,
// and restores a picked backup after a confirmation that warns about unsent orders and payments.
