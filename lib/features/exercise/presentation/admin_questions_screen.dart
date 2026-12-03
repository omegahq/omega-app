import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/top_bar.dart';
import '../../ai_analysis/presentation/widgets/flow_bits.dart';
import '../../profile/data/profile_controller.dart';
import '../data/admin_questions_controller.dart';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../data/questions_repository.dart';
import '../domain/bank_question.dart';
import 'widgets/question_image.dart';

/// Admin-only question bank editor (every kind in the bank). Rows are written
/// to the `questions` table; RLS allows writes only for is_admin(). The app
/// reads active rows and falls back to the built-in pool, so an edit lands in
/// the next game session.
/// Short label for a bank kind ('assessment-memory' -> 'memory').
String kindLabel(String k) =>
    k.startsWith('assessment-') ? k.substring(11) : k;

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
      List<BankQuestion> all) {
    final active = all.where((r) => r.active).length;
    final onlyNeeds = ref.watch(adminNeedsImageFilterProvider);
    final rows = onlyNeeds ? all.where((r) => r.needsImage).toList() : all;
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
            Text(l.aqSub(active, all.length),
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
        const SizedBox(height: 12),
        _kindChips(context, ref, l, all.where((r) => r.needsImage).length),
        const SizedBox(height: 12),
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

  Widget _kindChips(
      BuildContext context, WidgetRef ref, AppLocalizations l, int needing) {
    final sel = ref.watch(adminKindFilterProvider);
    Widget chip(String? kind, String label) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChoiceChip(
            label: Text(label),
            selected: sel == kind,
            onSelected: (_) =>
                ref.read(adminKindFilterProvider.notifier).set(kind),
          ),
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        chip(null, l.aqFilterAll),
        for (final k in bankKinds) chip(k, kindLabel(k)),
        Padding(
          padding: const EdgeInsets.only(left: 6),
          child: FilterChip(
            label: Text(l.aqNeedsImageFilter('$needing')),
            selected: ref.watch(adminNeedsImageFilterProvider),
            onSelected: (_) =>
                ref.read(adminNeedsImageFilterProvider.notifier).toggle(),
          ),
        ),
      ]),
    );
  }

  Widget _rowCard(BuildContext context, WidgetRef ref, AppLocalizations l,
      BankQuestion q) {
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
        Wrap(spacing: 6, runSpacing: 4, children: [
          _pill(context, kindLabel(q.kind), OmegaPalette.primary),
          if (q.needsReview)
            _pill(context, l.aqNeedsReview, OmegaPalette.error),
          if (q.repaired) _pill(context, l.aqRepaired, OmegaPalette.slate),
          if (q.needsImage)
            _pill(context, l.aqNeedsImage, OmegaPalette.error),
        ]),
        if (q.imagePath.isNotEmpty) ...[
          const SizedBox(height: 8),
          QuestionImage(path: q.imagePath, height: 90),
        ],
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

  Widget _pill(BuildContext context, String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color, fontWeight: FontWeight.w800)),
      );

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref,
      AppLocalizations l, BankQuestion q) async {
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
      BuildContext context, WidgetRef ref, BankQuestion? existing) async {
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
  final BankQuestion? existing;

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
  late String _imagePath = widget.existing?.imagePath ?? '';
  Uint8List? _pickedBytes;
  String? _pickedExt;
  late String _kind = widget.existing?.kind ??
      ref.read(adminKindFilterProvider) ??
      'reasoning-logic';
  late String _age = widget.existing?.ageGroup ?? '';
  late String _diff = widget.existing?.difficulty ?? '';
  late final _more = <String, TextEditingController>{
    for (final e in {
      'hint': widget.existing?.hint,
      'hintAr': widget.existing?.hintAr,
      'explanation': widget.existing?.explanation,
      'explanationAr': widget.existing?.explanationAr,
      'story': widget.existing?.story,
      'storyAr': widget.existing?.storyAr,
      'studyText': widget.existing?.studyText,
      'studyTextAr': widget.existing?.studyTextAr,
      'imageUrl': widget.existing?.imageUrl,
      'imageId': widget.existing?.imageId,
      'points': widget.existing?.points?.toString(),
      'exposure': widget.existing?.exposureSeconds?.toString(),
      'timeLimit': widget.existing?.timeLimitSeconds?.toString(),
    }.entries)
      e.key: TextEditingController(text: e.value ?? ''),
  };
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
    for (final c in _more.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final l = AppLocalizations.of(context);
    final x = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    final ext = sniffImageExt(bytes);
    if (!mounted) return;
    if (ext == null) {
      setState(() => _error = l.aqImageBadType);
      return;
    }
    if (bytes.length > bankImageMaxBytes) {
      setState(() => _error = l.aqImageTooBig);
      return;
    }
    setState(() {
      _error = null;
      _pickedBytes = bytes;
      _pickedExt = ext;
    });
  }

  Widget _imageSection(AppLocalizations l) {
    final hasPicture = _pickedBytes != null || _imagePath.isNotEmpty;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 14),
      _label(l.aqImage),
      if (_pickedBytes != null)
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.memory(_pickedBytes!, height: 160, fit: BoxFit.contain),
        )
      else if (_imagePath.isNotEmpty)
        QuestionImage(path: _imagePath, height: 160)
      else if (widget.existing?.needsImage ?? false)
        Text(l.aqNeedsImage,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: OmegaPalette.error)),
      Row(children: [
        TextButton(
            onPressed: _saving ? null : _pickImage,
            child: Text(hasPicture ? l.aqReplaceImage : l.aqPickImage)),
        if (hasPicture)
          TextButton(
              onPressed: _saving
                  ? null
                  : () => setState(() {
                        _pickedBytes = null;
                        _pickedExt = null;
                        _imagePath = '';
                      }),
              child: Text(l.aqRemoveImage)),
      ]),
    ]);
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    var imagePath = _imagePath;
    final q = BankQuestion(
      id: widget.existing?.id,
      active: widget.existing?.active ?? true,
      text: _text.text,
      textAr: _textAr.text,
      options: [for (final c in _options) c.text],
      optionsAr: [for (final c in _optionsAr) c.text],
      answer: _answer,
      kind: _kind,
      ageGroup: _age,
      difficulty: _diff,
      hint: _more['hint']!.text,
      hintAr: _more['hintAr']!.text,
      explanation: _more['explanation']!.text,
      explanationAr: _more['explanationAr']!.text,
      story: _more['story']!.text,
      storyAr: _more['storyAr']!.text,
      studyText: _more['studyText']!.text,
      studyTextAr: _more['studyTextAr']!.text,
      imageUrl: _more['imageUrl']!.text.trim(),
      imageId: _more['imageId']!.text.trim(),
      imagePath: imagePath,
      points: int.tryParse(_more['points']!.text.trim()),
      exposureSeconds: int.tryParse(_more['exposure']!.text.trim()),
      timeLimitSeconds: int.tryParse(_more['timeLimit']!.text.trim()),
      bankId: widget.existing?.bankId,
      repaired: widget.existing?.repaired ?? false,
      needsReview: widget.existing?.needsReview ?? false,
      extra: widget.existing?.extra ?? const {},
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
    var toSave = q;
    final bytes = _pickedBytes;
    if (bytes != null) {
      final repo = ref.read(questionsRepositoryProvider);
      // Object name: the sheet id when there is one, else the bank id or a
      // timestamp, so a replaced picture keeps its name.
      final stem = q.imageId.isNotEmpty
          ? q.imageId
          : (q.bankId ?? 'question-${DateTime.now().millisecondsSinceEpoch}');
      try {
        final name = await repo.uploadImage('$stem.$_pickedExt', bytes);
        if (name == null) {
          setState(() {
            _error = l.aqImageNeedsBackend;
            _saving = false;
          });
          return;
        }
        toSave = q.copyWith(imagePath: name);
      } catch (_) {
        if (mounted) {
          setState(() {
            _error = l.aqImageUploadFailed;
            _saving = false;
          });
        }
        return;
      }
    }
    await ref.read(adminQuestionActionsProvider).save(toSave);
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
              _label(l.aqKind),
              DropdownButton<String>(
                isExpanded: true,
                value: bankKinds.contains(_kind) ? _kind : null,
                items: [
                  for (final k in bankKinds)
                    DropdownMenuItem(value: k, child: Text(k)),
                ],
                onChanged: (v) => setState(() => _kind = v ?? _kind),
              ),
              const SizedBox(height: 10),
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
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _pick(l.aqAge, _age, bankAgeGroups,
                    (v) => setState(() => _age = v))),
                const SizedBox(width: 8),
                Expanded(child: _pick(l.aqDifficulty, _diff, bankDifficulties,
                    (v) => setState(() => _diff = v))),
              ]),
              Row(children: [
                Expanded(child: _field(l.aqPoints, 'points', num: true)),
                const SizedBox(width: 8),
                Expanded(child: _field(l.aqExposure, 'exposure', num: true)),
                const SizedBox(width: 8),
                Expanded(child: _field(l.aqTimeLimit, 'timeLimit', num: true)),
              ]),
              _field(l.aqHint, 'hint'),
              _field(l.aqHintAr, 'hintAr'),
              _field(l.aqExplanation, 'explanation', lines: 2),
              _field(l.aqExplanationAr, 'explanationAr', lines: 2),
              _field(l.aqStory, 'story', lines: 3),
              _field(l.aqStoryAr, 'storyAr', lines: 3),
              _field(l.aqStudyText, 'studyText', lines: 2),
              _field(l.aqStudyTextAr, 'studyTextAr', lines: 2),
              _imageSection(l),
              _field(l.aqImageUrl, 'imageUrl'),
              _field(l.aqImageId, 'imageId'),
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

  Widget _field(String label, String key,
          {int lines = 1, bool num = false}) =>
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: TextField(
          controller: _more[key],
          maxLines: lines,
          keyboardType: num ? TextInputType.number : null,
          decoration: InputDecoration(labelText: label),
        ),
      );

  Widget _pick(String label, String value, List<String> opts,
          void Function(String) set) =>
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: DropdownButtonFormField<String>(
          initialValue: opts.contains(value) ? value : '',
          decoration: InputDecoration(labelText: label),
          items: [
            const DropdownMenuItem(value: '', child: Text('-')),
            for (final o in opts) DropdownMenuItem(value: o, child: Text(o)),
          ],
          onChanged: (v) => set(v ?? ''),
        ),
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(fontWeight: FontWeight.w700)),
      );
}
