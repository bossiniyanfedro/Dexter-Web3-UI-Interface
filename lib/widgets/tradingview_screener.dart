import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:ui_web' as ui_web;
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class TradingViewScreener extends StatefulWidget {
  const TradingViewScreener({super.key});
  @override
  State<TradingViewScreener> createState() => _TradingViewScreenerState();
}

class _TradingViewScreenerState extends State<TradingViewScreener> {
  static const String _viewType = 'tradingview-screener';

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _registerFactory();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return const Center(child: Text('Prices screener available on web', style: TextStyle(color: Colors.white60)));
    }
    return const SizedBox(height: 520, child: HtmlElementView(viewType: _viewType));
  }

  static void _registerFactory() {
    try {
      final url = 'https://www.tradingview.com/markets/cryptocurrencies/prices-all/?embed=1&tab=all';
      ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
        final element = html.IFrameElement()
          ..style.border = '0'
          ..style.width = '100%'
          ..style.height = '100%'
          ..src = url;
        return element;
      });
    } catch (_) {
      // ignore when already registered
    }
  }
}


