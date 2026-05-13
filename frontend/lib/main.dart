import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:prbd_2526_g01/core/tools/params.dart';
import 'package:prbd_2526_g01/app/my_app.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR', null);
  await Params.init();
  runApp(
    ProviderScope(
      child: MyApp(),
    ),
  );
}
