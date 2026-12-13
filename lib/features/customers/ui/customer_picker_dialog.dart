import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../data/customer_lookup.dart';
import '../domain/models.dart';
import 'new_customer_dialog.dart';

typedef CustomerChoice = ({Customer? customer});

// Null when closed without a choice; a choice with no customer removes the one on the order.
Future<CustomerChoice?> pickCustomer(BuildContext context, {Customer? current}) => showDialog<CustomerChoice>(
      context: context,
      builder: (_) => _CustomerPickerDialog(current: current),
    );

class _CustomerPickerDialog extends ConsumerStatefulWidget {
  const _CustomerPickerDialog({this.current});

  final Customer? current;

  @override
  ConsumerState<_CustomerPickerDialog> createState() => _CustomerPickerDialogState();
}

class _CustomerPickerDialogState extends ConsumerState<_CustomerPickerDialog> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<Customer> _found = const [];
  bool _loading = true;
  String? _error;
  int _searchId = 0;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQuery(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(value));
  }

  Future<void> _search(String query) async {
    final id = ++_searchId;
    setState(() => _loading = true);
    final services = ref.read(servicesProvider);
    try {
      final found = await searchCustomers(services.api, KvCache(services.db), query);
      // A slower earlier search must not replace the answer to what is typed now.
      if (!mounted || id != _searchId) return;
      setState(() {
        _found = found;
        _error = null;
      });
    } on ApiException catch (error) {
      if (mounted && id == _searchId) setState(() => _error = cashierMessage(error));
    } finally {
      if (mounted && id == _searchId) setState(() => _loading = false);
    }
  }

  Future<void> _addNew() async {
    final typed = _query.text.trim();
    final isPhone = RegExp(r'^\+?\d+$').hasMatch(typed);
    final saved = await askNewCustomer(context, phone: isPhone ? typed : '');
    if (saved != null && mounted) Navigator.of(context).pop((customer: saved));
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final current = widget.current;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: p.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.card)),
        child: Container(
          width: 520,
          height: 560,
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('عميل الطلب', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 14),
              SearchBox(
                hint: 'ابحث بالاسم أو رقم الهاتف',
                controller: _query,
                autofocus: true,
                onChanged: _onQuery,
              ),
              const SizedBox(height: 12),
              Expanded(child: _results(p)),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: T.small.copyWith(color: p.bad)),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  if (current != null) ...[
                    Expanded(
                      child: SoftButton(
                        label: 'بدون عميل',
                        height: 44,
                        onTap: () => Navigator.of(context).pop((customer: null)),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: PrimaryButton(label: 'عميل جديد', height: 44, onTap: _addNew),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _results(Palette p) {
    if (_loading && _found.isEmpty) return const Center(child: CircularProgressIndicator());
    if (_found.isEmpty) {
      return const EmptyState(message: 'لا يوجد عميل بهذا الاسم أو الرقم.', icon: Icons.person_search_outlined);
    }
    return ListView.separated(
      itemCount: _found.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final customer = _found[index];
        final chosen = customer.id == widget.current?.id;
        return Tappable(
          onTap: () => Navigator.of(context).pop((customer: customer)),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: chosen ? Palette.accent.withValues(alpha: 0.10) : p.w04,
              borderRadius: BorderRadius.circular(R.field),
              border: Border.all(color: chosen ? Palette.accent : p.w06),
            ),
            child: Row(
              children: [
                Avatar(initial: customer.name.isEmpty ? '؟' : customer.name.characters.first, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(customer.name, style: T.body.copyWith(color: p.t1), overflow: TextOverflow.ellipsis),
                      Text(customer.phone, style: T.small.copyWith(color: p.t3), textDirection: TextDirection.ltr),
                    ],
                  ),
                ),
                if (customer.ordersCount > 0) Text('${customer.ordersCount} طلب', style: T.small.copyWith(color: p.t3)),
              ],
            ),
          ),
        );
      },
    );
  }
}

// SUMMARY
// Customer picker opened from the sale screen. Searches customers by name or phone as the cashier
// types, online or from the saved list offline, adds a new customer without leaving the order,
// and can take the customer off the order.
