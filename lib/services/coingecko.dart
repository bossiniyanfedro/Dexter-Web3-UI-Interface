import 'dart:convert';
import 'package:http/http.dart' as http;

class CoinGeckoService {
  static Future<List<CoinMarket>> fetchTop({int perPage = 50, String vs = 'usd'}) async {
    final uri = Uri.https('api.coingecko.com', '/api/v3/coins/markets', {
      'vs_currency': vs,
      'order': 'market_cap_desc',
      'per_page': perPage.toString(),
      'page': '1',
      'sparkline': 'false',
      'price_change_percentage': '24h',
    });

    final res = await http.get(uri, headers: {'accept': 'application/json'});
    if (res.statusCode != 200) throw Exception('Failed to load markets');
    final data = json.decode(res.body) as List<dynamic>;
    return data.map((e) => CoinMarket.fromJson(e as Map<String, dynamic>)).toList();
  }
}

class CoinMarket {
  final String id;
  final String symbol;
  final String name;
  final double currentPrice;
  final double priceChange24h;
  final double priceChangePct24h;
  final String image;

  CoinMarket({
    required this.id,
    required this.symbol,
    required this.name,
    required this.currentPrice,
    required this.priceChange24h,
    required this.priceChangePct24h,
    required this.image,
  });

  factory CoinMarket.fromJson(Map<String, dynamic> j) => CoinMarket(
        id: j['id'] as String,
        symbol: (j['symbol'] as String).toUpperCase(),
        name: j['name'] as String,
        currentPrice: (j['current_price'] as num).toDouble(),
        priceChange24h: (j['price_change_24h'] as num?)?.toDouble() ?? 0,
        priceChangePct24h: (j['price_change_percentage_24h'] as num?)?.toDouble() ?? 0,
        image: j['image'] as String,
      );
}


