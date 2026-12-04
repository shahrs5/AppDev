// Pattern: teacher's `firebase_todo` main (Firebase init) + `bloc_store` main (MultiBlocProvider)
// + `bloc_store` splash (BlocBuilder picks the screen).
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'firebase_options.dart';
import 'lost_found/cubits.dart';
import 'lost_found/data.dart';
import 'lost_found/screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

final appTheme = ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthCubit(AuthRepositoryImpl()),
      child: MaterialApp(
        title: 'Campus Lost & Found',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        // Login or posts, depending on who is logged in.
        home: BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (previous, current) => previous.userId != current.userId ||
              previous.status != current.status,
          builder: (context, state) => switch (state.status) {
            AuthStatus.unknown =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
            AuthStatus.loggedOut => const LoginPage(),
            AuthStatus.loggedIn => BlocProvider(
                key: ValueKey(state.userId), // a fresh cubit for each user
                create: (context) => PostsCubit(PostRepositoryImpl())..load(),
                child: PostsPage(userId: state.userId!),
              ),
          },
        ),
      ),
    );
  }
}
