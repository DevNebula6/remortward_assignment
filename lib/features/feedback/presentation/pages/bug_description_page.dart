import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/form_box_field.dart';
import '../../../../core/widgets/report_sheet.dart';
import '../../../../core/widgets/step_meter.dart';
import '../bloc/feedback_flow_bloc.dart';
import '../widgets/desk_bars.dart';
import 'media_collection_page.dart';

/// Sheet 2: what went wrong.
class BugDescriptionPage extends StatefulWidget {
  const BugDescriptionPage({super.key});

  @override
  State<BugDescriptionPage> createState() => _BugDescriptionPageState();
}

class _BugDescriptionPageState extends State<BugDescriptionPage> {
  static const _minDescriptionLength = 20;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _deviceController;

  @override
  void initState() {
    super.initState();
    // Restore the draft if the reporter comes back to this sheet.
    final draft = context.read<FeedbackFlowBloc>().state;
    _titleController = TextEditingController(text: draft.title);
    _descriptionController = TextEditingController(text: draft.description);
    _deviceController = TextEditingController(text: draft.userDevice);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _deviceController.dispose();
    super.dispose();
  }

  void _saveDraft() {
    context.read<FeedbackFlowBloc>().add(
      BugDescriptionUpdated(
        title: _titleController.text,
        description: _descriptionController.text,
        userDevice: _deviceController.text,
      ),
    );
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    _saveDraft();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const MediaCollectionPage()),
    );
  }

  String? _validateDescription(String value) {
    final error = Validators.required(value, 'Description');
    if (error != null) return error;
    final missing = _minDescriptionLength - value.trim().length;
    if (missing > 0) {
      return 'Add a little more detail ($missing more characters) so the '
          'team can reproduce it';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _saveDraft();
      },
      child: Form(
        key: _formKey,
        child: ReportScreen(
          deskBar: const FlowDeskBar(),
          masthead: const StepMeter(step: 2),
          title: 'What went wrong?',
          subtitle: 'Describe what happened and how to make it happen again.',
          footer: FilledButton(onPressed: _next, child: const Text('Next')),
          children: [
            FormBoxField(
              label: 'Issue summary',
              controller: _titleController,
              hint: 'e.g. App crashes when uploading a photo',
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              maxLength: 100,
              validator: (v) => Validators.required(v, 'Summary'),
            ),
            const SizedBox(height: 16),
            FormBoxField(
              label: 'What happened',
              controller: _descriptionController,
              hint:
                  'What you did, what you expected, and what happened '
                  'instead.',
              textCapitalization: TextCapitalization.sentences,
              keyboardType: TextInputType.multiline,
              minLines: 5,
              maxLines: 10,
              validator: _validateDescription,
            ),
            const SizedBox(height: 16),
            FormBoxField(
              label: 'Device with the problem',
              controller: _deviceController,
              hint: 'e.g. Pixel 7 · Android 14',
              helper:
                  'Filled in from this phone. Change it if the problem was '
                  'on another device.',
              textInputAction: TextInputAction.done,
              validator: (v) => Validators.required(v, 'Device'),
              onSubmitted: (_) => _next(),
            ),
          ],
        ),
      ),
    );
  }
}
