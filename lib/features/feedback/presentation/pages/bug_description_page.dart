import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/validators.dart';
import '../bloc/feedback_flow_bloc.dart';
import '../widgets/step_header.dart';
import 'media_collection_page.dart';

/// Step 2: what went wrong.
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
    // Restore the draft if the user comes back to this step.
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

  String? _validateDescription(String? value) {
    final error = Validators.required(value, 'Description');
    if (error != null) return error;
    if (value!.trim().length < _minDescriptionLength) {
      return 'Please add a little more detail '
          '(at least $_minDescriptionLength characters)';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _saveDraft();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Describe the issue')),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const StepHeader(
                  step: 2,
                  title: 'What went wrong?',
                  subtitle: 'Describe the bug and how to reproduce it.',
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Issue summary',
                    hintText: 'e.g. App crashes when uploading a photo',
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  maxLength: 100,
                  validator: (v) => Validators.required(v, 'Summary'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Detailed description',
                    hintText:
                        'What happened, what you expected, and steps to '
                        'reproduce it.',
                    alignLabelWithHint: true,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 6,
                  maxLines: 12,
                  validator: _validateDescription,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _deviceController,
                  decoration: const InputDecoration(
                    labelText: 'Device the issue occurred on',
                    helperText: 'Pre-filled with this device; edit if needed.',
                  ),
                  textInputAction: TextInputAction.done,
                  validator: (v) => Validators.required(v, 'Device'),
                ),
                const SizedBox(height: 24),
                FilledButton(onPressed: _next, child: const Text('Next')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
