import 'package:flutter/material.dart';
import 'package:fluuter_front_ui/services/coingecko.dart';
import 'package:fluuter_front_ui/widgets/glass.dart';

class PricesSection extends StatefulWidget {
  const PricesSection({super.key});
  @override
  State<PricesSection> createState() => _PricesSectionState();
}

class _PricesSectionState extends State<PricesSection> {
  late Future<List<CoinMarket>> _future;
  int _perPage = 25;

  @override
  void initState() {
    super.initState();
    _future = CoinGeckoService.fetchTop(perPage: _perPage);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: FutureBuilder<List<CoinMarket>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Failed to load prices', style: const TextStyle(color: Colors.white70)));
              }
              final items = snapshot.data ?? [];
              return GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RepaintBoundary(child: _PricesTable(items: items)),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _perPage = (_perPage + 25).clamp(25, 100);
                            _future = CoinGeckoService.fetchTop(perPage: _perPage);
                          });
                        },
                        child: const Text('Load more'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PricesTable extends StatelessWidget {
  const _PricesTable({required this.items});
  final List<CoinMarket> items;
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: DataTable(
        headingRowColor: MaterialStateProperty.all(const Color(0x22111111)),
        dataRowColor: MaterialStateProperty.all(const Color(0x11000000)),
        columns: const [
          DataColumn(label: Text('Coin', style: TextStyle(color: Colors.white, fontSize: 12))),
          DataColumn(label: Text('Price (USD)', style: TextStyle(color: Colors.white, fontSize: 12))),
          DataColumn(label: Text('24h %', style: TextStyle(color: Colors.white, fontSize: 12))),
        ],
        rows: [
          for (final c in items)
            DataRow(cells: [
              DataCell(Row(children: [
                Image.network(c.image, width: 16, height: 16),
                const SizedBox(width: 6),
                Text('${c.symbol}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                const SizedBox(width: 6),
                Text(c.name, style: const TextStyle(color: Colors.white54, fontSize: 12)),
              ])),
              DataCell(Text(c.currentPrice.toStringAsFixed(2), style: const TextStyle(color: Colors.white, fontSize: 12))),
              DataCell(Text(
                '${c.priceChangePct24h.toStringAsFixed(2)}%',
                style: TextStyle(color: c.priceChangePct24h >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444), fontSize: 12),
              )),
            ])
        ],
      ),
    );
  }
}
