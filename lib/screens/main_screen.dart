import 'package:flutter/material.dart';
import '../widgets/barre_navigation.dart';
import 'accueil_screen.dart';
import 'agenda_screen.dart';
import 'devoirs_screen.dart';
import 'formulaire_devoir_screen.dart';
import 'profil_screen.dart';

/// Écran principal : affiche l'onglet choisi et la barre de navigation.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _indexActif = 0; // 0 = Accueil au démarrage

  // L'ordre correspond aux onglets de la barre
  final List<Widget> _ecrans = const [
    AccueilScreen(),
    DevoirsScreen(),
    AgendaScreen(),
    ProfilScreen(),
  ];

  /// Ouvre le formulaire « Nouveau devoir » par-dessus l'écran actuel.
  void _ouvrirFormulaire() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FormulaireDevoirScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack garde chaque écran en mémoire quand on change d'onglet
      body: SafeArea(
        child: IndexedStack(index: _indexActif, children: _ecrans),
      ),
      bottomNavigationBar: BarreNavigation(
        indexActif: _indexActif,
        onChanger: (index) => setState(() => _indexActif = index),
        onAjouter: _ouvrirFormulaire,
      ),
    );
  }
}