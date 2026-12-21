import 'package:flutter/material.dart';

/// Telefon (<600dp) ve tablet (>=600dp) ekran genişliklerine uyumlu
/// sarmalayıcı iskele bileşeni.
class ResponsiveScaffold extends StatelessWidget {
  const ResponsiveScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.navigationRail,
    this.maxContentWidth = 960,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Widget? navigationRail;
  final double maxContentWidth;

  static const double tabletBreakpoint = 600;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final isTablet = constraints.maxWidth >= tabletBreakpoint;

        return Scaffold(
          appBar: appBar,
          floatingActionButton: floatingActionButton,
          bottomNavigationBar: isTablet ? null : bottomNavigationBar,
          body: SafeArea(
            child: Row(
              children: <Widget>[
                if (isTablet && navigationRail != null) navigationRail!,
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxContentWidth),
                      child: body,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
