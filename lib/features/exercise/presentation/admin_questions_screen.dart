import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/top_bar.dart';
import '../../ai_analysis/presentation/widgets/flow_bits.dart';
import '../../profile/data/profile_controller.dart';
import '../data/admin_questions_controller.dart';
import '../domain/reasoning_question.dart';

/// Admin-only question bank editor (kind reasoning-logic). Rows are written
/// to the `questions` table; RLS allows writes only for is_admin(). The app
/// reads active rows and falls back to the built-in pool, so an edit lands in
/// the next game session.
class AdminQuestionsScreen extends ConsumerWidget {
  const AdminQuestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final isAdmin = ref.watch(profileProvider).isAdmin;
    final rows = ref.watch(adminQuestionsProvider);

    return Scaffold(
      backgroundColor: OmegaPalette.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
            child: Row(children: [
              OmegaBackButton(onTap: () => context.pop()),
            ]),
          ),
          Expanded(
            child: !isAdmin
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(l.aqNotAdmin,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: OmegaPalette.slate)),
                    ),
                  )
                : rows.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, __) => _list(context, ref, l, const []),
                    data: (list) => _list(context, ref, l, list),
                  ),
          ),
        ]),
      ),
    );
  }

  Widget _list(BuildContext context, WidgetRef ref, AppLocalizations l,
      List<ReasoningQuestion> rows) {
    final active = rows.where((r) => r.active).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        FadeUp(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.aqTitle,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(l.aqSub(active, rows.length),
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: OmegaPalette.slate)),
          ]),
        ),
        const SizedBox(height: 14),
        FlowButton(
          label: l.aqAdd,
          delayMs: 60,
          onPressed: () => _edit(context, ref, null),
        ),
        const SizedBox(height: 16),
        if (rows.isEmpty)
          FadeUp(
            delayMs: 100,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: OmegaPalette.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: OmegaPalette.border),
              ),
              child: Text(l.aqEmpty,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: OmegaPalette.slate)),
            ),
          )
        else
          for (var i = 0; i < rows.length; i++)
            FadeUp(
              delayMs: 100 + i * 30,
              child: _rowCard(context, ref, l, rows[i]),
            ),
      ],
    );
  }

  Widget _rowCard(BuildContext context, WidgetRef ref, AppLocalizations l,
      ReasoningQuestion q) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: OmegaPalette.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: OmegaPalette.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(
              q.text.isEmpty ? l.aqUntitled : q.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: (q.active ? OmegaPalette.success : OmegaPalette.slate)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(q.active ? l.aqActive : l.aqInactive,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: q.active
                        ? OmegaPalette.success
                        : OmegaPalette.slate,
                    fontWeight: FontWeight.w800)),
          ),
        ]),
        const SizedBox(height: 6),
        Text(
          q.options.asMap().entries
              .map((e) =>
                  '${e.key == q.answer ? '✓' : '·'} ${e.value.isEmpty ? '—' : e.value}')
              .join('   '),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(color: OmegaPalette.slate),
        ),
        const SizedBox(height: 8),
        Row(children: [
          TextButton(
            onPressed: () => _edit(context, ref, q),
            child: Text(l.aqEdit),
          ),
          TextButton(
            onPressed: () =>
                ref.read(adminQuestionActionsProvider).toggleActive(q),
            child: Text(q.active ? l.aqDeactivate : l.aqActivate),
          ),
          const Spacer(),
          IconButton(
            tooltip: l.aqDelete,
            onPressed: () => _confirmDelete(context, ref, l, q),
            icon: const Icon(Icons.delete_outline,
                size: 18, color: OmegaPalette.error),
          ),
        ]),
      ]),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref,
      AppLocalizations l, ReasoningQuestion q) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.aqDelete),
        content: Text(l.aqDeleteConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.aqCancel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.aqDelete)),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(adminQuestionActionsProvider).delete(q);
    }
  }

  Future<void> _edit(
      BuildContext context, WidgetRef ref, ReasoningQuestion? existing) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: OmegaPalette.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _QuestionEditor(existing: existing),
    );
  }
}

class _QuestionEditor extends ConsumerStatefulWidget {
  const _QuestionEditor({this.existing});
  final ReasoningQuestion? existing;

  @override
  ConsumerState<_QuestionEditor> createState() => _QuestionEditorState();
}

class _QuestionEditorState extends ConsumerState<_QuestionEditor> {
  late final _text = TextEditingController(text: widget.existing?.text ?? '');
  late final _textAr =
      TextEditingController(text: widget.existing?.textAr ?? '');
  late final _options = [
    for (final o in widget.existing?.options ?? const ['', '', '', ''])
      TextEditingController(text: o),
  ];
  late final _optionsAr = [
    for (final o in widget.existing?.optionsAr ?? const ['', '', '', ''])
      TextEditingController(text: o),
  ];
  late int _answer = widget.existing?.answer ?? 0;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    _textAr.dispose();
    for (final c in _options) {
      c.dispose();
    }
    for (final c in _optionsAr) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final q = ReasoningQuestion(
      id: widget.existing?.id,
      active: widget.existing?.active ?? true,
      text: _text.text,
      textAr: _textAr.text,
      options: [for (final c in _options) c.text],
      optionsAr: [for (final c in _optionsAr) c.text],
      answer: _answer,
    );
    final problem = q.validate();
    if (problem != null) {
      setState(() => _error = switch (problem) {
            'text' => l.aqErrText,
            'options' => l.aqErrOptions,
            _ => l.aqErrAnswer,
          });
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    await ref.read(adminQuestionActionsProvider).save(q);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.existing == null ? l.aqAdd : l.aqEdit,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              _label(l.aqFieldQuestion),
              TextField(
                  controller: _text,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      hintText: 'Which shape comes next?')),
              const SizedBox(height: 10),
              _label(l.aqFieldQuestionAr),
              TextField(controller: _textAr, maxLines: 2),
              const SizedBox(height: 14),
              _label(l.aqFieldOptions),
              for (var i = 0; i < 4; i++) ...[
                Row(children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => setState(() => _answer = i),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                          _answer == i
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          size: 20,
                          color: _answer == i
                              ? OmegaPalette.primary
                              : OmegaPalette.slate),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                        controller: _options[i],
                        decoration: InputDecoration(
                            hintText: '${l.aqOption} ${i + 1}')),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                        controller: _optionsAr[i],
                        decoration: InputDecoration(
                            hintText: '${l.aqOption} ${i + 1} (AR)')),
                  ),
                ]),
                const SizedBox(height: 6),
              ],
              Text(l.aqAnswerHint,
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: OmegaPalette.slate)),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!,
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(color: OmegaPalette.error)),
              ],
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l.aqCancel)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? '...' : l.aqSave),
                  ),
                ),
              ]),
            ]),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(fontWeight: FontWeight.w700)),
      );
}
