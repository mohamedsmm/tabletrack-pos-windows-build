import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/widgets.dart';

/// قسم موجود في البرنامج لكن التعديل فيه لسه من لوحة التحكم: لا أزرار معطّلة،
/// ولا حقول مخترعة. بيقول بصراحة إيه اللي بيعمله وإيه اللي ناقص عشان يتعدّل هنا.
class DashboardManagedSection extends StatelessWidget {
  const DashboardManagedSection({
    super.key,
    required this.title,
    required this.summary,
    required this.items,
    this.needs,
  });

  final String title;
  final String summary;
  final List<String> items;

  /// اللي ناقص عشان القسم يتحول للحفظ المحلي.
  final String? needs;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardBox(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(title, style: T.label.copyWith(color: p.t1)),
                        const Spacer(),
                        const StatusPill(
                          label: 'تُدار من لوحة التحكم',
                          tone: PillTone.neutral,
                          height: 22,
                          fontSize: 10.5,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(summary, style: T.small.copyWith(color: p.t3, fontSize: 12)),
                    const SizedBox(height: 8),
                    for (final item in items)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(color: p.t5, shape: BoxShape.circle),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(item, style: T.small.copyWith(color: p.t2, fontSize: 12)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              CardBox(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: p.t4),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        needs ??
                            'التعديل هنا يفتح بعد اعتماد شكل الطلب من الخادم، ووقتها يُحفظ على الجهاز أولًا مثل بقية الأقسام.',
                        style: T.small.copyWith(color: p.t4, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
