import 'package:extranet_app/app/di/app_dependencies.dart';
import 'package:extranet_app/app/router/app_router.dart';
import 'package:extranet_app/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  AppDependencies.init();
  await AppDependencies.bootstrapSession();
  AppRouter.initRouter();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Daycation Extranet',
      theme: AppTheme.light,
      routerConfig: AppRouter.router,
    );
  }
}
