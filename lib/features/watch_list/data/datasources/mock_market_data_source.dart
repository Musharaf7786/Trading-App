import 'dart:async';
import 'dart:math';

import '../../domain/entities/stock.dart';
import '../../domain/entities/stock_quote.dart';

class MockMarketDataSource {

  final Random _random = Random();

  Timer? _timer;

  final Map<String, StockQuote> _quotes = {};

  final StreamController<Map<String, StockQuote>> _controller =
  StreamController<Map<String, StockQuote>>.broadcast();

  late final List<Stock> stocks;

  MockMarketDataSource() {

    stocks = const [

      Stock(
        symbol: 'RELIANCE',
        companyName: 'Reliance Industries',
        startingPrice: 1540.00,
      ),

      Stock(
        symbol: 'TCS',
        companyName: 'Tata Consultancy Services',
        startingPrice: 3250.00,
      ),

      Stock(
        symbol: 'INFY',
        companyName: 'Infosys',
        startingPrice: 1480.00,
      ),

      Stock(
        symbol: 'HDFCBANK',
        companyName: 'HDFC Bank',
        startingPrice: 1720.00,
      ),

      Stock(
        symbol: 'ICICIBANK',
        companyName: 'ICICI Bank',
        startingPrice: 1320.00,
      ),

      Stock(
        symbol: 'SBIN',
        companyName: 'State Bank of India',
        startingPrice: 820.00,
      ),

      Stock(
        symbol: 'ITC',
        companyName: 'ITC Limited',
        startingPrice: 410.00,
      ),

      Stock(
        symbol: 'LT',
        companyName: 'Larsen & Toubro',
        startingPrice: 3650.00,
      ),

      Stock(
        symbol: 'BHARTIARTL',
        companyName: 'Bharti Airtel',
        startingPrice: 1950.00,
      ),

      Stock(
        symbol: 'AXISBANK',
        companyName: 'Axis Bank',
        startingPrice: 1180.00,
      ),
    ];

    _initializePrices();
  }

  void _initializePrices() {

    for (final stock in stocks) {

      _quotes[stock.symbol] = StockQuote(
        symbol: stock.symbol,
        lastPrice: stock.startingPrice,
        previousClose: stock.startingPrice,
      );
    }
  }

  List<Stock> getAvailableStocks() {
    return stocks;
  }

  Map<String, StockQuote> get currentPrices {
    return Map.unmodifiable(_quotes);
  }

  Stream<Map<String, StockQuote>> get priceStream {

    if (_timer == null) {
      start();
    }

    return _controller.stream;
  }

  void start() {

    if (_timer != null) return;

    _timer = Timer.periodic(
      const Duration(seconds: 2),
          (_) => _updatePrices(),
    );
  }

  void _updatePrices() {

    for (final stock in stocks) {

      final currentQuote = _quotes[stock.symbol]!;

      // Random movement between -0.5% and +0.5%.
      final double movement =
          (_random.nextDouble() - 0.5) * 0.01;

      final double newPrice =
          currentQuote.lastPrice * (1 + movement);

      _quotes[stock.symbol] = StockQuote(
        symbol: stock.symbol,
        lastPrice: double.parse(newPrice.toStringAsFixed(2)),
        previousClose: currentQuote.previousClose,
      );
    }

    _controller.add(Map.unmodifiable(_quotes));
  }

  void dispose() {

    _timer?.cancel();
    _timer = null;

    _controller.close();
  }
}