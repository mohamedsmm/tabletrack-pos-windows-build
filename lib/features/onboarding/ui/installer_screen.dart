import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

/// First run: the wizard the merchant sees before the device is linked. It is
/// the app's own setup, so it runs inside the window instead of as a separate
/// installer process.
class InstallerScreen extends StatefulWidget {
  const InstallerScreen({super.key, required this.onDone, this.initialStep = 0});

  final VoidCallback onDone;
  final int initialStep;

  @override
  State<InstallerScreen> createState() => _InstallerScreenState();
}

class _InstallerScreenState extends State<InstallerScreen> {
  late int _step = widget.initialStep;
  String _language = 'ar';
  bool _acceptTerms = true;

  static const _steps = ['البداية', 'الشروط', 'الخيارات', 'التثبيت', 'النهاية'];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      color: p.bg,
      alignment: Alignment.center,
      child: SizedBox(
        width: 980,
        height: 600,
        child: Panel(
          padding: EdgeInsets.zero,
          clip: true,
          child: Row(
            children: [
              Expanded(child: _body(p)),
              _sidebar(p),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sidebar(Palette p) {
    return Container(
      width: 250,
      color: Palette.accent,
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0A0B),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.storefront_outlined,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Text('كاشير المطاعم',
                  style: T.h3.copyWith(color: const Color(0xFF0A0A0B), fontSize: 17)),
            ],
          ),
          const SizedBox(height: 34),
          for (var i = 0; i < _steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == _step
                          ? const Color(0xFF0A0A0B)
                          : const Color(0x33FFFFFF),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: T.tiny.copyWith(
                        color: i == _step ? Colors.white : const Color(0xFF0A0A0B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _steps[i],
                    style: T.body.copyWith(
                      color: const Color(0xFF0A0A0B),
                      fontWeight: i == _step ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          const Spacer(),
          Text(
            'أو أحدث إصدار · Windows 10',
            style: T.tiny.copyWith(color: const Color(0xCC0A0A0B)),
          ),
        ],
      ),
    );
  }

  Widget _body(Palette p) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(36, 32, 36, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _stepBody(p)),
          const SizedBox(height: 16),
          Container(height: 1, color: p.w06),
          const SizedBox(height: 16),
          Row(
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text('إلغاء', style: T.small.copyWith(color: p.t4)),
              ),
              const Spacer(),
              SizedBox(
                width: 150,
                child: PrimaryButton(
                  label: _step == _steps.length - 1 ? 'ابدأ' : 'التالي',
                  height: 52,
                  onTap: () {
                    if (_step == _steps.length - 1) {
                      widget.onDone();
                    } else {
                      setState(() => _step++);
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepBody(Palette p) {
    switch (_step) {
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('شروط الاستخدام', style: T.h1.copyWith(color: p.t1)),
            const SizedBox(height: 16),
            Expanded(
              child: CardBox(
                child: SingleChildScrollView(
                  child: Text(
                    'البرنامج يعمل لصالح مطعم واحد، ويُفعّل على أجهزة الفرع المسموح بها فقط.\n'
                    'البيانات تُحفظ على الجهاز وتُرفع للسيرفر عند توفر الاتصال.\n'
                    'يجب عدم مشاركة كود التفعيل أو ملف الترخيص مع أي جهاز آخر.',
                    style: T.body.copyWith(color: p.t3, height: 1.9),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _CheckRow(
              label: 'أوافق على الشروط',
              value: _acceptTerms,
              onChanged: (v) => setState(() => _acceptTerms = v),
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('الخيارات', style: T.h1.copyWith(color: p.t1)),
            const SizedBox(height: 8),
            Text('مكان التثبيت والاختصارات.', style: T.small.copyWith(color: p.t4)),
            const SizedBox(height: 20),
            _OptionRow(label: 'مجلد التثبيت', value: r'C:\Program Files\TableTrack POS'),
            const SizedBox(height: 10),
            _OptionRow(label: 'اختصار على سطح المكتب', value: 'نعم'),
            const SizedBox(height: 10),
            _OptionRow(label: 'بدء تلقائي مع الويندوز', value: 'لا'),
          ],
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('جارٍ التثبيت', style: T.h1.copyWith(color: p.t1)),
            const SizedBox(height: 20),
            Expanded(
              child: CardBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('نسخ الملفات…', style: T.body.copyWith(color: p.t2)),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: 0.72,
                        minHeight: 8,
                        backgroundColor: p.w08,
                        valueColor: const AlwaysStoppedAnimation(Palette.accent),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('تم تجهيز قاعدة البيانات المحلية والطابعات.',
                        style: T.small.copyWith(color: p.t4)),
                  ],
                ),
              ),
            ),
          ],
        );
      case 4:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: p.good.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(Icons.check_rounded, size: 40, color: p.good),
            ),
            const SizedBox(height: 20),
            Text('تم تثبيت البرنامج', style: T.h1.copyWith(color: p.t1)),
            const SizedBox(height: 8),
            Text('الخطوة التالية ربط الجهاز بفرعك بكود التفعيل.',
                style: T.small.copyWith(color: p.t4)),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('أهلًا بك', style: T.h1.copyWith(color: p.t1, fontSize: 30)),
            const SizedBox(height: 10),
            Text(
              'سيتم تثبيت برنامج كاشير على هذا الجهاز. البرنامج يعمل بدون إنترنت، '
              'ويحتاج اتصالًا مرة واحدة فقط لربطه بفرعك.',
              style: T.body.copyWith(color: p.t3, height: 1.8),
            ),
            const SizedBox(height: 26),
            Text('لغة البرنامج', style: T.small.copyWith(color: p.t4)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _LanguageTile(
                  label: 'العربية',
                  selected: _language == 'ar',
                  onTap: () => setState(() => _language = 'ar'),
                )),
                const SizedBox(width: 12),
                Expanded(child: _LanguageTile(
                  label: 'English',
                  selected: _language == 'en',
                  onTap: () => setState(() => _language = 'en'),
                )),
              ],
            ),
            const Spacer(),
            Text('الإصدار ${AppConfig.appVersion}',
                style: T.tiny.copyWith(color: p.t5)),
          ],
        );
    }
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Palette.accent.withValues(alpha: 0.10) : p.panel,
          borderRadius: BorderRadius.circular(R.tile),
          border: Border.all(
            color: selected ? Palette.accent : p.w10,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: T.body.copyWith(
            color: selected ? p.t1 : p.t3,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: p.w04,
        borderRadius: BorderRadius.circular(R.field),
        border: Border.all(color: p.w06),
      ),
      child: Row(
        children: [
          Text(label, style: T.small.copyWith(color: p.t4)),
          const Spacer(),
          Text(value, style: T.small.copyWith(color: p.t2)),
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: value ? Palette.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: value ? Palette.accent : p.w14),
            ),
            child: value
                ? const Icon(Icons.check, size: 15, color: Color(0xFF0A0A0B))
                : null,
          ),
          const SizedBox(width: 10),
          Text(label, style: T.small.copyWith(color: p.t2)),
        ],
      ),
    );
  }
}
