import 'package:flutter/material.dart';

/// Rond dégradé orange → violet avec les initiales (Accueil et Profil).
class Avatar extends StatelessWidget {
  final String initiales;
  final double taille;

  const Avatar({super.key, required this.initiales, this.taille = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: taille,
      height: taille,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFFFF7A59), Color(0xFF7C5CFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(
        initiales,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: taille * 0.36, // la taille du texte suit la taille du rond
        ),
      ),
    );
  }
}
