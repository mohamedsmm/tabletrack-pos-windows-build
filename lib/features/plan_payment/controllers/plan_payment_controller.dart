import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../data/geidea_client.dart';
import '../data/plan_payment_repository.dart';
import '../domain/plan_payment_models.dart';

enum PayStage { choosing, checking, bank, charging, done, failed }

class PlanPaymentState {
  const PlanPaymentState({
    this.stage = PayStage.choosing,
    this.plans,
    this.planId,
    this.annual = false,
    this.error,
    this.challenge,
  });

  final PayStage stage;
  final List<PayablePlan>? plans;
  final int? planId;
  final bool annual;
  final String? error;
  final BankChallenge? challenge;

  PayablePlan? get plan => plans?.where((plan) => plan.id == planId).firstOrNull;
  double? get amount => plan?.priceFor(annual: annual);

  PlanPaymentState copyWith({
    PayStage? stage,
    List<PayablePlan>? plans,
    int? planId,
    bool? annual,
    String? error,
    BankChallenge? challenge,
  }) =>
      PlanPaymentState(
        stage: stage ?? this.stage,
        plans: plans ?? this.plans,
        planId: planId ?? this.planId,
        annual: annual ?? this.annual,
        error: error,
        challenge: challenge ?? this.challenge,
      );
}

final planPaymentProvider = NotifierProvider.autoDispose<PlanPaymentController, PlanPaymentState>(PlanPaymentController.new);

class PlanPaymentController extends Notifier<PlanPaymentState> {
  late final PlanPaymentRepository _repository = PlanPaymentRepository(ref.read(servicesProvider).api);
  GeideaClient? _client;
  CardSession? _session;
  CardDetails? _card;

  @override
  PlanPaymentState build() {
    _load();
    return const PlanPaymentState();
  }

  Future<void> _load() async {
    try {
      final plans = await _repository.plans();
      final preferred = plans.where((plan) => plan.isCurrent).firstOrNull ?? plans.firstOrNull;
      state = state.copyWith(plans: plans, planId: preferred?.id, annual: preferred?.monthly == null);
    } catch (error) {
      state = state.copyWith(plans: const [], error: _reason(error));
    }
  }

  void select(int planId) => state = state.copyWith(planId: planId);

  void setAnnual(bool annual) => state = state.copyWith(annual: annual);

  Future<void> pay({
    required String number,
    required String expiry,
    required String cvv,
    required String holder,
    required String language,
  }) async {
    final plan = state.plan;
    if (plan == null || state.amount == null) {
      state = state.copyWith(error: 'اختر الباقة أولًا.');
      return;
    }
    final card = _readCard(number, expiry, cvv, holder);
    if (card == null) return;

    _card = card;
    state = state.copyWith(stage: PayStage.checking);
    try {
      _session = await _repository.openCard(planId: plan.id, annual: state.annual, language: language);
      _client = GeideaClient(_session!);
      final challenge = await _client!.authenticate(card, language);
      state = state.copyWith(stage: PayStage.bank, challenge: challenge);
    } catch (error) {
      _fail(error);
    }
  }

  Future<void> bankReturned() async {
    if (state.stage != PayStage.bank) return;
    state = state.copyWith(stage: PayStage.charging);
    try {
      final orderId = await _client!.pay(_card!, state.challenge!);
      await _repository.confirm(_session!.paymentId, orderId);
      _forgetCard();
      state = state.copyWith(stage: PayStage.done);
    } catch (error) {
      _fail(error);
    }
  }

  void startOver() {
    _forgetCard();
    state = PlanPaymentState(plans: state.plans, planId: state.planId, annual: state.annual);
  }

  void _fail(Object error) {
    _forgetCard();
    state = state.copyWith(stage: PayStage.failed, error: _reason(error));
  }

  void _forgetCard() {
    _card = null;
    _client = null;
  }

  CardDetails? _readCard(String number, String expiry, String cvv, String holder) {
    final digits = number.replaceAll(RegExp(r'\D'), '');
    final parts = expiry.split('/');
    final month = parts.length == 2 ? int.tryParse(parts[0].trim()) : null;
    final year = parts.length == 2 ? int.tryParse(parts[1].trim()) : null;
    final now = DateTime.now();
    final problem = switch (true) {
      _ when digits.length < 13 || digits.length > 19 || !_luhn(digits) => 'رقم البطاقة غير صحيح.',
      _ when month == null || year == null || month < 1 || month > 12 => 'اكتب تاريخ الانتهاء بالشكل MM/YY.',
      _ when DateTime(2000 + year, month + 1).isBefore(DateTime(now.year, now.month + 1)) => 'البطاقة منتهية.',
      _ when !RegExp(r'^\d{3,4}$').hasMatch(cvv.trim()) => 'رمز الأمان من 3 أو 4 أرقام.',
      _ when holder.trim().length < 2 => 'اكتب الاسم كما هو مطبوع على البطاقة.',
      _ => null,
    };
    if (problem != null) {
      state = state.copyWith(error: problem);
      return null;
    }
    return CardDetails(number: digits, month: month!, year: year!, cvv: cvv.trim(), holder: holder.trim());
  }

  bool _luhn(String digits) {
    var sum = 0;
    for (var i = 0; i < digits.length; i++) {
      var digit = int.parse(digits[digits.length - 1 - i]);
      if (i.isOdd) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
    }
    return sum % 10 == 0;
  }

  String _reason(Object error) {
    if (error is GeideaFailure) {
      return error.message == null ? 'تعذر الاتصال بالبنك. حاول مرة أخرى.' : 'رفض البنك العملية: ${error.message}';
    }
    if (error is ApiException) {
      return switch (error.statusCode == 403 ? 'forbidden' : error.message) {
        'forbidden' => 'الدفع متاح لصاحب المطعم فقط.',
        'plan_not_in_egp' => 'هذه الباقة ليست بالجنيه المصري، ولا يمكن دفعها بالبطاقة.',
        'gateway_not_configured' => 'الدفع بالبطاقة غير مفعّل حاليًا.',
        'payment_not_completed' => 'لم يكتمل الدفع. إذا خُصم مبلغ فستُفعَّل الباقة تلقائيًا خلال دقائق.',
        _ => error.displayMessage,
      };
    }
    return 'حدث خطأ غير متوقع. حاول مرة أخرى.';
  }
}

// SUMMARY
// Runs one plan payment by card: loads the plans that can be paid, keeps the chosen plan and period,
// checks the typed card, opens the session on our server, takes the holder through the bank's check,
// charges the card and has the server confirm it, and turns every failure into a plain message.
