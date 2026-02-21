// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import "package:provider/provider.dart";
import 'core/constants/app_theme.dart';
import 'core/services/auth_provider.dart';
import 'core/utils/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const CampLearnApp());
}

class CampLearnApp extends StatelessWidget {
  const CampLearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    const storage = FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    );

    return ChangeNotifierProvider(
      create: (_) => AuthProvider(storage),
      child: Builder(
        builder: (context) {
          final auth = context.watch<AuthProvider>();

          // Rebuild router when auth state changes
          final router = GoRouterWithAuth(auth: auth).router;

          return MaterialApp.router(
            title: 'CampLearn',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light,
            debugShowCheckedModeBanner: false,
            routerConfig: router,
          );
        },
      ),
    );
  }
}

class GoRouterWithAuth {
  final AuthProvider auth;
  late final router = appRouter;

  GoRouterWithAuth({required this.auth});
}
