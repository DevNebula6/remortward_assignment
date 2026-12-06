import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/pad_colors.dart';
import '../../../../core/widgets/report_sheet.dart';
import '../../../../core/widgets/step_meter.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/feedback_media.dart';
import '../bloc/feedback_flow_bloc.dart';
import '../widgets/desk_bars.dart';
import 'thank_you_page.dart';

/// Sheet 3: attach evidence, then file the report.
class MediaCollectionPage extends StatefulWidget {
  const MediaCollectionPage({super.key});

  @override
  State<MediaCollectionPage> createState() => _MediaCollectionPageState();
}

class _MediaCollectionPageState extends State<MediaCollectionPage>
    with SingleTickerProviderStateMixin {
  /// The filed sheet ripping off the pad along its perforation.
  late final _tear = AnimationController(vsync: this, duration: AppMotion.tear);

  @override
  void dispose() {
    _tear.dispose();
    super.dispose();
  }

  void _submit() {
    final owner = context.read<AuthBloc>().state.user;
    if (owner == null) return;
    context.read<FeedbackFlowBloc>().add(
      FeedbackSubmitted(ownerName: owner.displayName, ownerEmail: owner.email),
    );
  }

  Future<void> _onFiled(FeedbackFlowState state) async {
    final navigator = Navigator.of(context);
    final reduced = AppMotion.reduced(context);
    HapticFeedback.lightImpact();
    if (!reduced) await _tear.forward();
    if (!mounted) return;
    navigator.pushAndRemoveUntil(
      ThankYouPage.route(
        userName: state.user?.name ?? '',
        reportNumber: state.lastReportId,
        summary: state.title,
        reducedMotion: reduced,
      ),
      (route) => route.isFirst,
    );
  }

  void _onStateChanged(BuildContext context, FeedbackFlowState state) {
    if (state.status == SubmissionStatus.success) {
      _onFiled(state);
    } else if (state.errorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
    }
  }

  Widget _tearingSheet(BuildContext context, Widget sheet) {
    return AnimatedBuilder(
      animation: _tear,
      child: sheet,
      builder: (context, child) {
        final t = AppMotion.exit.transform(_tear.value);
        final lift = MediaQuery.sizeOf(context).height * 1.1;
        return Transform(
          alignment: Alignment.topRight,
          transform: Matrix4.translationValues(0, -lift * t, 0)
            ..rotateZ(-0.07 * t),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FeedbackFlowBloc, FeedbackFlowState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status || prev.errorMessage != curr.errorMessage,
      listener: _onStateChanged,
      builder: (context, state) {
        final submitting = state.status == SubmissionStatus.submitting;
        final busy = submitting || state.status == SubmissionStatus.success;
        final count = state.attachments.length;

        return PopScope(
          canPop: !busy,
          child: ReportScreen(
            deskBar: const FlowDeskBar(),
            masthead: const StepMeter(step: 3),
            title: 'Show us the problem',
            subtitle:
                'Add screenshots, photos or short videos. This step is '
                'optional.',
            sheetBuilder: _tearingSheet,
            footer: FilledButton(
              // Stays inked while filing; taps are ignored instead.
              onPressed: () {
                if (!busy && !state.isPicking) _submit();
              },
              child: submitting ? const _Filing() : const Text('Submit report'),
            ),
            children: [
              Row(
                children: [
                  _AttachAction(
                    icon: Icons.photo_library_outlined,
                    label: 'Gallery',
                    source: MediaPickSource.gallery,
                    enabled: state.canAddMedia && !busy,
                  ),
                  const SizedBox(width: 8),
                  _AttachAction(
                    icon: Icons.photo_camera_outlined,
                    label: 'Photo',
                    source: MediaPickSource.cameraPhoto,
                    enabled: state.canAddMedia && !busy,
                  ),
                  const SizedBox(width: 8),
                  _AttachAction(
                    icon: Icons.videocam_outlined,
                    label: 'Video',
                    source: MediaPickSource.cameraVideo,
                    enabled: state.canAddMedia && !busy,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (state.isPicking) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 16),
              ],
              if (count == 0)
                const _EmptyEvidence()
              else ...[
                Text(
                  '$count of ${FeedbackFlowBloc.maxAttachments} attached',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 10),
                _AttachmentGrid(
                  attachments: state.attachments,
                  canRemove: !busy,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Filing extends StatelessWidget {
  const _Filing();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onPrimary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2, color: color),
        ),
        const SizedBox(width: 12),
        const Text('Filing report…'),
      ],
    );
  }
}

/// One of the three ways to add evidence, drawn as a ruled form box.
class _AttachAction extends StatelessWidget {
  const _AttachAction({
    required this.icon,
    required this.label,
    required this.source,
    required this.enabled,
  });

  final IconData icon;
  final String label;
  final MediaPickSource source;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = PadColors.of(context);
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppTheme.radius)),
    );

    return Expanded(
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Material(
          color: pad.paper,
          shape: shape.copyWith(side: BorderSide(color: pad.rule)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled
                ? () => context.read<FeedbackFlowBloc>().add(
                    MediaPickRequested(source),
                  )
                : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 88),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 4,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: theme.colorScheme.onSurface),
                    const SizedBox(height: 8),
                    Text(label, style: theme.textTheme.labelLarge),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyEvidence extends StatelessWidget {
  const _EmptyEvidence();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = PadColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: pad.ruleSoft),
        borderRadius: const BorderRadius.all(Radius.circular(AppTheme.radius)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline,
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Nothing attached yet. A screenshot of the problem on screen '
              'helps the most.',
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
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
          _AttachmentTile(
            key: ValueKey(attachment.path),
            attachment: attachment,
            canRemove: canRemove,
          ),
      ],
    );
  }
}

class _AttachmentTile extends StatelessWidget {
  const _AttachmentTile({
    super.key,
    required this.attachment,
    required this.canRemove,
  });

  final MediaAttachment attachment;
  final bool canRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = PadColors.of(context);
    final isVideo = attachment.type == MediaType.video;
    final duration = AppMotion.reduced(context)
        ? Duration.zero
        : AppMotion.medium;

    final tile = Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.all(
            Radius.circular(AppTheme.radius),
          ),
          child: isVideo
              ? ColoredBox(
                  color: theme.colorScheme.scrim.withValues(alpha: 0.82),
                  child: Icon(
                    Icons.play_circle_outline,
                    size: 36,
                    color: Colors.white,
                  ),
                )
              : Image.file(
                  File(attachment.path),
                  fit: BoxFit.cover,
                  cacheWidth: 360,
                  semanticLabel: 'Attached photo',
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: pad.inkWash,
                    child: Icon(Icons.broken_image_outlined, color: pad.rule),
                  ),
                ),
        ),
        if (isVideo)
          Positioned(
            left: 8,
            bottom: 6,
            child: Text(
              'Video',
              style: theme.textTheme.labelMedium?.copyWith(color: Colors.white),
            ),
          ),
        if (canRemove)
          Positioned(
            top: 2,
            right: 2,
            child: IconButton(
              tooltip: 'Remove',
              style: IconButton.styleFrom(
                backgroundColor: theme.colorScheme.scrim.withValues(
                  alpha: 0.55,
                ),
                foregroundColor: Colors.white,
                minimumSize: const Size(28, 28),
                fixedSize: const Size(28, 28),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              iconSize: 16,
              icon: const Icon(Icons.close),
              onPressed: () => context.read<FeedbackFlowBloc>().add(
                MediaRemoved(attachment),
              ),
            ),
          ),
      ],
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: AppMotion.enter,
      child: tile,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
      ),
    );
  }
}
