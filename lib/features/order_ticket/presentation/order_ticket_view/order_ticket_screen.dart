import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/account/domain/entities/order_record.dart';
import '../../../../core/market/market_feed.dart';
import '../../../../core/market/stock_catalog.dart';
import '../../../../core/market/widgets/price_flash.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money.dart';
import '../order_ticket_bloc/order_ticket_bloc.dart';
import '../order_ticket_bloc/order_ticket_event.dart';
import '../order_ticket_bloc/order_ticket_state.dart';
import '../order_ticket_injection.dart';
import 'order_confirmation_screen.dart';
import 'widgets/symbol_picker_sheet.dart';

/// Buy/Sell ticket for a simulated market order.
class OrderTicketScreen extends StatelessWidget {
  final String symbol;
  final OrderSide initialSide;

  const OrderTicketScreen({super.key, required this.symbol, this.initialSide = OrderSide.buy});

  /// Opens the ticket. [symbol] pre-fills the stock; if null (e.g. from the
  /// dashboard) the first stock is selected and the user can change it.
  static Future<void> open(BuildContext context, {String? symbol, OrderSide side = OrderSide.buy}) {
    final MarketFeed feed = MarketFeed.instance;
    final String resolved = (symbol != null && feed.contains(symbol)) ? symbol : feed.stocks.first.symbol;

    return Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => OrderTicketScreen(symbol: resolved, initialSide: side)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrderTicketBloc>(
      create: (_) => OrderTicketInjection.create(symbol: symbol, side: initialSide),
      child: const _OrderTicketView(),
    );
  }
}

class _OrderTicketView extends StatefulWidget {
  const _OrderTicketView();

  @override
  State<_OrderTicketView> createState() => _OrderTicketViewState();
}

class _OrderTicketViewState extends State<_OrderTicketView> {
  late final TextEditingController _quantityController;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(text: context.read<OrderTicketBloc>().state.quantityText);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _setQuantity(String text) {
    _quantityController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    context.read<OrderTicketBloc>().add(TicketQuantityChanged(text));
  }

  void _step(int delta) {
    final int current = int.tryParse(_quantityController.text.trim()) ?? 0;
    final int next = (current + delta).clamp(1, 100000).toInt();
    _setQuantity('$next');
  }

  Future<void> _pickSymbol(String current) async {
    final bloc = context.read<OrderTicketBloc>();
    final String? picked = await SymbolPickerSheet.show(context, selectedSymbol: current);
    if (picked != null) bloc.add(TicketSymbolChanged(picked));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderTicketBloc, OrderTicketState>(
      listenWhen: (previous, current) => previous.status != current.status && current.status == TicketStatus.success,
      listener: (context, state) {
        final OrderRecord? order = state.placedOrder;
        if (order == null) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute<void>(builder: (_) => OrderConfirmationScreen(order: order)),
        );
      },
      builder: (context, state) {
        final bool isBuy = state.side == OrderSide.buy;
        final Color sideColor = isBuy ? AppColors.positive : AppColors.negative;

        return PopScope(
          // Don't leave while the order is being written.
          canPop: state.status != TicketStatus.submitting,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              iconTheme: const IconThemeData(color: AppColors.textPrimary),
              title: Text(
                '${isBuy ? 'Buy' : 'Sell'} ${state.symbol}',
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _PriceHeader(state: state, onChangeSymbol: () => _pickSymbol(state.symbol)),
                        const SizedBox(height: 18),
                        _SideToggle(
                          side: state.side,
                          onChanged: (side) => context.read<OrderTicketBloc>().add(TicketSideChanged(side)),
                        ),
                        const SizedBox(height: 22),
                        const _Label('QUANTITY'),
                        const SizedBox(height: 8),
                        _QuantityField(
                          controller: _quantityController,
                          errorText: state.visibleQuantityError,
                          onChanged: (text) => context.read<OrderTicketBloc>().add(TicketQuantityChanged(text)),
                          onIncrement: () => _step(1),
                          onDecrement: () => _step(-1),
                        ),
                        const SizedBox(height: 22),
                        _OrderSummary(state: state),
                        if (state.affordabilityError != null) ...[
                          const SizedBox(height: 14),
                          _ErrorBanner(message: state.affordabilityError!),
                        ],
                        if (state.submitError != null) ...[
                          const SizedBox(height: 14),
                          _ErrorBanner(message: state.submitError!),
                        ],
                        const SizedBox(height: 14),
                        const Text(
                          'Market order: executes at the live price (LTP) at the moment you submit. '
                          'The value shown updates with every tick.',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: state.canSubmit ? () => context.read<OrderTicketBloc>().add(TicketSubmitted()) : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: sideColor,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppColors.cardBackground,
                          disabledForegroundColor: AppColors.textSecondary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: state.status == TicketStatus.submitting
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                              )
                            : Text(
                                '${isBuy ? 'BUY' : 'SELL'} ${state.symbol}',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PriceHeader extends StatelessWidget {
  final OrderTicketState state;
  final VoidCallback onChangeSymbol;

  const _PriceHeader({required this.state, required this.onChangeSymbol});

  @override
  Widget build(BuildContext context) {
    final quote = state.quote;
    final Color changeColor = quote.isPositive ? AppColors.positive : AppColors.negative;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onChangeSymbol,
              borderRadius: BorderRadius.circular(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        state.symbol,
                        style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary, size: 20),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    StockCatalog.companyName(state.symbol),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('LTP', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              const SizedBox(height: 2),
              PriceFlash(
                price: quote.ltp,
                child: Text(
                  quote.ltp.format(),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  '${quote.change.format(showSign: true, withSymbol: false)} (${formatPercent(quote.changePercent)})',
                  style: TextStyle(color: changeColor, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SideToggle extends StatelessWidget {
  final OrderSide side;
  final ValueChanged<OrderSide> onChanged;

  const _SideToggle({required this.side, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          _option(OrderSide.buy, 'BUY', AppColors.positive),
          _option(OrderSide.sell, 'SELL', AppColors.negative),
        ],
      ),
    );
  }

  Widget _option(OrderSide value, String label, Color color) {
    final bool selected = side == value;

    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuantityField extends StatelessWidget {
  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String> onChanged;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _QuantityField({
    required this.controller,
    required this.errorText,
    required this.onChanged,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.divider),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepButton(Icons.remove, onDecrement),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            textAlign: TextAlign.center,
            cursorColor: AppColors.primary,
            // Characters like '.' and '-' are allowed on purpose so that
            // fractional/negative input gets a clear message instead of being
            // silently swallowed.
            keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-,]')),
              LengthLimitingTextInputFormatter(9),
            ],
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.cardBackground,
              hintText: '0',
              hintStyle: const TextStyle(color: AppColors.textSecondary),
              errorText: errorText,
              errorMaxLines: 2,
              errorStyle: const TextStyle(color: AppColors.negative, fontSize: 12),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.primary)),
              errorBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.negative)),
              focusedErrorBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.negative)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        _stepButton(Icons.add, onIncrement),
      ],
    );
  }

  Widget _stepButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(height: 52, width: 52, child: Icon(icon, color: AppColors.textPrimary)),
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  final OrderTicketState state;

  const _OrderSummary({required this.state});

  @override
  Widget build(BuildContext context) {
    final bool isBuy = state.side == OrderSide.buy;
    final Money? orderValue = state.orderValue;
    final Money? balanceAfter = state.balanceAfter;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          _row('Market price (LTP)', state.quote.ltp.format()),
          _row(
            isBuy ? 'Order value (qty × LTP)' : 'Sale value (qty × LTP)',
            orderValue?.format() ?? '--',
            emphasize: true,
          ),
          const Divider(color: AppColors.divider, height: 22),
          _row('Available balance', state.availableBalance.format()),
          _row('Shares held', '${state.quantityHeld}'),
          _row(
            'Balance after order',
            balanceAfter == null ? '--' : balanceAfter.format(),
            valueColor: balanceAfter != null && balanceAfter.isNegative ? AppColors.negative : null,
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool emphasize = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13))),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppColors.textPrimary,
              fontSize: emphasize ? 16 : 13,
              fontWeight: emphasize ? FontWeight.bold : FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.negative.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.negative.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: AppColors.negative, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: const TextStyle(color: AppColors.negative, fontSize: 13))),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1),
    );
  }
}
