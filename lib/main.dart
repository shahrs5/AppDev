import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'api_service.dart';
import 'favorites_cubit.dart';
import 'product_bloc.dart';
import 'product_event.dart';
import 'splash_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ProductBloc(ApiService())..add(LoadProducts()),
        ),
        BlocProvider(create: (_) => FavoritesCubit()),
      ],
      child: const MaterialApp(home: SplashScreen()),
    );
  }
}
