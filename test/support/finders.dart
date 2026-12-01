// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Finds [RawTooltip] or [Tooltip] widgets with the given `message`.
///
/// ## Sample code
///
/// ```dart
/// expect(findByTooltip('Back'), findsOneWidget);
/// expect(findByTooltip(RegExp('Back.*')), findsNWidgets(2));
/// ```
///
/// If the `skipOffstage` argument is true (the default), then this skips
/// nodes that are [Offstage] or that are from inactive [Route]s.
///
/// Copied from material_ui's own tests (flutter/packages). flutter_test's
/// `find.byTooltip` checks the SDK's Tooltip, so it misses material_ui's.
/// Delete this once flutter_test moves to material_ui:
/// https://github.com/flutter/flutter/issues/186966
Finder findByTooltip(Pattern message, {bool skipOffstage = true}) {
  return find.byWidgetPredicate((Widget widget) {
    // Compare RawTooltip's semantics tooltip with the given message.
    // However, Tooltip's message needs to be checked directly if:
    // 1. Tooltip.excludeFromSemantics is true, since in this case Tooltip
    //    provides no semantics tooltip to the underlying RawTooltip.
    // 2. Tooltip.message and Tooltip.richMessage are empty, since in this
    //    case no RawTooltip is created.
    if (widget is Tooltip) {
      final String tooltipMessage = widget.message ?? widget.richMessage!.toPlainText();
      if ((widget.excludeFromSemantics ?? false) || tooltipMessage.isEmpty) {
        return message is RegExp ? message.hasMatch(tooltipMessage) : tooltipMessage == message;
      }
    }
    return widget is RawTooltip &&
        (message is RegExp
            ? message.hasMatch(widget.semanticsTooltip ?? '')
            : widget.semanticsTooltip == message);
  }, skipOffstage: skipOffstage);
}
