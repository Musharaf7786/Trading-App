import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../utils/money.dart';
import 'stock.dart';
import 'stock_catalog.dart';
import 'stock_quote.dart';

/// Read-only access to the latest prices. Domain code (e.g. order placement)
/// depends on this small interface rather than on the concrete feed.
abstract class QuoteSource {
  StockQuote quoteOf(String symbol);
}

/// Tunables for the mock feed. Change [defaultTicksPerSecondPerStock] here,
/// or at runtime from the "Feed speed" sheet on the Live Market screen.
class MarketFeedConfig {
  MarketFeedConfig._();

  /// Normal, realistic pace: ~2 ticks per second per stock (20/s overall).
  static const double defaultTicksPerSecondPerStock = 2;

  /// Presets offered in the debug sheet. 5+ is the stress level from the spec.
  static const List<double> tickRatePresets = [1, 2, 5, 10, 20];

  static const double minTicksPerSecondPerStock = 0.2;
  static const double maxTicksPerSecondPerStock = 50;

  /// How often the generator runs. Ticks due in that window are generated
  /// together, so a high tick rate never means a high timer frequency.
  static const Duration driverInterval = Duration(milliseconds: 25);

  /// Whole-market snapshots (used for aggregates such as holdings P&L) are
  /// conflated to at most one per this interval.
  static const Duration snapshotInterval = Duration(milliseconds: 100);

  /// Largest random move in a single tick (0.12%).
  static const double maxMovePerTick = 0.0012;

  /// NSE tick size: prices move in steps of ₹0.05.
  static const int tickSizePaise = 5;

  /// Prices are kept within ±10% of the previous close (circuit limit).
  static const double circuitLimit = 0.10;
}

/// The mock market-data feed — the **only** source of prices in the app.
///
/// It is a singleton, so every screen sees the same price for the same
/// symbol at the same moment. Consumers pick the granularity they need:
///
/// * [listenable] — one [ValueListenable] per symbol. A price cell listens to
///   its own symbol only, so a tick repaints just that cell.
/// * [watch] — a per-symbol stream (used by the Buy/Sell ticket bloc).
/// * [snapshots] — the whole market, conflated to ≤ 10 updates/second
///   (used by aggregate views such as Holdings and the dashboard).
class MarketFeed implements QuoteSource {
  MarketFeed._(List<Stock> stocks, {Random? random})
      : _stocks = List.unmodifiable(stocks),
        _random = random ?? Random() {
    final DateTime now = DateTime.now();
    for (final stock in _stocks) {
      _notifiers[stock.symbol] = ValueNotifier<StockQuote>(
        StockQuote(
          symbol: stock.symbol,
          ltp: stock.basePrice,
          previousClose: stock.basePrice,
          updatedAt: now,
        ),
      );
      _tickBudget[stock.symbol] = 0;
    }
  }

  static final MarketFeed instance = MarketFeed._(StockCatalog.all);

  final List<Stock> _stocks;
  final Random _random;

  final Map<String, ValueNotifier<StockQuote>> _notifiers = {};
  final Map<String, double> _tickBudget = {};

  final StreamController<Map<String, StockQuote>> _snapshotController =
      StreamController<Map<String, StockQuote>>.broadcast();

  /// Configured ticks per second, per stock.
  final ValueNotifier<double> tickRate =
      ValueNotifier<double>(MarketFeedConfig.defaultTicksPerSecondPerStock);

  /// Ticks actually generated during the last second, across all stocks.
  final ValueNotifier<int> measuredTicksPerSecond = ValueNotifier<int>(0);

  final Stopwatch _clock = Stopwatch();
  Timer? _driver;

  int _lastDriverMs = 0;
  int _windowStartMs = 0;
  int _ticksInWindow = 0;
  int _lastSnapshotMs = 0;
  bool _hasUnpublishedChanges = false;

  // ---------------------------------------------------------------------------
  // Read API
  // ---------------------------------------------------------------------------

  List<Stock> get stocks => _stocks;

  bool get isRunning => _driver != null;

  bool contains(String symbol) => _notifiers.containsKey(symbol);

  @override
  StockQuote quoteOf(String symbol) => _notifierFor(symbol).value;

  /// Live price of one symbol. Listening to this rebuilds only when that
  /// symbol's price changes.
  ValueListenable<StockQuote> listenable(String symbol) => _notifierFor(symbol);

  /// Current price of every stock.
  Map<String, StockQuote> get currentQuotes => Map.unmodifiable({
        for (final entry in _notifiers.entries) entry.key: entry.value.value,
      });

  /// Whole-market updates, at most one per [MarketFeedConfig.snapshotInterval].
  /// Use [currentQuotes] for the initial value.
  Stream<Map<String, StockQuote>> get snapshots => _snapshotController.stream;

  /// Emits the current quote immediately, then every change for [symbol].
  /// Cancelling the subscription detaches it from the feed.
  Stream<StockQuote> watch(String symbol) {
    final ValueNotifier<StockQuote> notifier = _notifierFor(symbol);
    late final StreamController<StockQuote> controller;

    void forward() {
      if (!controller.isClosed) controller.add(notifier.value);
    }

    controller = StreamController<StockQuote>(
      onListen: () {
        controller.add(notifier.value);
        notifier.addListener(forward);
      },
      onCancel: () {
        notifier.removeListener(forward);
        controller.close();
      },
    );

    return controller.stream;
  }

  // ---------------------------------------------------------------------------
  // Control
  // ---------------------------------------------------------------------------

  void start() {
    if (_driver != null) return;

    _clock.start();
    _lastDriverMs = _clock.elapsedMilliseconds;
    _windowStartMs = _lastDriverMs;
    _driver = Timer.periodic(MarketFeedConfig.driverInterval, (_) => _onDriverTick());
  }

  void stop() {
    _driver?.cancel();
    _driver = null;
    _clock.stop();
  }

  void setTickRate(double ticksPerSecondPerStock) {
    tickRate.value = ticksPerSecondPerStock.clamp(
      MarketFeedConfig.minTicksPerSecondPerStock,
      MarketFeedConfig.maxTicksPerSecondPerStock,
    ).toDouble();
  }

  // ---------------------------------------------------------------------------
  // Tick generation
  // ---------------------------------------------------------------------------

  void _onDriverTick() {
    final int nowMs = _clock.elapsedMilliseconds;

    // Use real elapsed time so the rate stays correct even if the timer is
    // delayed. Cap it so a paused app does not produce a burst on resume.
    final double elapsedSeconds = min((nowMs - _lastDriverMs) / 1000.0, 1.0);
    _lastDriverMs = nowMs;

    final double rate = tickRate.value;
    final DateTime timestamp = DateTime.now();

    for (final stock in _stocks) {
      // Jitter (0.5x–1.5x) so stocks don't all tick in lock-step.
      final double due = (_tickBudget[stock.symbol] ?? 0) +
          rate * elapsedSeconds * (0.5 + _random.nextDouble());
      final int ticks = due.floor();
      _tickBudget[stock.symbol] = due - ticks;

      if (ticks == 0) continue;

      final ValueNotifier<StockQuote> notifier = _notifiers[stock.symbol]!;
      final StockQuote current = notifier.value;

      int price = current.ltp.paise;
      for (int i = 0; i < ticks; i++) {
        price = _nextPrice(price, current.previousClose.paise);
      }
      _ticksInWindow += ticks;

      // Several ticks inside one 25 ms window are conflated into the last
      // price — the screen can't show more than one per frame anyway.
      if (price != current.ltp.paise) {
        notifier.value = current.withPrice(Money(price), timestamp);
        _hasUnpublishedChanges = true;
      }
    }

    if (nowMs - _windowStartMs >= 1000) {
      measuredTicksPerSecond.value = (_ticksInWindow * 1000 / (nowMs - _windowStartMs)).round();
      _ticksInWindow = 0;
      _windowStartMs = nowMs;
    }

    if (_hasUnpublishedChanges &&
        nowMs - _lastSnapshotMs >= MarketFeedConfig.snapshotInterval.inMilliseconds) {
      _hasUnpublishedChanges = false;
      _lastSnapshotMs = nowMs;
      _snapshotController.add(currentQuotes);
    }
  }

  /// Random walk with gentle pull back towards the previous close, rounded to
  /// the exchange tick size and kept within the circuit band.
  int _nextPrice(int currentPaise, int previousClosePaise) {
    final double shock = (_random.nextDouble() * 2 - 1) * MarketFeedConfig.maxMovePerTick;
    final double reversion =
        (previousClosePaise - currentPaise) / previousClosePaise * 0.01;

    final double raw = currentPaise * (1 + shock + reversion);

    const int step = MarketFeedConfig.tickSizePaise;
    int next = (raw / step).round() * step;

    final int lower = (previousClosePaise * (1 - MarketFeedConfig.circuitLimit)).round();
    final int upper = (previousClosePaise * (1 + MarketFeedConfig.circuitLimit)).round();
    next = next.clamp(max(lower, step), upper).toInt();

    return next;
  }

  ValueNotifier<StockQuote> _notifierFor(String symbol) {
    final ValueNotifier<StockQuote>? notifier = _notifiers[symbol];
    if (notifier == null) {
      throw ArgumentError.value(symbol, 'symbol', 'Unknown symbol');
    }
    return notifier;
  }
}
