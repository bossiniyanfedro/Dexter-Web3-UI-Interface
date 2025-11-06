import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

// Web-only imports
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
// ignore: avoid_web_libraries_in_flutter
import 'dart:ui_web' as ui_web;

class TradingViewChart extends StatefulWidget {
  const TradingViewChart({super.key, required this.symbol, this.interval = '60'});

  final String symbol; 
  final String interval; 

  @override
  State<TradingViewChart> createState() => _TradingViewChartState();
}

class _TradingViewChartState extends State<TradingViewChart> {
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _viewType = _viewTypeFrom(widget.symbol, widget.interval);
    if (kIsWeb) {
      _registerFactory(_viewType, widget.symbol, widget.interval);
    }
  }

  @override
  void didUpdateWidget(covariant TradingViewChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newType = _viewTypeFrom(widget.symbol, widget.interval);
    if (kIsWeb && newType != _viewType) {
      _registerFactory(newType, widget.symbol, widget.interval);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return const Center(child: Text('Live chart available on web', style: TextStyle(color: Colors.white60)));
    }
    return HtmlElementView(viewType: _viewType);
  }

  static String _viewTypeFrom(String symbol, String interval) => 'tradingview-${symbol.replaceAll(':', '_')}-$interval';

  static void _registerFactory(String viewType, String symbol, String interval) {
    final src = 'https://s.tradingview.com/widgetembed/?symbol='
        '${Uri.encodeComponent(symbol)}&interval=${Uri.encodeComponent(interval)}'
        '&hidesidetoolbar=1&symboledit=1&allow_symbol_change=true&theme=dark&style=1&timezone=Etc%2FUTC&hideideas=1&studies=&widgetbar_width=0&hide_top_toolbar=0&save_image=0';

    // Prevent double registration by catching errors from duplicate keys.
    try {
      ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
        final element = html.IFrameElement()
          ..style.border = '0'
          ..style.width = '100%'
          ..style.height = '100%'
          ..src = src;
        return element;
      });
    } catch (_) {
      // Already registered - ignore.
    }
  }
}


