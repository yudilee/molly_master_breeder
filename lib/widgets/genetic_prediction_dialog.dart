import 'package:flutter/material.dart';
import '../../models/breeder_fish.dart';
import '../../models/strain.dart';
import '../../utils/genetic_predictor.dart';
import '../../theme/app_theme.dart';

class GeneticPredictionDialog extends StatelessWidget {
  final BreederFish maleFish;
  final BreederFish femaleFish;
  final Strain maleStrain;
  final Strain femaleStrain;

  const GeneticPredictionDialog({
    Key? key,
    required this.maleFish,
    required this.femaleFish,
    required this.maleStrain,
    required this.femaleStrain,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colorPrefs = GeneticPredictor.predictColor(maleStrain.visualColor, femaleStrain.visualColor);
    final dorsalPrefs = GeneticPredictor.predictTraits(maleStrain.dorsalFinTraits, femaleStrain.dorsalFinTraits);
    final tailPrefs = GeneticPredictor.predictTraits(maleStrain.tailFinTraits, femaleStrain.tailFinTraits);

    return Dialog(
      backgroundColor: AppTheme.surfaceDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(Icons.auto_awesome, color: AppTheme.accentCyan),
                SizedBox(width: 8),
                Text(
                  'F1 Trait Prediction',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Based on simplified Mendelian genetics for this pairing:',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 20),
            
            _buildTraitSection('Color / Pattern', colorPrefs),
            const SizedBox(height: 16),
            _buildTraitSection('Dorsal Fin', dorsalPrefs),
            const SizedBox(height: 16),
            _buildTraitSection('Tail Fin', tailPrefs),
            
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentCyan,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTraitSection(String title, Map<String, double> predictions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.accentCyan,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        ...predictions.entries.map((entry) {
          final percentage = (entry.value * 100).toStringAsFixed(0);
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(entry.key, style: const TextStyle(color: Colors.white)),
                Text('$percentage%', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }
}
