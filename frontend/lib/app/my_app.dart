import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // 💡 Indispensable pour le calendrier en français
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2526_g01/providers/security_provider.dart';
import 'package:prbd_2526_g01/views/pages/home_client_page.dart';
import 'package:prbd_2526_g01/views/pages/login_page.dart';
import 'package:prbd_2526_g01/views/pages/my_restaurants.dart';
import 'package:prbd_2526_g01/views/pages/signup_page.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final securityNotifier = ref.read(securityProvider.notifier);

    return MaterialApp(
      title: 'Namer App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr', 'FR'),
      ],

      initialRoute: '/login',
      routes: {
        '/login': (context) =>  LoginPage(),
        '/signup': (context) => const SignupPage(),
        '/home': (context) => const HomeClientPage(),
        '/my_restaurants': (context) => const MyRestaurantsPage(),
      },
    );
  }
}