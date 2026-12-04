import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:trading_app/features/splash_screen/presentation/splash_view/splash_screen.dart';

import 'core/di/app_dependencies.dart';

import 'firebase_options.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Restores wallet/holdings/orders and starts the single mock market feed.
  await AppDependencies.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Trading app',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: SplashScreen(),
    );
  }
}
