import '../utils/money.dart';
import 'stock.dart';

/// The 10 stocks available throughout the app, with their starting prices.
class StockCatalog {
  StockCatalog._();

  static const List<Stock> all = [
    Stock(symbol: 'RELIANCE', companyName: 'Reliance Industries', basePrice: Money.rupees(1540)),
    Stock(symbol: 'TCS', companyName: 'Tata Consultancy Services', basePrice: Money.rupees(3250)),
    Stock(symbol: 'INFY', companyName: 'Infosys', basePrice: Money.rupees(1480)),
    Stock(symbol: 'HDFCBANK', companyName: 'HDFC Bank', basePrice: Money.rupees(1720)),
    Stock(symbol: 'ICICIBANK', companyName: 'ICICI Bank', basePrice: Money.rupees(1320)),
    Stock(symbol: 'SBIN', companyName: 'State Bank of India', basePrice: Money.rupees(820)),
    Stock(symbol: 'ITC', companyName: 'ITC Limited', basePrice: Money.rupees(410)),
    Stock(symbol: 'LT', companyName: 'Larsen & Toubro', basePrice: Money.rupees(3650)),
    Stock(symbol: 'BHARTIARTL', companyName: 'Bharti Airtel', basePrice: Money.rupees(1950)),
    Stock(symbol: 'AXISBANK', companyName: 'Axis Bank', basePrice: Money.rupees(1180)),
  ];

  static Stock? bySymbol(String symbol) {
    for (final stock in all) {
      if (stock.symbol == symbol) return stock;
    }
    return null;
  }

  static String companyName(String symbol) => bySymbol(symbol)?.companyName ?? symbol;
}
