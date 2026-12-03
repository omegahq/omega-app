import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/top_bar.dart';
import '../../ai_analysis/presentation/widgets/flow_bits.dart';
import '../data/memory_bank_controller.dart';
import '../domain/memory_bank.dart';
import 'memory_bank_screen.dart' show formatBankDate;

/// Port of add-person.html (the prototype's generic memory-bank add screen).
/// The [type] query param selects the category config; on save it pops back
/// to the bank (the prototype navigates to personal-memory-bank.html).
class AddMemoryItemScreen extends ConsumerStatefulWidget {
  const AddMemoryItemScreen({super.key, required this.type});

  /// person | place | event | thing | date.
  final String type;

  @override
  ConsumerState<AddMemoryItemScreen> createState() =>
      _AddMemoryItemScreenState();
}

class _AddMemoryItemScreenState extends ConsumerState<AddMemoryItemScreen> {
  final _name = TextEditingController();
  final _desc = TextEditingController();
  Uint8List? _photo;
  String? _photoPath;
  String? _relationship;
  DateTime? _date;
  bool _errName = false;
  bool _errRelationship = false;
  bool _saving = false;

  String _nameHint(AppLocalizations l) => switch (_cfg.category) {
        'person' => l.amHintNamePerson,
        'place' => l.amHintNamePlace,
        'event' => l.amHintNameEvent,
        'thing' => l.amHintNameThing,
        _ => l.amHintNameDate,
      };

  String _descHint(AppLocalizations l) => switch (_cfg.category) {
        'place' => l.amHintDescPlace,
        'event' => l.amHintDescEvent,
        _ => l.amHintDescThing,
      };

  BankCategoryConfig get _cfg =>
      bankCategoryConfigs[widget.type] ?? bankCategoryConfigs['person']!;

  String _badge(AppLocalizations l) => switch (_cfg.category) {
        'person' => l.amBadgePerson,
        'place' => l.amBadgePlace,
        'event' => l.amBadgeEvent,
        'thing' => l.amBadgeThing,
        _ => l.amBadgeDate,
      };

  String _title(AppLocalizations l) => switch (_cfg.category) {
        'person' => l.amTitlePerson,
        'place' => l.amTitlePlace,
        'event' => l.amTitleEvent,
        'thing' => l.amTitleThing,
        _ => l.amTitleDate,
      };

  String _sub(AppLocalizations l) => switch (_cfg.category) {
        'person' => l.amSubPerson,
        'place' => l.amSubPlace,
        'event' => l.amSubEvent,
        'thing' => l.amSubThing,
        _ => l.amSubDate,
      };

  String _relLabel(AppLocalizations l, String key) => switch (key) {
        'parent' => l.amRelParent,
        'grandparent' => l.amRelGrandparent,
        'child' => l.amRelChild,
        'sibling' => l.amRelSibling,
        'spouse' => l.amRelSpouse,
        'friend' => l.amRelFriend,
        _ => l.amRelOther,
      };

  @override
  void initState() {
    super.initState();
    if (_cfg.hasDate) _date = DateTime.now();
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(AppLocalizations l) async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 1024);
    if (picked == null) return;
    // Prototype limit: 2MB. Read the bytes, so picking works on the web too,
    // where a picked file has no readable local path.
    final bytes = await picked.readAsBytes();
    if (bytes.length > 2 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.amPhotoTooLarge)));
      }
      return;
    }
    setState(() {
      _photo = bytes;
      _photoPath = picked.path;
    });
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final name = _name.text.trim();
    setState(() {
      _errName = name.isEmpty;
      _errRelationship = _cfg.hasRelationship && _relationship == null;
    });
    if (_errName || _errRelationship) return;
    setState(() => _saving = true);
    await ref.read(memoryBankActionsProvider).add(
          category: _cfg.category,
          title: name,
          relationship: _cfg.hasRelationship ? _relationship : null,
          itemDate: _cfg.hasDate && _date != null
              ? '${_date!.year.toString().padLeft(4, '0')}-${_date!.month.toString().padLeft(2, '0')}-${_date!.day.toString().padLeft(2, '0')}'
              : null,
          description:
              _cfg.hasDescription && _desc.text.trim().isNotEmpty
                  ? _desc.text.trim()
                  : null,
          photo: _photo,
          photoPath: _photoPath,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.amSaved)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;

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
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
              children: [
                FadeUp(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: t.brandGradient,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(_badge(l),
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FadeUp(
                  delayMs: 60,
                  child: Column(children: [
                    Text(_title(l),
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    Text(_sub(l),
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: OmegaPalette.slate)),
                  ]),
                ),
                const SizedBox(height: 18),
                // Photo picker
                FadeUp(
                  delayMs: 120,
                  child: Center(
                    child: Column(children: [
                      Stack(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => _pickPhoto(l),
                            child: Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                color: OmegaPalette.card,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: OmegaPalette.border, width: 2),
                                image: _photo == null
                                    ? null
                                    : DecorationImage(
                                        image: MemoryImage(_photo!),
                                        fit: BoxFit.cover),
                              ),
                              child: _photo == null
                                  ? const Icon(Icons.photo_camera_outlined,
                                      size: 30, color: OmegaPalette.slate)
                                  : null,
                            ),
                          ),
                          if (_photo != null)
                            Positioned(
                              top: 0,
                              right: 0,
                              child: InkWell(
                                onTap: () => setState(() {
                                      _photo = null;
                                      _photoPath = null;
                                    }),
                                child: const CircleAvatar(
                                  radius: 12,
                                  backgroundColor: OmegaPalette.error,
                                  child: Icon(Icons.close,
                                      size: 14, color: Colors.white),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                          _photo == null ? l.amPhotoText : l.amPhotoText,
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      Text(l.amPhotoHint,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(color: OmegaPalette.slate)),
                    ]),
                  ),
                ),
                const SizedBox(height: 18),
                // Name
                FadeUp(
                  delayMs: 160,
                  child: _field(
                    context,
                    label: l.amLabelName,
                    error: _errName ? l.amErrName : null,
                    child: TextField(
                      controller: _name,
                      onChanged: (_) {
                        if (_errName) setState(() => _errName = false);
                      },
                      decoration: InputDecoration(
                        hintText: _nameHint(l),
                        errorText: _errName ? '' : null,
                      ),
                    ),
                  ),
                ),
                if (_cfg.hasRelationship) ...[
                  const SizedBox(height: 14),
                  FadeUp(
                    delayMs: 200,
                    child: _field(
                      context,
                      label: l.amLabelRelationship,
                      error: _errRelationship ? l.amErrRelationship : null,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final key in relationshipKeys)
                            ChoiceChip(
                              label: Text(_relLabel(l, key)),
                              selected: _relationship == key,
                              onSelected: (_) => setState(() {
                                _relationship = key;
                                _errRelationship = false;
                              }),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (_cfg.hasDate) ...[
                  const SizedBox(height: 14),
                  FadeUp(
                    delayMs: 240,
                    child: _field(
                      context,
                      label: l.amLabelDate,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: _date ?? DateTime.now(),
                            firstDate: DateTime(1900),
                            lastDate: DateTime(2100),
                          );
                          if (d != null) setState(() => _date = d);
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 14),
                          decoration: BoxDecoration(
                            color: OmegaPalette.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: OmegaPalette.border),
                          ),
                          child: Row(children: [
                            Expanded(
                              child: Text(
                                _date == null
                                    ? ''
                                    : formatBankDate(l,
                                        '${_date!.year.toString().padLeft(4, '0')}-${_date!.month.toString().padLeft(2, '0')}-${_date!.day.toString().padLeft(2, '0')}'),
                                style:
                                    Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            const Icon(Icons.calendar_today_outlined,
                                size: 16, color: OmegaPalette.slate),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ],
                if (_cfg.hasDescription) ...[
                  const SizedBox(height: 14),
                  FadeUp(
                    delayMs: 280,
                    child: _field(
                      context,
                      label: '${l.amLabelDescription} ${l.amOptional}',
                      child: TextField(
                        controller: _desc,
                        maxLines: 3,
                        decoration: InputDecoration(
                            hintText: _descHint(l)),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                FadeUp(
                  delayMs: 320,
                  child: FlowButton(
                    label: _saving ? '...' : l.amSave,
                    delayMs: 0,
                    onPressed: _saving ? () {} : _save,
                  ),
                ),
                const SizedBox(height: 8),
                FadeUp(
                  delayMs: 340,
                  child: TextButton(
                    onPressed: () => context.pop(),
                    child: Text(l.amCancel,
                        style: const TextStyle(color: OmegaPalette.slate)),
                  ),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _field(BuildContext context,
      {required String label, required Widget child, String? error}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      child,
      if (error != null) ...[
        const SizedBox(height: 4),
        Text(error,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: OmegaPalette.error)),
      ],
    ]);
  }
}
