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
/// [SliverPersistentHeader] inside a [NestedScrollView] hands its
/// `shrinkOffset` to the header on layout, so the body's content is never
/// rebuilt by scrolling. [body] should contain one vertical scrollable
/// that uses the primary scroll controller (a plain `ListView` does); a
/// body with nothing to scroll leaves the title expanded.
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
    required this.body,
    this.subtitle,
    this.actions = const <Widget>[],
    this.showBack = false,
    this.backLabel,
    this.onBack,
    this.titleInset = AppSpacing.space4,
  });

  final String title;
  final String? subtitle;
  final Widget body;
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
    return NestedScrollView(
      headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) => [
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
      ],
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: w.body,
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
