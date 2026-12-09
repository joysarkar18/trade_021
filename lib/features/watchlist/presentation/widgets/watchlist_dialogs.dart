import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';

/// Bottom sheet for creating or renaming a watchlist with inline validation
/// matching repository rules (trimmed, non-empty, <= 30 chars, case-insensitive unique).
class WatchlistNameDialog extends StatefulWidget {
  final String title;
  final String submitLabel;
  final String initialName;
  final List<Watchlist> existingWatchlists;
  final String? ignoreId;

  const WatchlistNameDialog({
    super.key,
    required this.title,
    required this.submitLabel,
    this.initialName = '',
    required this.existingWatchlists,
    this.ignoreId,
  });

  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String submitLabel,
    String initialName = '',
    required List<Watchlist> existingWatchlists,
    String? ignoreId,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => WatchlistNameDialog(
        title: title,
        submitLabel: submitLabel,
        initialName: initialName,
        existingWatchlists: existingWatchlists,
        ignoreId: ignoreId,
      ),
    );
  }

  @override
  State<WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<WatchlistNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Watchlist name cannot be empty';
    }
    if (trimmed.length > WatchlistRepositoryImpl.maxWatchlistNameLength) {
      return 'Max ${WatchlistRepositoryImpl.maxWatchlistNameLength} characters';
    }
    final lower = trimmed.toLowerCase();
    final duplicate = widget.existingWatchlists.any(
      (w) => w.id != widget.ignoreId && w.name.trim().toLowerCase() == lower,
    );
    if (duplicate) {
      return 'A watchlist named "$trimmed" already exists';
    }
    return null;
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 24 + bottomInset),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: colors.border, width: 1)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                widget.title,
                style: context.textStyles.headlineMedium?.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _controller,
                autofocus: true,
                maxLength: WatchlistRepositoryImpl.maxWatchlistNameLength,
                textInputAction: TextInputAction.done,
                validator: _validate,
                onFieldSubmitted: (_) => _submit(),
                style: context.textStyles.bodyLarge,
                decoration: const InputDecoration(
                  labelText: 'Watchlist name',
                  hintText: 'e.g. Banking, IT Stocks',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        side: BorderSide(color: colors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: AppTypography.labelMedium.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        backgroundColor: colors.accent,
                        foregroundColor: colors.buttonText,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        widget.submitLabel,
                        style: AppTypography.labelMedium.copyWith(
                          color: colors.buttonText,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom-sheet confirmation shown before deleting a watchlist.
class DeleteWatchlistDialog extends StatelessWidget {
  final String watchlistName;

  const DeleteWatchlistDialog({
    super.key,
    required this.watchlistName,
  });

  static Future<bool> confirm(
    BuildContext context, {
    required String watchlistName,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => DeleteWatchlistDialog(watchlistName: watchlistName),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: colors.border, width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Delete "$watchlistName"?',
            style: context.textStyles.headlineMedium?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Deleting this watchlist removes only its saved stock membership and order. It will not remove stocks from the app or other watchlists.',
            style: context.textStyles.bodyMedium?.copyWith(fontSize: 13),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 46),
                    side: BorderSide(color: colors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Cancel',
                    style: AppTypography.labelMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 46),
                    backgroundColor: colors.negative,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Delete',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
