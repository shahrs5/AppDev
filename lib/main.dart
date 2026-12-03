import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'api_service.dart';
import 'database_helper.dart';
import 'favorites_cubit.dart';
import 'product_bloc.dart';
import 'product_event.dart';
import 'settings_service.dart';
import 'splash_screen.dart';
import 'theme_cubit.dart';

final settings = SettingsService();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Read the saved theme before the first frame, so the app never flashes
  // the wrong theme on launch.
  final isDark = await settings.isDarkMode();
  runApp(MyApp(startDark: isDark));
}

class MyApp extends StatelessWidget {
  final bool startDark;
  const MyApp({super.key, required this.startDark});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              ProductBloc(ApiService(), DatabaseHelper())..add(LoadProducts()),
        ),
        BlocProvider(create: (_) => FavoritesCubit()),
        BlocProvider(
            create: (_) => ThemeCubit(settings, startDark: startDark)),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, mode) => MaterialApp(
          title: 'Product Explorer',
          theme: ThemeData(colorSchemeSeed: Colors.indigo),
          darkTheme: ThemeData(
              colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
          themeMode: mode,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
