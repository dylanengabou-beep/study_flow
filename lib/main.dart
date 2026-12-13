import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/main_screen.dart';
import 'services/database_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  // Obligatoire avant d'utiliser un plugin avant runApp
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService.init(); // ouvre la base de données Hive
  await initializeDateFormatting('fr_FR'); // noms des jours et des mois en français
  runApp(const StudyFlowApp());
}

/// Widget racine de l'application.
class StudyFlowApp extends StatelessWidget {
  const StudyFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyFlow',
      debugShowCheckedModeBanner: false, // retire la bannière « DEBUG »
      theme: AppTheme.clair,
      home: const MainScreen(), // écran principal avec la barre de navigation
    );
  }
}