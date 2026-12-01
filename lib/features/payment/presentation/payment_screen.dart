import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/top_bar.dart';
import '../../ai_analysis/presentation/widgets/flow_bits.dart';
import '../../schedule/data/purchase_gate.dart';

/// Port of payment.html: order summary, method picker, card form, pay flow.
///
/// UI ONLY, per the user's instruction ("payment UI, I add the logic"). The
/// pay button simulates processing exactly like the prototype (delay, then
/// the success overlay) and unlocks the schedule through
/// [purchaseGateProvider], which is the documented seam: replace the
/// `_processPayment` body with the real payment call and keep the rest.
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  String _method = 'card'; // card | apple | paypal
  final _cardNumber = TextEditingController();
  final _cardName = TextEditingController();
  final _expiry = TextEditingController();
  final _cvc = TextEditingController();
  bool _invalid = false;
  bool _processing = false;
  bool _success = false;

  @override
  void dispose() {
    _cardNumber.dispose();
    _cardName.dispose();
    _expiry.dispose();
    _cvc.dispose();
    super.dispose();
  }

  bool get _valid {
    if (_method != 'card') return true;
    return _cardNumber.text.replaceAll(' ', '').length >= 16 &&
        _cardName.text.trim().length >= 2 &&
        _expiry.text.trim().length >= 5 &&
        _cvc.text.trim().length >= 3;
  }

  Future<void> _pay() async {
    if (!_valid) {
      setState(() => _invalid = true);
      return;
    }
    setState(() {
      _invalid = false;
      _processing = true;
    });
    // SIMULATED PAYMENT (prototype behavior, 1.8s): replace this delay with
    // the real payment call. On success keep the two lines below.
    await Future.delayed(const Duration(milliseconds: 1800));
    await ref.read(purchaseGateProvider.notifier).unlock();
    if (!mounted) return;
    setState(() {
      _processing = false;
      _success = true;
    });
    await Future.delayed(const Duration(milliseconds: 2500));
    if (mounted) context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;

    return Scaffold(
      backgroundColor: OmegaPalette.bg,
      body: SafeArea(
        child: Stack(children: [
          Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
              child: Row(children: [
                OmegaBackButton(onTap: () => context.pop()),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
                children: [
                  FadeUp(
                    child: Column(children: [
                      Text(l.payHeaderTitle,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 6),
                      Text(l.payHeaderDesc,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: OmegaPalette.slate)),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  // Order summary
                  FadeUp(
                    delayMs: 80,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: OmegaPalette.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: OmegaPalette.border),
                      ),
                      child: Column(children: [
                        _summaryRow(context, l.paySummaryProductLabel,
                            l.paySummaryProductValue),
                        const SizedBox(height: 8),
                        _summaryRow(context, l.paySummaryTypeLabel,
                            l.paySummaryTypeValue),
                        const Divider(
                            height: 18, color: OmegaPalette.border),
                        _summaryRow(context, l.paySummaryTotalLabel, '\$4.99',
                            total: true),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FlowSectionHead(l.payMethodsLabel, delayMs: 140),
                  const SizedBox(height: 10),
                  FadeUp(
                    delayMs: 160,
                    child: Column(children: [
                      _methodCard(context, l, 'card', Icons.credit_card_rounded,
                          l.payMethodCardName, l.payMethodCardDesc),
                      const SizedBox(height: 8),
                      _methodCard(context, l, 'apple', Icons.apple_rounded,
                          l.payMethodAppleName, l.payMethodAppleDesc),
                      const SizedBox(height: 8),
                      _methodCard(context, l, 'paypal', Icons.paypal_rounded,
                          l.payMethodPaypalName, l.payMethodPaypalDesc),
                    ]),
                  ),
                  if (_method == 'card') ...[
                    const SizedBox(height: 16),
                    FadeUp(
                      delayMs: 200,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: OmegaPalette.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: _invalid
                                  ? OmegaPalette.error
                                  : OmegaPalette.border),
                        ),
                        child: Column(children: [
                          _input(l.payLabelCardNumber, _cardNumber,
                              hint: '1234 5678 9012 3456',
                              numeric: true,
                              onChanged: _formatCardNumber),
                          const SizedBox(height: 12),
                          _input(l.payLabelCardName, _cardName,
                              hint: 'Lamiaa Elsheikh'),
                          const SizedBox(height: 12),
                          Row(children: [
                            Expanded(
                              child: _input(l.payLabelExpiry, _expiry,
                                  hint: 'MM/YY',
                                  numeric: true,
                                  onChanged: _formatExpiry),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _input(l.payLabelCvc, _cvc,
                                  hint: '123',
                                  numeric: true,
                                  maxLength: 4),
                            ),
                          ]),
                        ]),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  FadeUp(
                    delayMs: 240,
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.lock_outline_rounded,
                              size: 13, color: OmegaPalette.slate),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(l.paySecurityText,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: OmegaPalette.slate)),
                          ),
                        ]),
                  ),
                  const SizedBox(height: 16),
                  FlowButton(
                    label: _processing ? '...' : l.payPayLabel,
                    delayMs: 280,
                    onPressed: _processing ? () {} : _pay,
                  ),
                  const SizedBox(height: 8),
                  FadeUp(
                    delayMs: 300,
                    child: Row(children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.go(Routes.home),
                          child: Text(l.payCancelLabel),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextButton(
                          onPressed: () => context.go(Routes.home),
                          child: Text(l.paySkipLabel,
                              style: const TextStyle(
                                  color: OmegaPalette.slate)),
                        ),
                      ),
                    ]),
                  ),
                ],
              ),
            ),
          ]),
          // Success overlay
          if (_success)
            Container(
              color: OmegaPalette.bg.withValues(alpha: 0.97),
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      gradient: t.brandGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_rounded,
                        color: Colors.white, size: 44),
                  ),
                  const SizedBox(height: 18),
                  Text(l.paySuccessTitle,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(l.paySuccessDesc,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: OmegaPalette.slate)),
                  ),
                ]),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _summaryRow(BuildContext context, String label, String value,
      {bool total = false}) {
    return Row(children: [
      Text(label,
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(color: OmegaPalette.slate)),
      const Spacer(),
      Text(value,
          style: (total
                  ? Theme.of(context).textTheme.titleMedium
                  : Theme.of(context).textTheme.titleSmall)
              ?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: total ? OmegaPalette.primary : OmegaPalette.navy)),
    ]);
  }

  Widget _methodCard(BuildContext context, AppLocalizations l, String key,
      IconData icon, String name, String desc) {
    final selected = _method == key;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() {
        _method = key;
        _invalid = false;
      }),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: OmegaPalette.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color:
                  selected ? OmegaPalette.primary : OmegaPalette.border,
              width: selected ? 2 : 1),
        ),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: OmegaPalette.bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: OmegaPalette.border),
            ),
            child: Icon(icon,
                size: 20,
                color: selected ? OmegaPalette.primary : OmegaPalette.slate),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              Text(desc,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: OmegaPalette.slate)),
            ]),
          ),
          Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: selected ? OmegaPalette.primary : OmegaPalette.slate),
        ]),
      ),
    );
  }

  Widget _input(String label, TextEditingController c,
      {String? hint,
      bool numeric = false,
      int? maxLength,
      void Function(String)? onChanged}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      TextField(
        controller: c,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        maxLength: maxLength,
        onChanged: (v) {
          onChanged?.call(v);
          if (_invalid) setState(() => _invalid = false);
        },
        decoration: InputDecoration(hintText: hint, counterText: ''),
      ),
    ]);
  }

  /// 4-4-4-4 grouping, 16 digits max (prototype cardNumber handler).
  void _formatCardNumber(String v) {
    var digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 16) digits = digits.substring(0, 16);
    final formatted = [
      for (var i = 0; i < digits.length; i += 4)
        digits.substring(i, i + 4 > digits.length ? digits.length : i + 4),
    ].join(' ');
    if (formatted != v) {
      _cardNumber.value = TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length));
    }
  }

  /// MM/YY (prototype expiry handler).
  void _formatExpiry(String v) {
    var digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 4) digits = digits.substring(0, 4);
    final formatted = digits.length >= 3
        ? '${digits.substring(0, 2)}/${digits.substring(2)}'
        : digits;
    if (formatted != v) {
      _expiry.value = TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length));
    }
  }
}
