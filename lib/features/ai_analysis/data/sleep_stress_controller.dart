import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/state/prefs.dart';
import '../domain/sleep_stress.dart';
import 'ai_analysis_repository.dart';

/// Once-per-calendar-day gating for the home-screen survey prompt, stored in
/// SharedPreferences as a yyyy-MM-dd stamp of the last day it was shown. A
/// device clock change can make it re-ask or skip a day; fine for a nudge.
class SleepStressPromptGate {
  static const key = 'sleep_stress_prompt_date';

  static String stamp(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-'
      '${t.month.toString().padLeft(2, '0')}-'
      '${t.day.toString().padLeft(2, '0')}';

  static bool due(SharedPreferences p, DateTime now) =>
      p.getString(key) != stamp(now);

  static Future<void> markShown(SharedPreferences p, DateTime now) =>
      p.setString(key, stamp(now));
}

/// Latest sleep & stress state: the cached report, a submit in flight and
/// the last failure. The report is cached so it survives app restarts.
class SleepStressState {
  const SleepStressState(
      {this.report, this.date, this.busy = false, this.failed = false});

  final SleepStressReport? report;

  /// yyyy-MM-dd the report was produced.
  final String? date;
  final bool busy, failed;

  SleepStressState copy(
          {SleepStressReport? report,
          String? date,
          bool? busy,
          bool? failed}) =>
      SleepStressState(
        report: report ?? this.report,
        date: date ?? this.date,
        busy: busy ?? this.busy,
        failed: failed ?? this.failed,
      );
}

class SleepStressController extends Notifier<SleepStressState> {
  static const _reportKey = 'sleep_stress_report_v1';

  @override
  SleepStressState build() {
    final raw = ref.read(sharedPrefsProvider).getString(_reportKey);
    if (raw == null) return const SleepStressState();
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return SleepStressState(
        report: SleepStressReport.fromJson(
            Map<String, dynamic>.from(j['report'] as Map)),
        date: j['date'] as String?,
      );
    } catch (_) {
      return const SleepStressState();
    }
  }

  /// Submits the survey through the ai-analysis Edge Function. On failure
  /// [SleepStressState.failed] is set and the cached report is kept.
  Future<void> submit(SleepStressSurvey survey) async {
    state = state.copy(busy: true, failed: false);
    final r = await ref
        .read(aiAnalysisRepositoryProvider)
        .analyzeSleepStress(survey);
    if (r == null) {
      state = state.copy(busy: false, failed: true);
      return;
    }
    final date = SleepStressPromptGate.stamp(DateTime.now());
    state = SleepStressState(report: r, date: date);
    await ref.read(sharedPrefsProvider).setString(
        _reportKey, jsonEncode({'date': date, 'report': r.toJson()}));
  }
}

final sleepStressProvider =
    NotifierProvider<SleepStressController, SleepStressState>(
        SleepStressController.new);
