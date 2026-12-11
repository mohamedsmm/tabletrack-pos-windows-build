import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/json.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../customers/domain/models.dart';
import '../../delivery/data/delivery_repository.dart';
import '../../delivery/domain/models.dart';
import '../domain/sale_state.dart';

typedef DeliveryDetails = ({Customer customer, String address, DeliveryExecutive driver, Money fee});

Future<DeliveryDetails?> askDeliveryDetails(BuildContext context, SaleState state) => showDialog<DeliveryDetails>(
      context: context,
      builder: (_) => _DeliveryDialog(state: state),
    );

class _DeliveryDialog extends ConsumerStatefulWidget {
  const _DeliveryDialog({required this.state});

  final SaleState state;

  @override
  ConsumerState<_DeliveryDialog> createState() => _DeliveryDialogState();
}

class _DeliveryDialogState extends ConsumerState<_DeliveryDialog> {
  late final _phone = TextEditingController(text: widget.state.customer?.phone ?? '');
  late final _name = TextEditingController(text: widget.state.customer?.name ?? '');
  late final _address = TextEditingController(text: widget.state.deliveryAddress ?? '');
  late final _fee = TextEditingController(
    text: widget.state.deliveryFee.isZero ? '' : widget.state.deliveryFee.toApi(),
  );
  late int? _driverId = widget.state.driver?.id;
  List<DeliveryExecutive> _drivers = const [];
  DeliverySettings? _settings;
  bool _searching = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDrivers();
    _loadSettings();
  }

  @override
  void dispose() {
    for (final controller in [_phone, _name, _address, _fee]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDrivers() async {
    final services = ref.read(servicesProvider);
    try {
      final drivers = await DeliveryRepository(services.api, KvCache(services.db)).executives();
      if (mounted) setState(() => _drivers = drivers.where((driver) => driver.status != 'inactive').toList());
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = cashierMessage(error));
    }
  }

  // A fee already typed for this order is kept; otherwise the branch's fixed fee is filled in.
  Future<void> _loadSettings() async {
    final services = ref.read(servicesProvider);
    try {
      final settings = await DeliveryRepository(services.api, KvCache(services.db)).settings();
      if (!mounted || settings == null) return;
      setState(() => _settings = settings);
      if (_fee.text.trim().isEmpty) {
        final fee = settings.suggestedFee(widget.state.totals.subtotal);
        if (!fee.isZero) _fee.text = fee.toApi();
      }
    } on ApiException {
      // Without the branch settings the cashier types the fee.
    }
  }

  // A known phone fills the name and the saved address, so a returning customer is not typed twice.
  Future<void> _findCustomer() async {
    final phone = _phone.text.trim();
    if (phone.length < 4) return;
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final services = ref.read(servicesProvider);
      // Offline the phone is matched against the customer list the till last saw.
      final data = await services.api.get('/pos/customers', query: {'search': phone}).catchError(
            (Object error) async => await KvCache(services.db).read('customers:') ?? (throw error),
            test: (error) => error is ApiException && error.isOffline,
          );
      final found = asMapList(data).map(Customer.fromJson).where((customer) => customer.phone.endsWith(phone) || phone.endsWith(customer.phone));
      if (!mounted) return;
      if (found.isEmpty) {
        setState(() => _error = 'لا يوجد عميل بهذا الرقم، أدخل اسمه وعنوانه.');
        return;
      }
      final customer = found.first;
      _name.text = customer.name;
      if (customer.addresses.isNotEmpty && _address.text.trim().isEmpty) {
        final address = customer.addresses.firstWhere((item) => item.isDefault, orElse: () => customer.addresses.first);
        _address.text = address.address;
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = cashierMessage(error));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  bool get _ready =>
      _phone.text.trim().isNotEmpty && _name.text.trim().isNotEmpty && _address.text.trim().isNotEmpty && _driverId != null;

  void _confirm() {
    final driver = _drivers.firstWhere((item) => item.id == _driverId);
    Navigator.of(context).pop((
      customer: Customer(id: 0, name: _name.text.trim(), phone: _phone.text.trim()),
      address: _address.text.trim(),
      driver: driver,
      fee: Money.tryParse(_fee.text.trim()) ?? Money.zero,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: p.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.card)),
        child: Container(
          width: 480,
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('بيانات التوصيل', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: PosField(
                      label: 'رقم هاتف العميل',
                      controller: _phone,
                      latin: true,
                      keyboardType: TextInputType.phone,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 100,
                    child: SoftButton(
                      label: _searching ? 'جارٍ البحث…' : 'بحث',
                      height: 56,
                      onTap: _searching ? null : _findCustomer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              PosField(label: 'اسم العميل', controller: _name, onChanged: (_) => setState(() {})),
              const SizedBox(height: 10),
              PosField(label: 'عنوان التوصيل', controller: _address, onChanged: (_) => setState(() {})),
              const SizedBox(height: 10),
              PosField(
                label: 'رسوم التوصيل',
                controller: _fee,
                latin: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
              ),
              if (_settings != null) ..._feeHelp(p, _settings!),
              const SizedBox(height: 14),
              Text('عامل التوصيل', style: T.small.copyWith(color: p.t3)),
              const SizedBox(height: 8),
              if (_drivers.isEmpty)
                Text('لا يوجد عمال توصيل متاحون. أضفهم من لوحة التحكم.', style: T.small.copyWith(color: p.t4))
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final driver in _drivers)
                      SoftButton(
                        label: '${driver.name} · ${driver.statusLabel}',
                        height: 40,
                        active: driver.id == _driverId,
                        onTap: () => setState(() => _driverId = driver.id),
                      ),
                  ],
                ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: T.small.copyWith(color: p.bad)),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: SoftButton(label: 'رجوع', height: 44, onTap: () => Navigator.of(context).pop()),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PrimaryButton(label: 'تأكيد', height: 44, onTap: _ready ? _confirm : null),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _feeHelp(Palette p, DeliverySettings settings) {
    final unit = settings.unit == 'mi' ? 'ميل' : 'كم';
    final freeOver = settings.freeOver;
    return [
      if (freeOver != null && !freeOver.isZero) ...[
        const SizedBox(height: 6),
        Text('التوصيل مجاني للطلبات من ${freeOver.toApi()} ج.م', style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
      ],
      if (settings.feeType == 'per_distance' && !settings.perDistanceRate.isZero) ...[
        const SizedBox(height: 6),
        Text('السعر ${settings.perDistanceRate.toApi()} ج.م لكل $unit', style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
      ],
      if (settings.tiers.isNotEmpty) ...[
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final tier in settings.tiers)
              SoftButton(
                label: '${tier.from}–${tier.to} $unit · ${tier.fee.toApi()}',
                height: 34,
                fontSize: 12,
                active: _fee.text.trim() == tier.fee.toApi(),
                onTap: () => setState(() => _fee.text = tier.fee.toApi()),
              ),
          ],
        ),
      ],
    ];
  }
}

// SUMMARY
// Delivery details dialog for the sale screen. Takes the customer's phone, name and delivery address
// (filled from a known customer on search), the delivery fee (filled from the branch's fixed fee, with
// its distance tiers to pick from) and the delivery driver, and returns them together.
