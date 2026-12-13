import 'package:cached_network_image/cached_network_image.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../data/link_metadata.dart';
import '../../domain/markdown_segments.dart';
import 'markdown_links.dart';

/// A link alone on its line, as a card instead of a naked URL. A video gets
/// its thumbnail and title (a static image URL and the oEmbed document, no
/// player); any other page a compact row, with the page's own title and a
/// small picture when its `<head>` has them.
class LinkCard extends ConsumerWidget {
  const LinkCard({required this.target, super.key});

  final LinkTarget target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final subtitle = target.isVideo
        ? l10n.chatJoinDot(l10n.chatLinkYouTube, target.host)
        : target.host;
    void open() => MarkdownLinks.open(context, target.url);
    final oEmbed = target.oEmbedUri;
    final page = oEmbed == null
        ? ref.watch(linkPreviewProvider(Uri.parse(target.url))).value
        : null;
    final title =
        (oEmbed == null
            ? page?.title
            : ref.watch(linkTitleProvider(oEmbed)).value) ??
        target.fallbackTitle;
    final card = Padding(
      padding: EdgeInsets.symmetric(vertical: context.spacing.xs),
      // One link for assistive technology, named by what it shows now.
      child: Semantics(
        link: true,
        label: title,
        onTap: open,
        excludeSemantics: true,
        child: AppSurface(
          borderRadius: BorderRadius.circular(context.radii.md),
          clip: true,
          // Ink over the thumbnail, which would hide it from under.
          child: TapInk(
            onTap: open,
            child: target.isVideo
                ? _VideoCard(title: title, subtitle: subtitle, target: target)
                : _GenericCard(
                    title: title,
                    subtitle: subtitle,
                    picture: page?.image?.toString(),
                  ),
          ),
        ),
      ),
    );
    if (!target.isVideo) return card;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: context.spacing.videoCardMaxWidth,
        ),
        child: card,
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  const _VideoCard({
    required this.title,
    required this.subtitle,
    required this.target,
  });

  final String title;
  final String subtitle;
  final LinkTarget target;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: context.spacing.mediaAspect,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: colors.toolSurface),
              CachedNetworkImage(
                imageUrl: target.thumbnailUrl!,
                fit: BoxFit.cover,
                // A missing thumbnail must not leave a hole: the play badge
                // still identifies the card.
                errorWidget: (context, _, _) => const SizedBox.shrink(),
                placeholder: (context, _) => const SizedBox.shrink(),
              ),
              // A solid dark badge: the translucent scrim would let a bright
              // thumbnail wash out the white glyph.
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.scrimSolid,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(spacing.sm),
                    child: Icon(
                      CupertinoIcons.play_fill,
                      size: spacing.xl,
                      color: colors.onScrim,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.all(spacing.md),
          child: _Caption(title: title, subtitle: subtitle),
        ),
      ],
    );
  }
}

class _GenericCard extends StatelessWidget {
  const _GenericCard({
    required this.title,
    required this.subtitle,
    this.picture,
  });

  final String title;
  final String subtitle;

  /// The page's own picture, in place of the link glyph.
  final String? picture;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final glyph = Icon(
      CupertinoIcons.link,
      size: spacing.lg,
      color: context.colors.textTertiary,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: spacing.minTouch),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.md,
          vertical: spacing.sm,
        ),
        child: Row(
          children: [
            if (picture case final picture?)
              ClipRSuperellipse(
                borderRadius: BorderRadius.circular(context.radii.sm),
                child: CachedNetworkImage(
                  imageUrl: picture,
                  width: spacing.linkThumbnail,
                  height: spacing.linkThumbnail,
                  fit: BoxFit.cover,
                  errorWidget: (context, _, _) => glyph,
                  placeholder: (context, _) =>
                      SizedBox.square(dimension: spacing.linkThumbnail),
                ),
              )
            else
              glyph,
            SizedBox(width: spacing.sm),
            Expanded(
              child: _Caption(title: title, subtitle: subtitle),
            ),
            Icon(
              CupertinoIcons.arrow_up_right_square,
              size: spacing.lg,
              color: context.colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.bodyMedium,
        ),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: (theme.bodySmall ?? const TextStyle()).copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
