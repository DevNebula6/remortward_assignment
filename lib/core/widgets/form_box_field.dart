import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../theme/pad_colors.dart';

/// A ruled form box: uppercase corner label, entry written in carbon ink.
///
/// Works inside a [Form]; validation runs against [controller]'s text.
class FormBoxField extends StatefulWidget {
  const FormBoxField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.hint,
    this.helper,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? Function(String value)? validator;
  final String? hint;
  final String? helper;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final int? minLines;
  final int? maxLines;
  final int? maxLength;
  final ValueChanged<String>? onSubmitted;

  @override
  State<FormBoxField> createState() => _FormBoxFieldState();
}

class _FormBoxFieldState extends State<FormBoxField> {
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = PadColors.of(context);
    final duration = AppMotion.reduced(context)
        ? Duration.zero
        : AppMotion.fast;

    return FormField<String>(
      validator: widget.validator == null
          ? null
          : (_) => widget.validator!(widget.controller.text),
      builder: (field) {
        final focused = _focusNode.hasFocus;
        final error = field.errorText;
        final accent = error != null
            ? theme.colorScheme.error
            : focused
            ? pad.ink
            : pad.rule;
        final emphasised = focused || error != null;
        // Thicker rule when active; padding absorbs it so text never shifts.
        final borderWidth = emphasised ? 2.0 : 1.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _focusNode.requestFocus,
              child: AnimatedContainer(
                duration: duration,
                curve: AppMotion.enter,
                padding: EdgeInsets.all(13 - borderWidth),
                decoration: BoxDecoration(
                  color: focused ? pad.inkWash : pad.paper,
                  border: Border.all(color: accent, width: borderWidth),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppTheme.radius),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Text(
                        widget.label.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: error != null
                              ? theme.colorScheme.error
                              : focused
                              ? pad.ink
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      keyboardType: widget.keyboardType,
                      textInputAction: widget.textInputAction,
                      textCapitalization: widget.textCapitalization,
                      autofillHints: widget.autofillHints,
                      minLines: widget.minLines,
                      maxLines: widget.maxLines,
                      maxLength: widget.maxLength,
                      maxLengthEnforcement: MaxLengthEnforcement.enforced,
                      onChanged: field.didChange,
                      onSubmitted: widget.onSubmitted,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: pad.ink,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: widget.hint,
                        hintStyle: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        counterText: '',
                        semanticCounterText: '',
                      ),
                    ).withSemanticLabel(widget.label),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: duration,
              curve: AppMotion.enter,
              alignment: Alignment.topCenter,
              child: _Note(error: error, helper: widget.helper),
            ),
          ],
        );
      },
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.error, required this.helper});

  final String? error;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, size: 16, color: theme.colorScheme.error),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ],
        ),
      );
    }
    if (helper != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          helper!,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    return const SizedBox(width: double.infinity);
  }
}

extension on Widget {
  /// Spoken name for the field; the visual corner label is excluded from
  /// semantics so it is not read twice.
  Widget withSemanticLabel(String label) =>
      Semantics(label: label, child: this);
}
