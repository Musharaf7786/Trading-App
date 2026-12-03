import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/app_colors.dart';

import '../../watchlist_bloc/watchlist_bloc.dart';
import '../../watchlist_bloc/watchlist_event.dart';
import '../../watchlist_bloc/watchlist_state.dart';

class WatchlistSelector extends StatelessWidget {
  const WatchlistSelector({super.key});

  void _showWatchlistDialog(
      BuildContext context, {
        String? id,
        String? currentName,
      }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return _WatchlistNameDialog(
          id: id,
          currentName: currentName,
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.cardBackground,

          title: const Text('Delete Watchlist?', style: TextStyle(color: AppColors.textPrimary)),

          content: const Text('Are you sure you want to delete this watchlist?', style: TextStyle(color: AppColors.textSecondary)),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                context.read<WatchlistBloc>().add(DeleteWatchlistEvent(id));

                Navigator.pop(dialogContext);
              },
              child: const Text('Delete', style: TextStyle(color: AppColors.negative)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      builder: (context, state) {
        final selected = state.selectedWatchlist;

        if (selected == null) {
          return const SizedBox.shrink();
        }

        return Row(
          children: [
            Expanded(
              child: PopupMenuButton<String>(
                color: AppColors.cardBackground,

                onSelected: (value) {
                  if (value == 'rename') {
                    _showWatchlistDialog(context, id: selected.id, currentName: selected.name);
                  } else if (value == 'delete') {
                    _showDeleteConfirmation(context, selected.id);
                  }
                },

                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'rename',
                    child: Text('Rename', style: TextStyle(color: AppColors.textPrimary)),
                  ),

                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete', style: TextStyle(color: AppColors.negative)),
                  ),
                ],

                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          selected.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                        ),
                      ),

                      const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(width: 10),

            PopupMenuButton<String>(
              color: AppColors.cardBackground,

              onSelected: (id) {
                context.read<WatchlistBloc>().add(SelectWatchlistEvent(id));
              },

              itemBuilder: (context) {
                return state.watchlists.map((watchlist) {
                  return PopupMenuItem<String>(
                    value: watchlist.id,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(watchlist.name, style: const TextStyle(color: AppColors.textPrimary)),
                        ),

                        if (watchlist.id == selected.id) const Icon(Icons.check, color: AppColors.primary),
                      ],
                    ),
                  );
                }).toList();
              },

              child: const Icon(Icons.swap_vert, color: AppColors.textPrimary),
            ),

            IconButton(
              onPressed: () {
                _showWatchlistDialog(context);
              },
              icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
            ),
          ],
        );
      },
    );
  }
}

class _WatchlistNameDialog extends StatefulWidget {
  final String? id;
  final String? currentName;

  const _WatchlistNameDialog({
    this.id,
    this.currentName,
  });

  @override
  State<_WatchlistNameDialog> createState() =>
      _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<_WatchlistNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.currentName ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _saveWatchlist() {
    final name = _controller.text.trim();

    if (name.isEmpty) return;

    if (widget.id == null) {
      context.read<WatchlistBloc>().add(
        CreateWatchlistEvent(name),
      );
    } else {
      context.read<WatchlistBloc>().add(
        RenameWatchlistEvent(widget.id!, name),
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      title: Text(
        widget.id == null ? 'Create Watchlist' : 'Rename Watchlist',
        style: const TextStyle(
          color: AppColors.textPrimary,
        ),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        style: const TextStyle(
          color: AppColors.textPrimary,
        ),
        decoration: const InputDecoration(
          hintText: 'Enter watchlist name',
          hintStyle: TextStyle(
            color: AppColors.textSecondary,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _saveWatchlist,
          child: const Text('Save'),
        ),
      ],
    );
  }
}