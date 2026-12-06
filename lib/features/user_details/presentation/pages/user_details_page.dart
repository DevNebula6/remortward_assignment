import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/validators.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/user_details_bloc.dart';

class UserDetailsPage extends StatelessWidget {
  const UserDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<UserDetailsBloc>(),
      child: const _UserDetailsView(),
    );
  }
}

class _UserDetailsView extends StatefulWidget {
  const _UserDetailsView();

  @override
  State<_UserDetailsView> createState() => _UserDetailsViewState();
}

class _UserDetailsViewState extends State<_UserDetailsView> {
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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<UserDetailsBloc>().add(
      UserDetailsSubmitted(
        name: _nameController.text,
        email: _emailController.text,
        contact: _contactController.text,
      ),
    );
  }

  void _onStateChanged(BuildContext context, UserDetailsState state) {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    switch (state.status) {
      case UserDetailsStatus.success:
        // Next screen in the flow is wired up once it is implemented.
        messenger.showSnackBar(
          SnackBar(content: Text('Saved details for ${state.user!.name}')),
        );
      case UserDetailsStatus.failure:
        messenger.showSnackBar(SnackBar(content: Text(state.errorMessage!)));
      case UserDetailsStatus.initial || UserDetailsStatus.submitting:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final owner = context.select((AuthBloc bloc) => bloc.state.user);

    return Scaffold(
      appBar: AppBar(
        title: const Text('User details'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthSignOutRequested()),
          ),
        ],
      ),
      body: BlocListener<UserDetailsBloc, UserDetailsState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: _onStateChanged,
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (owner != null)
                  Text('Signed in as ${owner.displayName ?? owner.email}'),
                const SizedBox(height: 16),
                Text(
                  'Who is giving feedback?',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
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
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 24),
                BlocBuilder<UserDetailsBloc, UserDetailsState>(
                  builder: (context, state) {
                    final submitting =
                        state.status == UserDetailsStatus.submitting;
                    return FilledButton(
                      onPressed: submitting ? null : _submit,
                      child: submitting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Continue'),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
