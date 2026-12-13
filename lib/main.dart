import 'package:flutter/material.dart';
import 'services/database_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  // Obligatoire avant d'utiliser un plugin avant runApp
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService.init(); // ouvre la base de données Hive
  runApp(const StudyFlowApp());
}

class StudyFlowApp extends StatelessWidget {
  const StudyFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.clair,
      home: Scaffold(
        // Test temporaire : affiche le nombre de données lues dans la BD
        body: Center(
          child: Text(
            '${DatabaseService.getCours().length} cours · '
            '${DatabaseService.getDevoirs().length} devoirs',
          ),
        ),
      ),
    );
  }
}