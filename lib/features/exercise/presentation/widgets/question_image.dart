import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../../data/questions_repository.dart';

/// A question's picture, from the public question-images bucket.
///
/// Shows a fixed-height box while loading (so the layout does not jump),
/// fades the image in, and falls back to a message with a retry button when
/// the picture cannot be loaded (offline, missing object, local mode).
///
/// Caching: Flutter's in-memory image cache keeps pictures for the session
/// and the bucket sends a one day Cache-Control. There is no disk cache, so a
/// cold start fetches again. Call [precacheQuestionImage] for the next
/// question to avoid a visible load.
class QuestionImage extends ConsumerStatefulWidget {
  const QuestionImage({super.key, required this.path, this.height = 200});
  final String path;
  final double height;

  @override
  ConsumerState<QuestionImage> createState() => _QuestionImageState();
}

class _QuestionImageState extends ConsumerState<QuestionImage> {
  int _attempt = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final url = ref.watch(questionsRepositoryProvider).imageUrl(widget.path);
    Widget box(Widget child) => Container(
          height: widget.height,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: OmegaPalette.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: OmegaPalette.border),
          ),
          child: child,
        );
    Widget failed() => box(Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.broken_image_outlined,
                color: OmegaPalette.slate, size: 28),
            const SizedBox(height: 6),
            Text(l.qiLoadFailed,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: OmegaPalette.slate)),
            TextButton(
                onPressed: () => setState(() => _attempt++),
                child: Text(l.qiRetry)),
          ],
        ));
    if (url == null) return failed();
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        url,
        key: ValueKey('$url#$_attempt'),
        height: widget.height,
        width: double.infinity,
        fit: BoxFit.contain,
        semanticLabel: l.qiSemantic,
        frameBuilder: (context, child, frame, sync) => sync
            ? child
            : AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 250),
                child: child),
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : box(const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 3))),
        errorBuilder: (context, error, stack) => failed(),
      ),
    );
  }
}

/// Warms the image cache for a question picture. Safe to call with an empty
/// path or in local mode (it does nothing).
Future<void> precacheQuestionImage(
    BuildContext context, WidgetRef ref, String path) async {
  final url = ref.read(questionsRepositoryProvider).imageUrl(path);
  if (url == null) return;
  try {
    await precacheImage(NetworkImage(url), context);
  } catch (_) {}
}
