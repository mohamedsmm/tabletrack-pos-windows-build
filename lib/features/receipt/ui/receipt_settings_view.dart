import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../orders/domain/models.dart';
import '../../restaurant/data/local_restaurant_profile.dart';
import '../../restaurant/data/restaurant_details.dart';
import '../data/local_receipt_settings.dart';
import '../domain/receipt_options.dart';
import 'receipt_paper.dart';

typedef LocalReceipt = ({ReceiptOptions options, int pending, String? error});

final localReceiptProvider = FutureProvider.autoDispose<LocalReceipt>((ref) async {
  final services = ref.read(servicesProvider);
  final local = LocalReceiptSettings(services.db, services.api, branchId: ref.read(sessionProvider).branchId ?? 0);
  final options = await local.load();
  return (options: options, pending: await local.pendingCount(), error: await local.lastError());
});

class ReceiptSection extends ConsumerWidget {
  const ReceiptSection({super.key});

  Future<void> _save(WidgetRef ref, ReceiptOptions next) async {
    final services = ref.read(servicesProvider);
    final notice = ref.read(noticeProvider.notifier);
    try {
      await LocalReceiptSettings(services.db, services.api).save(next);
      notice.show('تم الحفظ على الجهاز.', isSuccess: true);
    } catch (error) {
      notice.show('تعذّر الحفظ: $error', isError: true);
    }
    ref.invalidate(localReceiptProvider);
  }

  Future<void> _upload(WidgetRef ref, Future<void> Function(RestaurantDetails details, String path) send) async {
    final file = await openFile(acceptedTypeGroups: const [_imageType]);
    if (file == null) return;
    final services = ref.read(servicesProvider);
    final notice = ref.read(noticeProvider.notifier);
    try {
      await send(RestaurantDetails(services.api), file.path);
      notice.show('تم رفع الصورة.', isSuccess: true);
    } catch (error) {
      notice.show(readableError(error), isError: true);
    }
    ref.invalidate(localReceiptProvider);
  }

  Future<void> _editDetails(BuildContext context, WidgetRef ref, ReceiptOptions options) async {
    final edited = await showDialog<_Details>(context: context, builder: (_) => _DetailsDialog(options: options));
    if (edited == null) return;
    final services = ref.read(servicesProvider);
    final notice = ref.read(noticeProvider.notifier);
    try {
      final branch = await RestaurantDetails(services.api).saveBranch(edited.branch);
      if (edited.phone != options.phone) {
        await LocalRestaurantProfile(services.db, services.api).savePhone(edited.phone);
      }
      final session = ref.read(sessionProvider);
      await ref.read(sessionProvider.notifier).update(session.copyWith(branchName: branch.name));
      notice.show('تم حفظ بيانات الفرع.', isSuccess: true);
    } catch (error) {
      notice.show(readableError(error), isError: true);
    }
    ref.invalidate(localReceiptProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canManage = ref.watch(sessionProvider).can('Manage Settings');
    return ref.watch(localReceiptProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => EmptyState(message: 'تعذّر تحميل إعدادات الإيصال: $error'),
          data: (value) => ReceiptOptionsView(
            options: value.options,
            pending: value.pending,
            syncError: value.error,
            onSave: (next) => _save(ref, next),
            onUploadLogo: canManage ? () => _upload(ref, (details, path) => details.uploadLogo(path)) : null,
            onUploadPaymentQr: canManage ? () => _upload(ref, (details, path) => details.uploadPaymentQr(path)) : null,
            onEditDetails: canManage ? () => _editDetails(context, ref, value.options) : null,
          ),
        );
  }
}

class ReceiptOptionsView extends StatefulWidget {
  const ReceiptOptionsView({
    super.key,
    required this.options,
    this.onSave,
    this.pending = 0,
    this.syncError,
    this.onUploadLogo,
    this.onUploadPaymentQr,
    this.onEditDetails,
  });

  final ReceiptOptions options;
  final ValueChanged<ReceiptOptions>? onSave;
  final VoidCallback? onUploadLogo;
  final VoidCallback? onUploadPaymentQr;
  final VoidCallback? onEditDetails;
  final int pending;
  final String? syncError;

  @override
  State<ReceiptOptionsView> createState() => _ReceiptOptionsViewState();
}

class _ReceiptOptionsViewState extends State<ReceiptOptionsView> {
  late ReceiptOptions _draft = widget.options;
  late final _footer = TextEditingController(text: _draft.footerText);
  late final _signature = TextEditingController(text: _draft.signature);
  late final _dailyLines = TextEditingController(text: _draft.dailyLines.join('\n'));
  late final _couponCode = TextEditingController(text: _draft.coupon?.code ?? '');
  late final _couponPercent = TextEditingController(text: '${_draft.coupon?.percent ?? ''}');
  late final _couponMinOrder = TextEditingController(text: _draft.coupon?.minOrder?.toStringAsFixed(0) ?? '');
  late final _couponDays = TextEditingController(text: '${_draft.coupon?.days ?? 7}');
  late final _loyaltyGoal = TextEditingController(text: '${_draft.loyalty?.goal ?? ''}');
  late final _loyaltyReward = TextEditingController(text: _draft.loyalty?.reward ?? '');

  List<TextEditingController> get _fields => [
        _footer, _signature, _dailyLines, _couponCode, _couponPercent,
        _couponMinOrder, _couponDays, _loyaltyGoal, _loyaltyReward,
      ];

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  bool get _changed => _withTexts(_draft).toServer().toString() != widget.options.toServer().toString();

  // The typed fields are read only here, so the preview and the save always agree.
  ReceiptOptions _withTexts(ReceiptOptions options) {
    final percent = int.tryParse(_couponPercent.text) ?? 0;
    final goal = int.tryParse(_loyaltyGoal.text) ?? 0;
    return options
        .withFooter(_footer.text)
        .withExtra('signature', _signature.text.trim())
        .withExtra('daily_lines', [
          for (final line in _dailyLines.text.split('\n'))
            if (line.trim().isNotEmpty) line.trim(),
        ])
        .withExtra(
          'coupon',
          _couponCode.text.trim().isEmpty || percent <= 0
              ? null
              : ReceiptCoupon(
                  code: _couponCode.text.trim().toUpperCase(),
                  percent: percent.clamp(1, 90),
                  days: (int.tryParse(_couponDays.text) ?? 7).clamp(1, 365),
                  minOrder: double.tryParse(_couponMinOrder.text),
                ).toJson(),
        )
        .withExtra(
          'loyalty',
          goal < 2 || _loyaltyReward.text.trim().isEmpty
              ? null
              : ReceiptLoyalty(goal: goal.clamp(2, 30), reward: _loyaltyReward.text.trim()).toJson(),
        );
  }

  void _set(ReceiptOptions next) => setState(() => _draft = next);

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final preview = _withTexts(_draft);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _status(p),
                const SizedBox(height: 10),
                _detailsGroup(),
                _Group(title: 'اللغة والشكل', children: [
                  _Choice(
                    label: 'لغة الإيصال',
                    options: const {'ar': 'العربية', 'en': 'English'},
                    value: _draft.english ? 'en' : 'ar',
                    onChanged: (value) => _set(_draft.withLanguage(english: value == 'en')),
                  ),
                  _Choice(
                    label: 'رمز QR أسفل الإيصال',
                    options: const {'none': 'بدون', 'menu': 'رابط المنيو', 'payment': 'رمز الدفع'},
                    value: _draft.qr.name,
                    onChanged: (value) => _set(_draft.withExtra('qr', value)),
                  ),
                ]),
                _Group(title: 'رأس الإيصال', children: [
                  _flag('show_restaurant_logo', 'الشعار', 'إن لم يُرفع شعار تظهر الحروف الأولى من اسم المطعم'),
                  _flag('show_restaurant_name', 'اسم المطعم', null),
                  _flag('show_branch_name', 'اسم الفرع', null),
                  _flag('show_branch_address', 'عنوان الفرع', null),
                  _flag('show_vat_number', 'الرقم الضريبي', null),
                  _flag('show_cr_number', 'السجل التجاري', null),
                ]),
                _Group(title: 'تفاصيل الطلب', children: [
                  _flag('show_order_type', 'نوع الطلب', null),
                  _flag('show_table_number', 'رقم الطاولة', null),
                  _flag('show_total_guest', 'عدد الضيوف', null),
                  _flag('show_customer_name', 'اسم العميل', null),
                  _flag('show_customer_phone', 'هاتف العميل', null),
                  _flag('show_customer_address', 'عنوان التوصيل', null),
                  _flag('show_tax', 'الضريبة', null),
                  _flag('show_payment_details', 'طرق الدفع والباقي', null),
                  _flag('show_payment_status', 'ختم مدفوع / غير مدفوع', null),
                ]),
                _Group(title: 'لمسات مميزة', children: [
                  _extra('greeting', 'تحية العميل باسمه', 'حسب وقت اليوم، مع عدد زياراته', _draft.greeting),
                  _extra('savings', 'ما وفّره العميل', 'يظهر عند وجود خصم', _draft.savings),
                  _extra('best_seller', 'علامة «الأكثر طلبًا»', 'على أكثر 3 أصناف مبيعًا في آخر 30 يومًا', _draft.bestSeller),
                  _extra('pickup_stub', 'قسيمة الاستلام', 'جزء يُقص برقم الطلب للتيك أواي والتوصيل', _draft.pickupStub),
                  _Text(controller: _signature, label: 'توقيع الشيف', hint: 'مثال: مع حب، شيف كريم', onChanged: _refresh),
                  _Text(
                    controller: _dailyLines,
                    label: 'جملة اليوم (سطر لكل جملة، تتغير يوميًا)',
                    hint: 'اكتب الجمل التي تتبدل على الإيصال كل يوم',
                    lines: 4,
                    onChanged: _refresh,
                  ),
                  _Text(controller: _footer, label: 'نص أسفل الإيصال', hint: 'مثال: نسعد بزيارتكم مرة أخرى', onChanged: _refresh),
                ]),
                _Group(title: 'كوبون الزيارة القادمة', children: [
                  Row(children: [
                    Expanded(child: _Text(controller: _couponCode, label: 'الكود', hint: 'BACK15', latin: true, onChanged: _refresh)),
                    const SizedBox(width: 8),
                    Expanded(child: _Text(controller: _couponPercent, label: 'نسبة الخصم %', digits: true, onChanged: _refresh)),
                  ]),
                  Row(children: [
                    Expanded(child: _Text(controller: _couponMinOrder, label: 'أقل طلب (اختياري)', digits: true, onChanged: _refresh)),
                    const SizedBox(width: 8),
                    Expanded(child: _Text(controller: _couponDays, label: 'صالح لعدد أيام', digits: true, onChanged: _refresh)),
                  ]),
                  Text('اترك الكود فارغًا لإخفاء الكوبون. تاريخ الانتهاء يُحسب من يوم الطلب.',
                      style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                ]),
                _Group(title: 'كارت الولاء', children: [
                  Row(children: [
                    Expanded(child: _Text(controller: _loyaltyGoal, label: 'عدد الزيارات', digits: true, onChanged: _refresh)),
                    const SizedBox(width: 8),
                    Expanded(flex: 2, child: _Text(controller: _loyaltyReward, label: 'الهدية', hint: 'مشروب مجانًا', onChanged: _refresh)),
                  ]),
                  Text('يُحسب من عدد طلبات العميل برقم هاتفه. اتركه فارغًا لإخفائه.',
                      style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                ]),
                if (widget.onSave != null)
                  PrimaryButton(
                    label: 'حفظ إعدادات الإيصال',
                    enabled: _changed,
                    onTap: () => widget.onSave!(_withTexts(_draft)),
                  ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 330,
          child: SingleChildScrollView(
            child: Column(children: [
              Text('معاينة', style: T.label.copyWith(color: p.t3)),
              const SizedBox(height: 6),
              DecoratedBox(
                decoration: BoxDecoration(boxShadow: [BoxShadow(color: p.shadow.withAlpha(31), blurRadius: 18, offset: const Offset(0, 6))]),
                child: FittedBox(
                  child: ReceiptPaper(
                    width: 576,
                    art: ReceiptArtwork(order: _sampleOrder, options: preview, printedAt: DateTime.now(), restaurantName: 'مطعمك', visits: 4),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  void _refresh(String _) => setState(() {});

  Widget _status(Palette p) {
    final error = widget.syncError;
    return Row(children: [
      Expanded(
        child: Text(
          error != null
              ? 'محفوظة على هذا الجهاز. رفض السيرفر: $error'
              : 'الطابعة تطبع بما هو محفوظ هنا حتى بدون إنترنت، ويُرفع للوحة التحكم مع المزامنة.',
          style: T.tiny.copyWith(color: p.t4, fontSize: 11),
        ),
      ),
      if (widget.pending > 0 || error != null)
        StatusPill(
          label: error != null ? 'لم تُزامن' : 'بانتظار المزامنة',
          tone: error != null ? PillTone.bad : PillTone.warn,
          dot: true,
          height: 22,
          fontSize: 10.5,
        ),
    ]);
  }

  // Read from the server's copy, not the draft, so an upload or an edit shows as soon as it reloads.
  Widget _detailsGroup() {
    final saved = widget.options;
    String shown(String value) => value.trim().isEmpty ? '—' : value;
    return _Group(title: 'بيانات المطعم والفرع', children: [
      _Action(label: 'شعار المطعم', value: saved.logoUrl == null ? 'لم يُرفع' : 'مرفوع', action: 'رفع صورة', onTap: widget.onUploadLogo),
      _Action(label: 'صورة رمز الدفع', value: saved.paymentQrUrl == null ? 'لم تُرفع' : 'مرفوعة', action: 'رفع صورة', onTap: widget.onUploadPaymentQr),
      _Action(label: 'اسم الفرع', value: shown(saved.branchName)),
      _Action(label: 'عنوان الفرع', value: shown(saved.branchAddress)),
      _Action(label: 'هاتف المطعم', value: shown(saved.phone)),
      _Action(label: 'الرقم الضريبي', value: shown(saved.vatNumber)),
      _Action(label: 'السجل التجاري', value: shown(saved.crNumber), action: 'تعديل البيانات', onTap: widget.onEditDetails),
    ]);
  }

  Widget _flag(String flag, String label, String? hint) => _Toggle(
        label: label,
        hint: hint,
        on: _draft.shows(flag),
        onChanged: widget.onSave == null ? null : (on) => _set(_draft.withFlag(flag, on)),
      );

  Widget _extra(String key, String label, String hint, bool on) => _Toggle(
        label: label,
        hint: hint,
        on: on,
        onChanged: widget.onSave == null ? null : (value) => _set(_draft.withExtra(key, value)),
      );
}

final _sampleOrder = PosOrder(
  id: 0,
  orderNumber: '1043',
  status: 'paid',
  orderStatus: 'served',
  orderTypeSlug: 'pickup',
  customerName: 'نور',
  customerPhone: '01000000000',
  cashierName: 'كريم',
  createdAt: DateTime.now(),
  subTotal: Money.parse('400'),
  discount: Money.parse('40'),
  taxTotal: Money.parse('50.40'),
  total: Money.parse('410.40'),
  amountPaid: Money.parse('500'),
  items: [
    OrderLine(id: 1, name: 'ميلك شيك لوتس', quantity: 2, price: Money.parse('115'), menuItemId: -1, modifiers: const ['صوص زيادة']),
    OrderLine(id: 2, name: 'عصير مانجو', quantity: 1, price: Money.parse('95')),
    OrderLine(id: 3, name: 'موهيتو بطيخ', quantity: 1, price: Money.parse('75')),
  ],
  payments: [OrderPayment(id: 1, amount: Money.parse('500'), method: 'cash')],
);

const _imageType = XTypeGroup(label: 'صور', extensions: ['png', 'jpg', 'jpeg', 'webp']);

class _Action extends StatelessWidget {
  const _Action({required this.label, required this.value, this.action, this.onTap});

  final String label;
  final String value;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(children: [
      Text(label, style: T.small.copyWith(color: p.t1)),
      const SizedBox(width: 8),
      Expanded(
        child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.end, style: T.small.copyWith(color: p.t3)),
      ),
      if (action != null && onTap != null) ...[
        const SizedBox(width: 8),
        SoftButton(label: action!, height: 30, fontSize: 12, onTap: onTap!),
      ],
    ]);
  }
}

typedef _Details = ({BranchDetails branch, String phone});

class _DetailsDialog extends StatefulWidget {
  const _DetailsDialog({required this.options});

  final ReceiptOptions options;

  @override
  State<_DetailsDialog> createState() => _DetailsDialogState();
}

class _DetailsDialogState extends State<_DetailsDialog> {
  late final _name = TextEditingController(text: widget.options.branchName);
  late final _address = TextEditingController(text: widget.options.branchAddress);
  late final _phone = TextEditingController(text: widget.options.phone);
  late final _vat = TextEditingController(text: widget.options.vatNumber);
  late final _cr = TextEditingController(text: widget.options.crNumber);

  @override
  void dispose() {
    for (final controller in [_name, _address, _phone, _vat, _cr]) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _complete => _name.text.trim().isNotEmpty && _address.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('بيانات الفرع'),
      content: SizedBox(
        width: 380,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _Text(controller: _name, label: 'اسم الفرع', onChanged: (_) => setState(() {})),
          const SizedBox(height: 8),
          _Text(controller: _address, label: 'عنوان الفرع', onChanged: (_) => setState(() {})),
          const SizedBox(height: 8),
          _Text(controller: _phone, label: 'هاتف المطعم', digits: true, onChanged: (_) {}),
          const SizedBox(height: 8),
          _Text(controller: _vat, label: 'الرقم الضريبي', latin: true, onChanged: (_) {}),
          const SizedBox(height: 8),
          _Text(controller: _cr, label: 'السجل التجاري', latin: true, onChanged: (_) {}),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('إلغاء')),
        FilledButton(
          onPressed: _complete
              ? () => Navigator.of(context).pop((
                    branch: (
                      name: _name.text.trim(),
                      address: _address.text.trim(),
                      crNumber: _cr.text.trim(),
                      vatNumber: _vat.text.trim(),
                    ),
                    phone: _phone.text.trim(),
                  ))
              : null,
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CardBox(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: T.label.copyWith(color: p.t1)),
            const SizedBox(height: 6),
            for (final child in children) Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: child),
          ],
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.label, required this.on, this.hint, this.onChanged});

  final String label;
  final String? hint;
  final bool on;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: T.small.copyWith(color: p.t1)),
          if (hint != null) Text(hint!, style: T.tiny.copyWith(color: p.t5, fontSize: 10.5)),
        ]),
      ),
      if (onChanged == null)
        StatusPill(label: on ? 'يظهر' : 'لا يظهر', tone: on ? PillTone.good : PillTone.neutral, height: 21, fontSize: 10)
      else
        PosSwitch(value: on, onChanged: onChanged!),
    ]);
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.options, required this.value, required this.onChanged});

  final String label;
  final Map<String, String> options;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(children: [
      Expanded(child: Text(label, style: T.small.copyWith(color: p.t1))),
      for (final MapEntry(:key, value: text) in options.entries)
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 6),
          child: Tappable(
            onTap: () => onChanged(key),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: key == value ? Palette.accent : p.sunken,
                borderRadius: BorderRadius.circular(R.chip),
              ),
              child: Text(text, style: T.small.copyWith(color: key == value ? Palette.onAccent : p.t2)),
            ),
          ),
        ),
    ]);
  }
}

class _Text extends StatelessWidget {
  const _Text({
    required this.controller,
    required this.label,
    required this.onChanged,
    this.hint,
    this.lines = 1,
    this.digits = false,
    this.latin = false,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final int lines;
  final bool digits;
  final bool latin;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    if (lines > 1) {
      final p = Palette.of(context);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(label, style: T.small.copyWith(color: p.t2)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          minLines: lines,
          maxLines: lines + 4,
          onChanged: onChanged,
          style: T.small.copyWith(color: p.t1),
          decoration: InputDecoration(hintText: hint, isDense: true, border: const OutlineInputBorder()),
        ),
      ]);
    }
    return PosField(
      label: label,
      controller: controller,
      hint: hint,
      height: 48,
      latin: latin,
      keyboardType: digits ? TextInputType.number : null,
      inputFormatters: digits ? [FilteringTextInputFormatter.digitsOnly] : null,
      onChanged: onChanged,
    );
  }
}

// SUMMARY
// The receipt settings page: every switch the dashboard has, the language, the QR choice, the extra
// touches, the next-visit coupon and the loyalty card, with a live preview of the printed receipt beside
// them. Changes are saved on the device first and uploaded with the next sync. It also uploads the
// restaurant logo and the payment QR picture and edits the branch details and phone printed on receipts.
