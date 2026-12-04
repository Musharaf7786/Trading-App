class Watchlist {
  final String id;
  final String name;
  final List<String> stockSymbols;

  const Watchlist({
    required this.id,
    required this.name,
    required this.stockSymbols,
  });

  Watchlist copyWith({
    String? name,
    List<String>? stockSymbols,
  }) {
    return Watchlist(
      id: id,
      name: name ?? this.name,
      stockSymbols: stockSymbols ?? this.stockSymbols,
    );
  }

  /// Returns a copy with the symbol at [oldIndex] moved to [newIndex].
  /// [newIndex] follows ReorderableListView semantics (index before removal).
  Watchlist reordered(int oldIndex, int newIndex) {
    final symbols = List<String>.from(stockSymbols);

    if (oldIndex < 0 || oldIndex >= symbols.length || newIndex < 0 || newIndex > symbols.length) {
      return this;
    }

    int target = newIndex;
    if (target > oldIndex) target -= 1;

    final item = symbols.removeAt(oldIndex);
    symbols.insert(target, item);

    return copyWith(stockSymbols: symbols);
  }

  Watchlist withoutSymbol(String symbol) {
    return copyWith(stockSymbols: List<String>.from(stockSymbols)..remove(symbol));
  }
}
