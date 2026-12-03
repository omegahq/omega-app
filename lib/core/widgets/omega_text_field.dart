import 'package:material_ui/material_ui.dart';

import '../theme/omega_tokens.dart';

/// `.field` + `.input-wrap`: label above, 1.5px border, focus ring, error line.
class OmegaTextField extends StatefulWidget {
  const OmegaTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    this.hint,
    this.error,
    this.obscure = false,
    this.keyboardType,
    this.autofillHints,
    this.suffix,
    this.onChanged,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final IconData icon;
  final String? hint;
  final String? error;
  final bool obscure;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  State<OmegaTextField> createState() => _OmegaTextFieldState();
}

class _OmegaTextFieldState extends State<OmegaTextField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final hasError = widget.error != null;
    final focused = _focus.hasFocus;
    final borderColor = hasError
        ? OmegaPalette.error
        : focused
            ? OmegaPalette.primary
            : OmegaPalette.border;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
          child: Text(
            widget.label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: OmegaPalette.navy,
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: t.rMd,
            border: Border.all(color: borderColor, width: 1.5),
            boxShadow: focused && !hasError
                ? [BoxShadow(color: t.focusRing, spreadRadius: 4)]
                : null,
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 14),
                child: Icon(
                  widget.icon,
                  size: 18,
                  color: focused ? OmegaPalette.primary : OmegaPalette.slate,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  obscureText: widget.obscure,
                  keyboardType: widget.keyboardType,
                  autofillHints: widget.autofillHints,
                  onChanged: widget.onChanged,
                  textInputAction: widget.textInputAction,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: OmegaPalette.navy,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: const TextStyle(
                      color: Color(0xFFB0B8C1),
                      fontWeight: FontWeight.w400,
                    ),
                    // The surrounding box draws the border and focus ring.
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                  ),
                ),
              ),
              if (widget.suffix != null) widget.suffix!,
            ],
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, top: 4),
            child: Text(
              widget.error!,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: OmegaPalette.error,
              ),
            ),
          ),
      ],
    );
  }
}
