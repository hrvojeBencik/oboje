import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import 'app_large_title_header.dart';

/// A screen body under a large title that collapses on scroll, the way iOS
/// large titles do (LargeTitleHeader README: "As content scrolls the title
/// collapses into the bar in `label` weight").
///
/// The pinned bar holds [leading] (or the back link when [showBack]) and
/// [actions], which stay put and tappable. The [title] in `display` sits
/// under the bar and scrolls away with the content; a compact, centred
/// copy in `label` weight fades into the bar as the large one leaves, and
/// a hairline appears under the bar once the title has collapsed. Pulling
/// down past the top stretches the large title slightly (on platforms
/// whose scroll physics overscroll).
///
/// Everything is driven by the scroll offset: a pinned
/// [SliverPersistentHeader] hands its `shrinkOffset` to the header on
/// layout, so the content is never rebuilt by scrolling. The header and
/// the content [slivers] live in ONE [CustomScrollView], so a drag-to-
/// reorder (`SliverReorderableList`), its auto-scroll and the collapsing
/// header all belong to the same scrollable; there is no nested scroll
/// coordination to fight the drag. Content that does not overflow leaves
/// the title expanded.
///
/// The bar adds the top safe area itself, so the screen must not wrap this
/// in a top `SafeArea`; it reads `MediaQuery.paddingOf`, which the shell
/// already trims when its sync status bar has consumed the inset.
///
/// With Reduce Motion the collapse still follows the finger (it is user
/// driven) but the fades are linear, with no easing.
class AppLargeTitleScrollView extends StatefulWidget {
  const AppLargeTitleScrollView({
    super.key,
    required this.title,
    required this.slivers,
    this.subtitle,
    this.actions = const <Widget>[],
    this.showBack = false,
    this.backLabel,
    this.onBack,
    this.titleInset = AppSpacing.space4,
  });

  /// A body that is a single box widget (a loading skeleton, an empty
  /// state, a short column): it fills the space under the title and
  /// scrolls with it when taller.
  AppLargeTitleScrollView.box({
    Key? key,
    required String title,
    required Widget body,
    String? subtitle,
    List<Widget> actions = const <Widget>[],
    bool showBack = false,
    String? backLabel,
    VoidCallback? onBack,
    double titleInset = AppSpacing.space4,
  }) : this(
         key: key,
         title: title,
         subtitle: subtitle,
         actions: actions,
         showBack: showBack,
         backLabel: backLabel,
         onBack: onBack,
         titleInset: titleInset,
         slivers: [SliverFillRemaining(hasScrollBody: false, child: body)],
       );

  final String title;
  final String? subtitle;

  /// The content, in order, under the pinned header.
  final List<Widget> slivers;
  final List<Widget> actions;
  final bool showBack;
  final String? backLabel;
  final VoidCallback? onBack;

  /// Side inset of the title, the subtitle and the bar.
  final double titleInset;

  /// Share of the large title's height over which it fades out, from the
  /// start of the collapse.
  static const double _largeFadeShare = 0.6;

  @override
  State<AppLargeTitleScrollView> createState() =>
      _AppLargeTitleScrollViewState();
}

class _AppLargeTitleScrollViewState extends State<AppLargeTitleScrollView> {
  /// How far the body is pulled past its top, in px; drives the stretch of
  /// the large title. Only the title listens, so no body content rebuilds.
  final ValueNotifier<double> _stretch = ValueNotifier<double>(0);

  @override
  void dispose() {
    _stretch.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis == Axis.vertical) {
      _stretch.value = math.max(0, -n.metrics.pixels);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final AppLargeTitleScrollView w = widget;
    final String title = w.title;
    final String? subtitle = w.subtitle;
    final double topInset = MediaQuery.paddingOf(context).top;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final double largeHeight =
        _measure(context.textStyles.display, scaler) +
        (subtitle == null
            ? 0
            : AppSpacing.space1 +
                  _measure(context.textStyles.caption, scaler)) +
        AppSpacing.space2;
    final TargetPlatform platform = Theme.of(context).platform;
    final bool apple =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: CustomScrollView(
        // Only iOS overscrolls (the title stretch); elsewhere content that
        // fits stays put.
        physics: apple ? const _TitleBouncePhysics() : null,
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: _LargeTitleDelegate(
              title: title,
              subtitle: subtitle,
              actions: w.actions,
              showBack: w.showBack,
              backLabel: w.backLabel,
              onBack: w.onBack,
              inset: w.titleInset,
              topInset: topInset,
              largeHeight: largeHeight,
              reduceMotion: AppMotion.reduceMotion(context),
              stretch: _stretch,
              colors: context.colors,
              largeStyle: context.textStyles.display,
              subtitleStyle: context.textStyles.caption,
              compactStyle: context.textStyles.label,
            ),
          ),
          ...w.slivers,
        ],
      ),
    );
  }

  static double _measure(TextStyle style, TextScaler scaler) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: 'Hg', style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final double height = painter.height;
    painter.dispose();
    return height;
  }
}

/// iOS bounce for the title stretch: always scrollable at the top, but
/// content that does not overflow cannot be dragged past its end, so the
/// pinned header never collapses (nor does a reorder's auto-scroll move it).
class _TitleBouncePhysics extends BouncingScrollPhysics {
  const _TitleBouncePhysics({super.parent});

  @override
  _TitleBouncePhysics applyTo(ScrollPhysics? ancestor) =>
      _TitleBouncePhysics(parent: buildParent(ancestor));

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) => true;

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    final bool fits = position.maxScrollExtent <= position.minScrollExtent;
    if (fits && value > position.pixels && position.pixels >= 0) {
      return value - position.pixels;
    }
    return super.applyBoundaryConditions(position, value);
  }
}

class _LargeTitleDelegate extends SliverPersistentHeaderDelegate {
  const _LargeTitleDelegate({
    required this.title,
    required this.subtitle,
    required this.actions,
    required this.showBack,
    required this.backLabel,
    required this.onBack,
    required this.inset,
    required this.topInset,
    required this.largeHeight,
    required this.reduceMotion,
    required this.stretch,
    required this.colors,
    required this.largeStyle,
    required this.subtitleStyle,
    required this.compactStyle,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showBack;
  final String? backLabel;
  final VoidCallback? onBack;
  final double inset;
  final double topInset;
  final double largeHeight;
  final bool reduceMotion;
  final ValueListenable<double> stretch;
  final AppColorTokens colors;
  final TextStyle largeStyle;
  final TextStyle subtitleStyle;
  final TextStyle compactStyle;

  double get _barHeight => topInset + AppSizing.tapTarget;

  @override
  double get minExtent => _barHeight;

  @override
  double get maxExtent => _barHeight + largeHeight;

  @override
  bool shouldRebuild(covariant _LargeTitleDelegate oldDelegate) => true;

  double _ease(double t) =>
      reduceMotion ? t : AppMotion.easeStandard.transform(t);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final double collapse = shrinkOffset.clamp(0, largeHeight);
    final double progress = largeHeight == 0 ? 1 : collapse / largeHeight;
    const double fadeShare = AppLargeTitleScrollView._largeFadeShare;
    final double largeOpacity = _ease((1 - progress / fadeShare).clamp(0, 1));
    final double compactOpacity = _ease(
      ((progress - fadeShare) / (1 - fadeShare)).clamp(0, 1),
    );
    final double lineOpacity = progress >= 1 ? 1 : 0;

    return ClipRect(
      child: Stack(
        children: [
          Positioned(
            key: const Key('appLargeTitleBlock'),
            left: inset,
            right: inset,
            top: _barHeight - collapse,
            height: largeHeight,
            child: IgnorePointer(
              child: Opacity(
                opacity: largeOpacity,
                child: ValueListenableBuilder<double>(
                  valueListenable: stretch,
                  builder:
                      (BuildContext context, double pulled, Widget? child) =>
                          Transform.scale(
                            scale: 1 + (pulled / 240).clamp(0, 1) * 0.1,
                            alignment: Alignment.topLeft,
                            child: child,
                          ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        key: const Key('appLargeTitle'),
                        style: largeStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: AppSpacing.space1,
                          ),
                          child: Text(subtitle!, style: subtitleStyle),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: _barHeight,
            child: DecoratedBox(
              key: const Key('appLargeTitleBar'),
              decoration: BoxDecoration(
                color: colors.bg,
                border: Border(
                  bottom: BorderSide(
                    color: colors.line.withValues(alpha: lineOpacity),
                    width: AppSizing.hairline,
                  ),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(top: topInset),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizing.tapTarget * 2,
                      ),
                      // Not built at all until it starts to show, so the
                      // expanded state carries one copy of the title.
                      child: compactOpacity == 0
                          ? const SizedBox.shrink()
                          : IgnorePointer(
                              child: Opacity(
                                opacity: compactOpacity,
                                child: Text(
                                  title,
                                  key: const Key('appCompactTitle'),
                                  style: compactStyle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: math.max(0, inset - AppSpacing.space2),
                      ),
                      child: Row(
                        children: [
                          if (showBack)
                            AppLargeTitleBackLink(
                              label: backLabel,
                              onBack: onBack,
                            ),
                          const Spacer(),
                          ...actions,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
