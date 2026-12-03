import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/omega_scaffold.dart';
import '../../../core/widgets/omega_text_field.dart';
import '../../../core/widgets/step_progress.dart';
import '../../../core/widgets/top_bar.dart';
import '../../profile/data/profile_controller.dart';
import '../../profile/domain/models.dart';
import 'widgets/setup_widgets.dart';

/// Port of care-profile-setup.html (caregiver flow). Also used with
/// `?add=1` to add another person after onboarding (heading changes).
class CareProfileSetupScreen extends ConsumerStatefulWidget {
  const CareProfileSetupScreen(
      {super.key, this.addingAnother = false, this.editing});
  final bool addingAnother;

  /// Edit mode (prototype `omega_edit_care_person`): prefill and update.
  final CarePerson? editing;

  @override
  ConsumerState<CareProfileSetupScreen> createState() =>
      _CareProfileSetupScreenState();
}

class _CareProfileSetupScreenState
    extends ConsumerState<CareProfileSetupScreen> {
  final _name = TextEditingController();
  String? _relation;
  int _age = 9;
  String _gender = 'male';
  CareMode? _goal;
  final Set<String> _days = {};
  int? _minutes;
  Uint8List? _photo;
  String? _photoPath;
  bool _busy = false;
  bool _submitted = false;

  bool get _editing => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    if (e != null) {
      _name.text = e.name;
      _relation = e.relation.isEmpty ? null : e.relation;
      _age = e.age;
      _gender = e.gender;
      _goal = e.careMode;
      _days.addAll(e.days);
      _minutes = e.dailyMinutes;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      _relation != null &&
      _goal != null &&
      (_goal == CareMode.memory || (_days.isNotEmpty && _minutes != null));

  Future<void> _pickPhoto() async {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 1024, imageQuality: 85);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    if (!mounted) return;
    setState(() {
      _photo = bytes;
      _photoPath = x.path;
    });
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    if (!_valid) return;
    setState(() => _busy = true);
    try {
      final person = CarePerson(
        id: widget.editing?.id ?? const Uuid().v4(),
        name: _name.text.trim(),
        relation: _relation!,
        age: _age,
        gender: _gender,
        careMode: _goal!,
        days: dayKeys.where(_days.contains).toList(),
        dailyMinutes: _minutes ?? 30,
      );
      final notifier = ref.read(profileProvider.notifier);
      if (_editing) {
        await notifier.updateCarePerson(person,
            photo: _photo, localPath: _photoPath);
      } else {
        await notifier.addCarePerson(person,
            photo: _photo, localPath: _photoPath);
      }
      if (mounted) context.go(_editing ? Routes.settings : Routes.home);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).genericError)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final rels = {
      'parent': ('👨‍🦳', l.relParent),
      'grandparent': ('👴', l.relGrandparent),
      'child': ('👶', l.relChild),
      'sibling': ('🧑', l.relSibling),
      'spouse': ('💑', l.relSpouse),
      'other': ('🤝', l.relOther),
    };

    return OmegaScaffold(
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
        child: GradientButton(
          label: _editing
              ? l.stSave
              : widget.addingAnother
                  ? l.cpContinueAdd
                  : l.cpContinueFirst,
          loading: _busy,
          onPressed: _save,
        ),
      ),
      body: Column(
        children: [
          OmegaTopBar(
            onBack: () => _editing
                ? context.go(Routes.settings)
                : widget.addingAnother
                    ? context.go(Routes.home)
                    : context.go(Routes.accountType),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!widget.addingAnother && !_editing) ...[
                    const StepProgress(step: 2),
                    const SizedBox(height: 14),
                  ],
                  Center(
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: OmegaPalette.purple.withValues(alpha: 0.1),
                        borderRadius:
                            BorderRadius.circular(OmegaTokens.radiusPill),
                      ),
                      child: Text(l.caregiverBadge,
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: OmegaPalette.purple)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                      _editing
                          ? l.cpHeadingEdit(_name.text.trim())
                          : widget.addingAnother
                              ? l.cpHeadingAdd
                              : l.cpHeadingFirst,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 6),
                  Text(
                      _editing
                          ? l.cpSubEdit
                          : widget.addingAnother
                              ? l.cpSubAdd
                              : l.cpSubFirst,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: OmegaPalette.slate)),
                  const SizedBox(height: 20),
                  Center(
                    child: GestureDetector(
                      onTap: _pickPhoto,
                      child: Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: _photo == null
                              ? OmegaTokens.of(ViewMode.child).accentGradient
                              : null,
                          image: _photo == null
                              ? null
                              : DecorationImage(
                                  image: MemoryImage(_photo!),
                                  fit: BoxFit.cover),
                        ),
                        child: _photo == null
                            ? const Icon(Icons.add_a_photo_outlined,
                                color: Colors.white, size: 30)
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  OmegaTextField(
                    label: l.cpTitleName,
                    controller: _name,
                    icon: Icons.person_outline,
                    hint: l.cpPhName,
                    error: _submitted && _name.text.trim().isEmpty
                        ? l.cpErrName
                        : null,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 22),
                  SetupSectionTitle(l.cpTitleRelation),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final e in rels.entries)
                        ChoiceChip(
                          label: Text('${e.value.$1} ${e.value.$2}'),
                          selected: _relation == e.key,
                          showCheckmark: false,
                          selectedColor: OmegaPalette.purple.withValues(alpha: 0.12),
                          side: BorderSide(
                            color: _relation == e.key
                                ? OmegaPalette.purple
                                : OmegaPalette.border,
                            width: 1.5,
                          ),
                          shape: const StadiumBorder(),
                          onSelected: (_) => setState(() => _relation = e.key),
                        ),
                    ],
                  ),
                  SetupErrorText(
                      _submitted && _relation == null ? l.cpErrRelation : null),
                  const SizedBox(height: 22),
                  SetupSectionTitle(l.cpTitleAge),
                  AgeStepper(
                    value: _age,
                    min: 3,
                    max: 120,
                    onChanged: (v) => setState(() => _age = v),
                  ),
                  const SizedBox(height: 22),
                  SetupSectionTitle(l.cpTitleGender),
                  Row(
                    children: [
                      Expanded(child: _genderTile(l.genderMale, 'male')),
                      const SizedBox(width: 10),
                      Expanded(child: _genderTile(l.genderFemale, 'female')),
                    ],
                  ),
                  const SizedBox(height: 22),
                  SetupSectionTitle(l.cpTitleGoal),
                  _goalTile(l.goalFullName, l.goalFullDesc, CareMode.full,
                      t.brandGradient, Icons.psychology_outlined),
                  const SizedBox(height: 10),
                  _goalTile(l.goalMemoryName, l.goalMemoryDesc, CareMode.memory,
                      t.heartGradient, Icons.favorite_border),
                  SetupErrorText(_submitted && _goal == null ? l.cpErrGoal : null),
                  if (_goal == CareMode.full) ...[
                    const SizedBox(height: 22),
                    SetupSectionTitle(l.titleDays),
                    DayChips(
                      selected: _days,
                      onToggle: (d) => setState(() =>
                          _days.contains(d) ? _days.remove(d) : _days.add(d)),
                    ),
                    SetupErrorText(
                        _submitted && _days.isEmpty ? l.errDays : null),
                    const SizedBox(height: 22),
                    SetupSectionTitle(l.titleHours),
                    HoursGrid(
                      value: _minutes,
                      onChanged: (m) => setState(() => _minutes = m),
                    ),
                    SetupErrorText(
                        _submitted && _minutes == null ? l.errHours : null),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _genderTile(String label, String key) {
    final sel = _gender == key;
    return GestureDetector(
      onTap: () => setState(() => _gender = key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: sel ? OmegaPalette.purple.withValues(alpha: 0.08) : Colors.white,
          borderRadius: context.tokens.rMd,
          border: Border.all(
            color: sel ? OmegaPalette.purple : OmegaPalette.border,
            width: 1.5,
          ),
        ),
        child: Text(label,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _goalTile(
      String name, String desc, CareMode mode, Gradient g, IconData icon) {
    final sel = _goal == mode;
    final t = context.tokens;
    return GestureDetector(
      onTap: () => setState(() => _goal = mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: t.rLg,
          border: Border.all(
            color: sel ? OmegaPalette.purple : OmegaPalette.border,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(gradient: g, borderRadius: t.rMd),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: Theme.of(context).textTheme.titleMedium),
                  Text(desc, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            if (sel)
              const Icon(Icons.check_circle, color: OmegaPalette.purple),
          ],
        ),
      ),
    );
  }
}
