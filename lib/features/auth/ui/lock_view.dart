import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/arabic_date.dart';
import '../../../core/config/app_config.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../shift/ui/drawer_choice.dart';
import '../domain/models.dart';
import '../domain/lock_state.dart';

class LockView extends StatelessWidget {
  const LockView({
    super.key,
    required this.state,
    required this.onSelect,
    required this.onDeselect,
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
    required this.onSubmit,
    required this.onAmount,
    required this.onOpenShift,
    required this.onPasswordLogin,
    required this.onRefreshUsers,
    required this.onActivate,
    this.onToggleTheme,
    this.dark = false,
  });

  final LockScreenState state;
  final bool dark;
  final ValueChanged<PinUser> onSelect;
  final VoidCallback onDeselect;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final Future<bool> Function() onSubmit;
  final ValueChanged<Money> onAmount;
  final Future<bool> Function() onOpenShift;
  final Future<bool> Function({required String email, required String password}) onPasswordLogin;
  final VoidCallback onRefreshUsers;
  final VoidCallback onActivate;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final now = state.now ?? DateTime.now();
    return Scaffold(
      backgroundColor: p.bg,
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(flex: 4, child: _staffPanel(p, now)),
            const SizedBox(width: 12),
            Expanded(flex: 5, child: Panel(child: Center(child: _rightSide(context, p)))),
          ],
        ),
      ),
    );
  }

  Widget _staffPanel(Palette p, DateTime now) {
    return Panel(
      padding: const EdgeInsets.fromLTRB(36, 28, 36, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Palette.accent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.storefront_outlined,
                    size: 24, color: Palette.onAccent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Only what the server sent: no stand-in restaurant or
                    // branch name is printed when the config has none.
                    if ((state.restaurantName ?? '').isNotEmpty)
                      Text(state.restaurantName!,
                          style: T.h3.copyWith(color: p.t1, fontSize: 17)),
                    if ([state.branchName, state.deviceName]
                        .any((value) => (value ?? '').isNotEmpty)) ...[
                      const SizedBox(height: 2),
                      Text(
                        [state.branchName, state.deviceName]
                            .whereType<String>()
                            .where((value) => value.isNotEmpty)
                            .join(' · '),
                        style: T.small.copyWith(color: p.t4, fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
              if (onToggleTheme != null)
                _SquareIcon(
                  icon: dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  onTap: onToggleTheme!,
                ),
            ],
          ),
          const SizedBox(height: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Num(ArabicDate.clock(now), style: T.clock.copyWith(color: p.t1)),
              const SizedBox(height: 2),
              Text(ArabicDate.longDate(now),
                  style: T.body.copyWith(color: p.t4, fontSize: 17)),
            ],
          ),
          const SizedBox(height: 22),
          Text('اختر حسابك', style: T.h3.copyWith(color: p.t1)),
          const SizedBox(height: 12),
          Expanded(
            child: state.loading && state.users.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.users.isEmpty
                    ? (state.needsActivation
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              EmptyState(
                                message: state.error ??
                                    'الجهاز غير مفعّل. اكتب كود التفعيل أولًا.',
                              ),
                              const SizedBox(height: 12),
                              GhostButton(
                                label: 'تفعيل الجهاز',
                                icon: Icons.key_outlined,
                                onTap: onActivate,
                              ),
                            ],
                          )
                        : EmptyState(
                        message: state.error ??
                            (state.offline
                            ? 'لم يسجّل أي موظف دخوله على هذا الجهاز من قبل، لذلك لا يمكن الدخول بدون اتصال.'
                            : 'وصلت قائمة الموظفين فارغة من السيرفر. اضغط «تحديث قائمة الموظفين»، '
                                'وإذا بقيت فارغة فالجهاز يحتاج إلى إعادة تفعيل، أو الموظفون غير مرتبطين بالفرع.'),
                      ))
                    : GridView.count(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.35,
                    children: [
                      for (final user in state.users)
                        _StaffTile(
                          user: user,
                          selected: state.selected?.id == user.id,
                          onTap: () => onSelect(user),
                        ),
                    ],
                      ),
          ),
          if (state.error != null && state.users.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(state.error!,
                  style: T.small.copyWith(color: p.bad, fontSize: 12.5)),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: p.w04,
              borderRadius: BorderRadius.circular(R.field),
            ),
            child: Row(
              children: [
                ConnectionDot(online: !state.offline),
                const SizedBox(width: 12),
                Text(
                  state.offline
                      ? 'بدون اتصال · ${state.lastSyncLabel}'
                      : 'متصل · آخر مزامنة ${state.lastSyncLabel}',
                  style: T.small.copyWith(color: p.t4, fontSize: 13),
                ),
                const Spacer(),
                Image.asset('assets/icon/app.png', width: 18, height: 18),
                const SizedBox(width: 8),
                Text('iCodet POS',
                    style: T.small.copyWith(
                        color: p.t3, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(width: 10),
                Text('الإصدار ${AppConfig.appVersion}',
                    style: T.small.copyWith(color: p.t4, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rightSide(BuildContext context, Palette p) {
    if (state.awaitingShift) return _shiftWelcome(p);
    final user = state.selected;
    if (user == null) {
      return SizedBox(
        width: 340,
        child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline, size: 34, color: p.t5),
          const SizedBox(height: 12),
          Text('اختر حسابك واكتب الرقم السري',
              style: T.body.copyWith(color: p.t4)),
          const SizedBox(height: 16),
          GhostButton(
            label: 'تحديث قائمة الموظفين',
            icon: Icons.refresh,
            expand: true,
            onTap: onRefreshUsers,
          ),
        ],
        ),
      );
    }
    return SizedBox(
      width: 380,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Avatar(initial: user.initial, size: 88, radius: 30),
          const SizedBox(height: 12),
          Text(user.name, style: T.h1.copyWith(color: p.t1)),
          const SizedBox(height: 4),
          Text(
            state.attempts == 0
                ? 'أدخل الرقم السري المكوّن من 4 أرقام'
                : 'محاولة ${state.attempts} من 5',
            style: T.body.copyWith(
              color: state.attempts == 0 ? p.t4 : p.bad,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 18),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < state.pin.length ? p.t2 : p.w12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          KeyPad(
            onDigit: onDigit,
            onBackspace: onBackspace,
            onClear: onClear,
            keyHeight: 74,
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: state.loading ? 'جارٍ التحقق…' : 'دخول',
            expand: true,
            height: 56,
            enabled: state.pin.length >= 4 && !state.loading,
            onTap: () => onSubmit(),
          ),
          const SizedBox(height: 14),
          Text(
            'نسيت الرقم السري؟ اطلبه من المدير',
            style: T.small.copyWith(color: p.t4, fontSize: 13.5),
          ),
          TextButton(
            onPressed: () => _passwordDialog(context),
            child: Text('الدخول بالإيميل والباسورد',
                style: T.small.copyWith(color: p.t5, fontSize: 12.5)),
          ),
        ],
      ),
    );
  }

  Widget _shiftWelcome(Palette p) {
    return SizedBox(
      width: 460,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: p.good.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(Icons.check_rounded, size: 30, color: p.good),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('أهلًا ${state.selected?.name ?? ''}',
                        style: T.h1.copyWith(color: p.t1)),
                    const SizedBox(height: 2),
                    Text('افتح الوردية للبدء في استقبال الطلبات',
                        style: T.small.copyWith(color: p.t4, fontSize: 14.5)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          CardBox(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DrawerChoice(),
                Text('رصيد بداية الدرج', style: T.label.copyWith(color: p.t4)),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Num(state.openingAmount.format(grouping: false),
                        style: T.moneyBig.copyWith(fontSize: 48, color: p.t1)),
                    const SizedBox(width: 8),
                    Text('ج.م', style: T.body.copyWith(color: p.t4)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final amount in const [50000, 100000, 150000, 200000])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: SoftButton(
                            label: Money(amount).format(grouping: false),
                            height: 48,
                            active: state.openingAmount.minor == amount,
                            onTap: () => onAmount(Money(amount)),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(height: 1, color: p.w08),
                const SizedBox(height: 12),
                Text(
                  'يظهر سجل الوردية السابقة هنا بعد وصوله من السيرفر.',
                  style: T.small.copyWith(color: p.t4, height: 1.7),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 120,
                child: GhostButton(label: 'رجوع', height: 64, onTap: onDeselect),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryButton(
                  label: 'بدء الوردية',
                  icon: Icons.arrow_back,
                  height: 64,
                  expand: true,
                  onTap: () => onOpenShift(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _passwordDialog(BuildContext context) async {
    final email = TextEditingController();
    final password = TextEditingController();
    final p = Palette.of(context);
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: SizedBox(
          width: 440,
          child: Panel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('الدخول الأول', style: T.h2.copyWith(color: p.t1)),
                const SizedBox(height: 6),
                Text('استخدم إيميلك وباسورد لوحة التحكم.',
                    style: T.small.copyWith(color: p.t4)),
                const SizedBox(height: 18),
                PosField(label: 'الإيميل', controller: email, keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 14),
                PosField(label: 'الباسورد', controller: password, obscure: true, latin: true),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'دخول',
                  expand: true,
                  onTap: () async {
                    final ok = await onPasswordLogin(
                      email: email.text.trim(),
                      password: password.text,
                    );
                    if (ok && context.mounted) Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StaffTile extends StatelessWidget {
  const _StaffTile({required this.user, required this.selected, required this.onTap});

  final PinUser user;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          color: selected ? Palette.accent.withValues(alpha: 0.07) : p.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? Palette.accent : p.w06,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Avatar(initial: user.initial, size: 52, radius: 18),
            const SizedBox(height: 8),
            Text(user.name, style: T.label.copyWith(color: p.t1, fontSize: 15)),
            if (user.role != null)
              Text(user.role!, style: T.tiny.copyWith(color: p.t4)),
          ],
        ),
      ),
    );
  }
}

class _SquareIcon extends StatelessWidget {
  const _SquareIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: p.w05,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, size: 22, color: p.t2),
      ),
    );
  }
}
