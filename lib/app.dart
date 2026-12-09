import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/themes/app_theme.dart';
import 'routes/app_pages.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final globalProviders = <BlocProvider>[
      // Provide global or app-level Blocs here using GetIt:
      // BlocProvider<AuthBloc>(create: (context) => sl<AuthBloc>()),
    ];

    final app = MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en'), Locale('es')],
    );

    if (globalProviders.isNotEmpty) {
      return MultiBlocProvider(providers: globalProviders, child: app);
    }

    return app;
  }
}
