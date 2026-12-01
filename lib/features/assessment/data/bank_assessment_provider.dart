import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../exercise/data/questions_repository.dart';
import '../../exercise/domain/bank_question.dart';

/// Active, servable rows of one assessment kind (e.g. 'assessment-memory').
/// Empty when the table is missing, the app is offline or in local mode, in
/// which case the caller shows the built-in content.
final assessmentBankProvider = FutureProvider.autoDispose
    .family<List<BankQuestion>, String>((ref, kind) async {
  final payloads = await ref.read(questionsRepositoryProvider).active(kind);
  return [
    for (final p in payloads) BankQuestion.fromRow({'kind': kind, 'payload': p}),
  ];
});
