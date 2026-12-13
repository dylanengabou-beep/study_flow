import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

/// Puce de filtre arrondie : bleue pleine si active, blanche sinon.
class PuceFiltre extends StatelessWidget {
  final String libelle;
  final bool estActive;
  final VoidCallback onTap;

  const PuceFiltre({
    super.key,
    required this.libelle,
    required this.estActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(libelle),
      selected: estActive,
      showCheckmark: false,
      selectedColor: AppColors.primaire,
      backgroundColor: AppColors.carte,
      labelStyle: TextStyle(
        color: estActive ? Colors.white : AppColors.texte,
        fontSize: 13,
      ),
      side: BorderSide(
        color: estActive ? AppColors.primaire : const Color(0xFFE2E8F0),
      ),
      shape: const StadiumBorder(),
      onSelected: (_) => onTap(),
    );
  }
}