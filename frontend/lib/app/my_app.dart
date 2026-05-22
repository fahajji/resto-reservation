import 'package:flutter/material.dart';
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
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => LoginPage(),
        '/signup': (context) => SignupPage(),
        '/home': (context) => HomeClientPage(),
        '/my_restaurants': (context) => MyRestaurantsPage(),
      },
    );
  }
}
