import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/feedback_media.dart';
import '../bloc/feedback_flow_bloc.dart';
import '../widgets/step_header.dart';
import 'thank_you_page.dart';

/// Step 3: attach screenshots, photos or videos, then submit.
class MediaCollectionPage extends StatelessWidget {
  const MediaCollectionPage({super.key});

  void _submit(BuildContext context) {
    final owner = context.read<AuthBloc>().state.user;
    if (owner == null) return;
    context.read<FeedbackFlowBloc>().add(
      FeedbackSubmitted(ownerName: owner.displayName, ownerEmail: owner.email),
    );
  }

  void _onStateChanged(BuildContext context, FeedbackFlowState state) {
    if (state.status == SubmissionStatus.success) {
      final name = state.user?.name ?? '';
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => ThankYouPage(userName: name)),
        (route) => route.isFirst,
      );
      context.read<FeedbackFlowBloc>().add(const FeedbackFlowReset());
    } else if (state.errorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FeedbackFlowBloc, FeedbackFlowState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status || prev.errorMessage != curr.errorMessage,
      listener: _onStateChanged,
      builder: (context, state) {
        final submitting = state.status == SubmissionStatus.submitting;
        return PopScope(
          canPop: !submitting,
          child: Scaffold(
            appBar: AppBar(title: const Text('Add media')),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const StepHeader(
                    step: 3,
                    title: 'Show us the problem',
                    subtitle:
                        'Attach screenshots, photos or videos (optional, '
                        'up to ${FeedbackFlowBloc.maxAttachments}).',
                  ),
                  const SizedBox(height: 24),
                  _PickButtons(enabled: state.canAddMedia && !submitting),
                  const SizedBox(height: 16),
                  if (state.isPicking) const LinearProgressIndicator(),
                  if (state.attachments.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Text(
                        'No media attached yet.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    _AttachmentGrid(
                      attachments: state.attachments,
                      canRemove: !submitting,
                    ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: submitting || state.isPicking
                        ? null
                        : () => _submit(context),
                    child: submitting
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Submit feedback'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PickButtons extends StatelessWidget {
  const _PickButtons({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    void pick(MediaPickSource source) =>
        context.read<FeedbackFlowBloc>().add(MediaPickRequested(source));

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: enabled ? () => pick(MediaPickSource.gallery) : null,
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Gallery'),
        ),
        OutlinedButton.icon(
          onPressed: enabled ? () => pick(MediaPickSource.cameraPhoto) : null,
          icon: const Icon(Icons.photo_camera_outlined),
          label: const Text('Photo'),
        ),
        OutlinedButton.icon(
          onPressed: enabled ? () => pick(MediaPickSource.cameraVideo) : null,
          icon: const Icon(Icons.videocam_outlined),
          label: const Text('Video'),
        ),
      ],
    );
  }
}

class _AttachmentGrid extends StatelessWidget {
  const _AttachmentGrid({required this.attachments, required this.canRemove});

  final List<MediaAttachment> attachments;
  final bool canRemove;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final attachment in attachments)
          Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: attachment.type == MediaType.image
                    ? Image.file(
                        File(attachment.path),
                        fit: BoxFit.cover,
                        cacheWidth: 300,
                      )
                    : const ColoredBox(
                        color: Colors.black12,
                        child: Icon(Icons.play_circle_outline, size: 40),
                      ),
              ),
              if (canRemove)
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton.filledTonal(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Remove',
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: () => context.read<FeedbackFlowBloc>().add(
                      MediaRemoved(attachment),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
