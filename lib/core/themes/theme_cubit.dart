import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/storage/hive_database.dart';

/// Holds the active [ThemeMode], persisting changes in [HiveDatabase].
class ThemeCubit extends Cubit<ThemeMode> {
  final HiveDatabase? _hiveDatabase;

  ThemeCubit({HiveDatabase? hiveDatabase})
      : _hiveDatabase = hiveDatabase,
        super(hiveDatabase?.themeMode ?? ThemeMode.system);

  void toggleTheme(Brightness currentBrightness) {
    final nextMode =
        currentBrightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    emit(nextMode);
    _hiveDatabase?.setThemeMode(nextMode);
  }
}
