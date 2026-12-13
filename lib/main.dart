import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/main_screen.dart';
import 'services/database_service.dart';
import 'services/parametres_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  // Obligatoire avant d'utiliser un plugin avant runApp
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService.init(); // initialise Hive + boîtes cours et devoirs
  await ParametresService.init(); // boîte des préférences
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
      // Langue de l'application : français (calendrier, horloge, boutons système)
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const MainScreen(), // écran principal avec la barre de navigation
    );
  }
}
