import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../domain/entities/holdings_sort_type.dart';

class HoldingsSortSelector extends StatelessWidget {
  final HoldingsSortType selected;
  final ValueChanged<HoldingsSortType> onChanged;

  const HoldingsSortSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<HoldingsSortType>(
        value: selected,
        dropdownColor: AppColors.cardBackground,
        icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white70),
        style: const TextStyle(color: Colors.white, fontSize: 13),
        items: [
          for (final type in HoldingsSortType.values)
            DropdownMenuItem(
              value: type,
              child: Text('Sort: ${type.label}'),
            ),
        ],
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
      ),
    );
  }
}
