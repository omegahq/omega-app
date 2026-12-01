import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/prefs.dart';

/// Whether the weekly schedule is unlocked (`omega_weekly_plan_purchased`).
///
/// THE SEAM FOR PAYMENT: there is no payment logic in this app. The payment
/// code you add should call `ref.read(purchaseGateProvider.notifier).unlock()`
/// after a successful purchase (and `lock()` on refund / expiry), or replace
/// this notifier with one backed by your entitlement source (e.g. a Supabase
/// table or RevenueCat). The schedule screen only reads this provider.
class PurchaseGate extends Notifier<bool> {
  static const _key = 'omega_weekly_plan_purchased';

  @override
  bool build() => ref.read(sharedPrefsProvider).getBool(_key) ?? false;

  Future<void> unlock() async {
    state = true;
    await ref.read(sharedPrefsProvider).setBool(_key, true);
  }

  Future<void> lock() async {
    state = false;
    await ref.read(sharedPrefsProvider).setBool(_key, false);
  }
}

final purchaseGateProvider =
    NotifierProvider<PurchaseGate, bool>(PurchaseGate.new);
