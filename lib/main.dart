import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'theme/app_theme.dart';
import 'providers/strain_provider.dart';
import 'providers/breeding_provider.dart';
import 'providers/fry_provider.dart';
import 'providers/fish_provider.dart';
import 'providers/sales_provider.dart';
import 'providers/water_log_provider.dart';
import 'screens/home_screen.dart';

void main() {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MollyMasterBreederApp());
}

class MollyMasterBreederApp extends StatelessWidget {
  const MollyMasterBreederApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StrainProvider()),
        ChangeNotifierProvider(create: (_) => BreedingProvider()),
        ChangeNotifierProvider(create: (_) => FryProvider()),
        ChangeNotifierProvider(create: (_) => FishProvider()),
        ChangeNotifierProvider(create: (_) => SalesProvider()),
        ChangeNotifierProvider(create: (_) => WaterLogProvider()),
      ],
      child: MaterialApp(
        title: 'Molly Master Breeder',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
