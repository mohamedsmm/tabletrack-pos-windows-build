import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

Future<ui.Image> renderWidgetImage(Widget widget, {required double width}) async {
  final dispatcher = WidgetsBinding.instance.platformDispatcher;
  final boundary = RenderRepaintBoundary();
  final view = RenderView(
    view: dispatcher.implicitView ?? dispatcher.views.first,
    child: boundary,
    configuration: ViewConfiguration(
      // The height is left open so the paper is as long as its content.
      logicalConstraints: BoxConstraints(minWidth: width, maxWidth: width, maxHeight: 30000),
      devicePixelRatio: 1,
    ),
  );
  final pipeline = PipelineOwner()..rootNode = view;
  view.prepareInitialFrame();
  final focus = FocusManager();
  final build = BuildOwner(focusManager: focus);
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: MediaQuery(data: const MediaQueryData(), child: widget),
  ).attachToRenderTree(build);
  try {
    build.buildScope(root);
    build.finalizeTree();
    pipeline
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
    return await boundary.toImage(pixelRatio: 1);
  } finally {
    build.buildScope(root, () => root.update(RenderObjectToWidgetAdapter<RenderBox>(container: boundary)));
    build.finalizeTree();
    focus.dispose();
  }
}

// SUMMARY
// Draws a widget off screen at a fixed width and returns it as an image, as tall as the widget's content,
// so a designed paper can be printed exactly as it is laid out.
