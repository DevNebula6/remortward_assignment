import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/form_box_field.dart';
import '../../../../core/widgets/report_sheet.dart';
import '../../../../core/widgets/step_meter.dart';
import '../bloc/feedback_flow_bloc.dart';
import '../widgets/desk_bars.dart';
import 'bug_description_page.dart';

/// Sheet 1 of the report and the app's home once the owner is signed in.
class UserDetailsPage extends StatefulWidget {
  const UserDetailsPage({super.key});

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _contactController = TextEditingController();

  /// Plays when a fresh sheet lands on the pad after a report is filed.
  late final _land = AnimationController(
    vsync: this,
    duration: AppMotion.land,
    value: 1,
  );

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _contactController.dispose();
    _land.dispose();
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

  void _startFreshSheet() {
    _nameController.clear();
    _emailController.clear();
    _contactController.clear();
    _formKey.currentState?.reset();
    if (!AppMotion.reduced(context)) _land.forward(from: 0);
  }

  Widget _landingSheet(BuildContext context, Widget sheet) {
    final curve = CurvedAnimation(parent: _land, curve: AppMotion.enter);
    // Drops onto the pad: from slightly above and larger, settling flat.
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, -0.03),
          end: Offset.zero,
        ).animate(curve),
        child: ScaleTransition(
          scale: Tween(begin: 1.02, end: 1.0).animate(curve),
          child: sheet,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FeedbackFlowBloc, FeedbackFlowState>(
      // The draft was cleared (filed or discarded): a new sheet for the next
      // person.
      listenWhen: (prev, curr) => prev.user != null && curr.user == null,
      listener: (context, state) => _startFreshSheet(),
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: ReportScreen(
            deskBar: const OwnerDeskBar(),
            masthead: const StepMeter(step: 1),
            title: 'Who is reporting?',
            subtitle: 'So the team can follow up with you about the problem.',
            sheetBuilder: _landingSheet,
            footer: FilledButton(
              onPressed: _continue,
              child: const Text('Continue'),
            ),
            children: [
              FormBoxField(
                label: 'Full name',
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: (v) => Validators.required(v, 'Name'),
              ),
              const SizedBox(height: 16),
              FormBoxField(
                label: 'Email',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              FormBoxField(
                label: 'Contact number',
                controller: _contactController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.telephoneNumber],
                validator: Validators.phone,
                onSubmitted: (_) => _continue(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
