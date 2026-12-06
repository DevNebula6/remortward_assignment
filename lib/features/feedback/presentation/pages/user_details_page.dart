import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/validators.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../export/presentation/widgets/export_button.dart';
import '../bloc/feedback_flow_bloc.dart';
import '../widgets/step_header.dart';
import 'bug_description_page.dart';

/// Step 1 of the feedback flow and the app's home once signed in.
class UserDetailsPage extends StatefulWidget {
  const UserDetailsPage({super.key});

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _contactController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<FeedbackFlowBloc>().add(
      UserDetailsSubmitted(
        name: _nameController.text,
        email: _emailController.text,
        contact: _contactController.text,
      ),
    );
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const BugDescriptionPage()));
  }

  void _clearForm() {
    _nameController.clear();
    _emailController.clear();
    _contactController.clear();
    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    final owner = context.select((AuthBloc bloc) => bloc.state.user);

    return BlocListener<FeedbackFlowBloc, FeedbackFlowState>(
      // The flow was reset (after a submission): start a fresh entry.
      listenWhen: (prev, curr) => prev.user != null && curr.user == null,
      listener: (context, state) => _clearForm(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('New feedback'),
          actions: [
            const ExportButton(),
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout),
              onPressed: () =>
                  context.read<AuthBloc>().add(const AuthSignOutRequested()),
            ),
          ],
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (owner != null)
                  Text('Signed in as ${owner.displayName ?? owner.email}'),
                const SizedBox(height: 16),
                const StepHeader(
                  step: 1,
                  title: 'Who is giving feedback?',
                  subtitle: 'Details of the person reporting the issue.',
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.required(v, 'Name'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _contactController,
                  decoration: const InputDecoration(
                    labelText: 'Contact number',
                  ),
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  validator: Validators.phone,
                  onFieldSubmitted: (_) => _continue(),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _continue,
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
