import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/bidi_text.dart';
import '../../../../core/utils/l10n_ext.dart';

/// The composer's text field: bare inside the composer's pill, one line
/// growing to [AppConfig.maxComposerLines], then scrolling. It takes a
/// picture as well as text: from the keyboard (Android's image insertion),
/// and from the clipboard when it holds no text (Paste in the field's menu,
/// Ctrl/Cmd+V).
class ComposerField extends StatelessWidget {
  const ComposerField({
    required this.controller,
    required this.focusNode,
    required this.botName,
    required this.enabled,
    required this.onPastePicture,
    required this.onPictureInserted,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;

  /// Named in the hint.
  final String botName;
  final bool enabled;

  /// Paste found no text: the clipboard may hold a picture.
  final VoidCallback onPastePicture;

  /// The keyboard gave a picture.
  final ValueChanged<KeyboardInsertedContent> onPictureInserted;

  /// The field's own menu, plus Paste for a clipboard without text (the
  /// field offers Paste only for text). On iOS the system menu.
  Widget _menu(BuildContext context, EditableTextState field) {
    final picture = field.clipboardStatus.value != ClipboardStatus.pasteable;
    void paste() {
      field.hideToolbar();
      onPastePicture();
    }

    if (SystemContextMenu.isSupportedByField(field)) {
      return SystemContextMenu.editableText(
        editableTextState: field,
        items: [
          ...SystemContextMenu.getDefaultItems(field),
          if (picture)
            IOSSystemContextMenuItemCustom(
              title: MaterialLocalizations.of(context).pasteButtonLabel,
              onPressed: paste,
            ),
        ],
      );
    }
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: field.contextMenuAnchors,
      buttonItems: [
        ...field.contextMenuButtonItems,
        if (picture)
          ContextMenuButtonItem(
            type: ContextMenuButtonType.paste,
            onPressed: paste,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final body = Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
    const none = InputBorder.none;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: spacing.minTouch),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: spacing.xs),
          // A stable id for UI tests (Android resource id, iOS accessibility
          // identifier): the hint is gone once a draft holds words.
          child: Semantics(
            identifier: 'composer',
            child: Actions(
              actions: {
                PasteTextIntent: _PastePictureWithoutText(onPastePicture),
              },
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                enabled: enabled,
                minLines: 1,
                // Then it scrolls instead of pushing the conversation away.
                maxLines: AppConfig.maxComposerLines,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                textCapitalization: TextCapitalization.sentences,
                // The UI is English: a Persian message must say its direction.
                textDirection: directionOf(controller.text),
                cursorColor: colors.accent,
                style: body.copyWith(color: colors.textPrimary),
                decoration: InputDecoration(
                  border: none,
                  enabledBorder: none,
                  focusedBorder: none,
                  disabledBorder: none,
                  errorBorder: none,
                  isCollapsed: true,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                  hintText: context.l10n.chatPlaceholder(botName),
                  hintMaxLines: 1,
                  hintStyle: body.copyWith(color: colors.textTertiary),
                ),
                contextMenuBuilder: _menu,
                contentInsertionConfiguration: ContentInsertionConfiguration(
                  onContentInserted: onPictureInserted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ctrl/Cmd+V: the field's own paste for text, else [onPicture].
class _PastePictureWithoutText extends ContextAction<PasteTextIntent> {
  _PastePictureWithoutText(this.onPicture);

  final VoidCallback onPicture;

  @override
  Object? invoke(PasteTextIntent intent, [BuildContext? context]) {
    final paste = callingAction;
    unawaited(
      Clipboard.hasStrings().then((text) {
        if (!text) return onPicture();
        if (context != null && !context.mounted) return;
        if (paste is ContextAction<PasteTextIntent>) {
          paste.invoke(intent, context);
        } else {
          paste?.invoke(intent);
        }
      }),
    );
    return null;
  }
}
