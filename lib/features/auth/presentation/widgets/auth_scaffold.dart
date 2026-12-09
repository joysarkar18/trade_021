import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'golden_wave_background.dart';

class _AuthScaffoldScope extends InheritedWidget {
  final VoidCallback ensureActionVisible;

  const _AuthScaffoldScope({
    required this.ensureActionVisible,
    required super.child,
  });

  @override
  bool updateShouldNotify(_AuthScaffoldScope oldWidget) => false;
}

/// Shared scaffold for auth screens that keeps the bottom golden waves fixed
/// to the viewport bottom and smoothly scrolls the primary action button above
/// the keyboard without reparenting or jumping widgets.
class AuthScaffold extends StatefulWidget {
  final Widget child;
  final GlobalKey? actionButtonKey;
  final EdgeInsetsGeometry padding;

  const AuthScaffold({
    super.key,
    required this.child,
    this.actionButtonKey,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
  });

  static void ensureActionVisible(BuildContext context) {
    context
        .getInheritedWidgetOfExactType<_AuthScaffoldScope>()
        ?.ensureActionVisible();
  }

  @override
  State<AuthScaffold> createState() => _AuthScaffoldState();
}

class _AuthScaffoldState extends State<AuthScaffold>
    with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _viewportKey = GlobalKey();
  double _lastBottomInset = 0;
  bool _postFrameScheduled = false;
  bool _animateNextAdjust = false;
  Timer? _settledTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    FocusManager.instance.addListener(_onPrimaryFocusChanged);
  }

  @override
  void dispose() {
    _settledTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    FocusManager.instance.removeListener(_onPrimaryFocusChanged);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (!mounted) return;
    _settledTimer?.cancel();
    _settledTimer = Timer(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      if (MediaQuery.viewInsetsOf(context).bottom > 0) {
        _scheduleAdjust(animate: true);
      }
    });
  }

  void _onPrimaryFocusChanged() {
    if (!mounted) return;
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      _scheduleAdjust(animate: true);
    }
  }

  void _ensureVisibleFromChild() {
    if (!mounted) return;
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      _scheduleAdjust(animate: true);
    }
  }

  void _scheduleAdjust({required bool animate}) {
    _animateNextAdjust = _animateNextAdjust || animate;
    if (_postFrameScheduled) return;
    _postFrameScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _postFrameScheduled = false;
      final shouldAnimate = _animateNextAdjust;
      _animateNextAdjust = false;
      _adjustScrollForActionButton(animate: shouldAnimate);
    });
  }

  void _adjustScrollForActionButton({required bool animate}) {
    if (!mounted || !_scrollController.hasClients) return;
    if (MediaQuery.viewInsetsOf(context).bottom <= 0) return;

    final actionContext = widget.actionButtonKey?.currentContext;
    final viewportContext = _viewportKey.currentContext;
    if (actionContext == null || viewportContext == null) return;

    final actionBox = actionContext.findRenderObject() as RenderBox?;
    final viewportBox = viewportContext.findRenderObject() as RenderBox?;
    if (actionBox == null ||
        viewportBox == null ||
        !actionBox.hasSize ||
        !viewportBox.hasSize) {
      return;
    }

    final viewportHeight = viewportBox.size.height;
    final actionBottom = actionBox
            .localToGlobal(
              Offset(0, actionBox.size.height),
              ancestor: viewportBox,
            )
            .dy +
        12;

    if (actionBottom <= viewportHeight) return;

    var maxAllowedScroll = double.infinity;
    final focusContext = FocusManager.instance.primaryFocus?.context;
    final focusBox = focusContext?.findRenderObject() as RenderBox?;
    if (focusBox != null && focusBox.hasSize) {
      final focusedTop =
          focusBox.localToGlobal(Offset.zero, ancestor: viewportBox).dy;
      maxAllowedScroll = math.max(0.0, focusedTop - 8.0);
    }

    final delta = math.min(actionBottom - viewportHeight, maxAllowedScroll);
    if (delta <= 0.5) return;

    final position = _scrollController.position;
    final targetOffset = (position.pixels + delta)
        .clamp(position.minScrollExtent, position.maxScrollExtent);

    if ((targetOffset - position.pixels).abs() <= 0.5) return;

    if (animate) {
      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
      );
    } else {
      _scrollController.jumpTo(targetOffset);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final effectiveBottom = math.max(bottomInset, safeBottom);

    if (bottomInset != _lastBottomInset) {
      final growing = bottomInset > _lastBottomInset;
      _lastBottomInset = bottomInset;
      if (growing && bottomInset > 0) {
        _scheduleAdjust(animate: false);
      } else if (bottomInset == 0) {
        _settledTimer?.cancel();
      }
    }

    return _AuthScaffoldScope(
      ensureActionVisible: _ensureVisibleFromChild,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: colors.background,
          // Keep the background stack full-height so waves stay anchored at the bottom.
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              const Positioned.fill(
                child: GoldenWaveBackground(),
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.only(bottom: effectiveBottom),
                  child: LayoutBuilder(
                    key: _viewportKey,
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        controller: _scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: widget.padding,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: widget.child,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
