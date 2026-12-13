// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import 'book_page_config.dart';

/// A swipeable page-by-page book viewer widget.
///
/// Pages are rendered inside an [AspectRatio] box governed by the
/// [BookPageConfig]. When [twoPageSpread] is `true` the pages are grouped
/// pairwise into spreads, so each "page" of the underlying [PageView] shows
/// two book pages side by side. [onPageChanged] always reports the first page
/// index of the visible spread.
class BookFlipViewer extends StatefulWidget {
  /// Creates a [BookFlipViewer].
  const BookFlipViewer({
    required this.pages,
    this.config = const BookPageConfig(),
    this.onPageChanged,
    this.scrollDirection = Axis.horizontal,
    this.physics,
    this.initialPage = 0,
    this.controller,
    this.twoPageSpread = false,
    super.key,
  });

  /// Widgets to render as book pages.
  final List<Widget> pages;

  /// Visual configuration for each page.
  final BookPageConfig config;

  /// Called when the active page index changes.
  ///
  /// The reported index is the first page index of the visible spread, i.e.
  /// the raw page-view index multiplied by `2` when [twoPageSpread] is
  /// enabled.
  final ValueChanged<int>? onPageChanged;

  /// Scrolling direction of the page view.
  final Axis scrollDirection;

  /// How the page view should respond to user input.
  final ScrollPhysics? physics;

  /// Page index shown when the widget is first built.
  final int initialPage;

  /// An optional caller-owned [PageController].
  ///
  /// If `null`, an internal controller is created with [initialPage] and
  /// disposed together with this widget's state.
  final PageController? controller;

  /// Whether pages are grouped pairwise into two-page spreads.
  ///
  /// When `true`, spread `i` displays pages `2i` and `2i+1` in a [Row]. An
  /// odd trailing page is rendered alone.
  final bool twoPageSpread;

  @override
  State<BookFlipViewer> createState() => _BookFlipViewerState();
}

class _BookFlipViewerState extends State<BookFlipViewer> {
  PageController? _internalController;

  /// The controller driving the [PageView]: the caller-owned one when
  /// provided, otherwise the internally created one.
  PageController get _controller =>
      widget.controller ?? (_internalController ??= _createController());

  bool get _ownsController => widget.controller == null;

  PageController _createController() {
    return PageController(
      initialPage:
          widget.twoPageSpread ? widget.initialPage ~/ 2 : widget.initialPage,
    );
  }

  @override
  void dispose() {
    if (_ownsController) {
      _internalController?.dispose();
    }
    super.dispose();
  }

  int get _pageCount {
    if (!widget.twoPageSpread) {
      return widget.pages.length;
    }
    return (widget.pages.length + 1) ~/ 2;
  }

  void _handlePageChanged(int rawIndex) {
    final firstPageIndex = widget.twoPageSpread ? rawIndex * 2 : rawIndex;
    widget.onPageChanged?.call(firstPageIndex);
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: widget.config.aspectRatio,
      child: PageView.builder(
        controller: _controller,
        scrollDirection: widget.scrollDirection,
        physics: widget.physics,
        itemCount: _pageCount,
        onPageChanged: _handlePageChanged,
        itemBuilder: (context, index) {
          if (!widget.twoPageSpread) {
            return _buildPage(widget.pages[index]);
          }
          final first = index * 2;
          final second = index * 2 + 1;
          final pageChildren = <Widget>[
            _buildPage(widget.pages[first]),
            if (second < widget.pages.length) _buildPage(widget.pages[second]),
          ];
          return Row(
            children: [
              for (final page in pageChildren) Expanded(child: page),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPage(Widget page) {
    return Container(
      padding: widget.config.padding,
      color: widget.config.backgroundColor,
      child: page,
    );
  }
}
