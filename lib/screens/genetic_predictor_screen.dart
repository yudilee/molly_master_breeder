import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/strain_provider.dart';
import '../../models/strain.dart';
import '../../utils/genetic_predictor.dart';
import '../../theme/app_theme.dart';

class GeneticPredictorScreen extends StatefulWidget {
  const GeneticPredictorScreen({super.key});

  @override
  State<GeneticPredictorScreen> createState() => _GeneticPredictorScreenState();
}

class _GeneticPredictorScreenState extends State<GeneticPredictorScreen> {
  Strain? _selectedMaleStrain;
  Strain? _selectedFemaleStrain;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Genetic Predictor'),
      ),
      body: Consumer<StrainProvider>(
        builder: (context, strainProv, child) {
          final strains = strainProv.strains;

          if (strains.isEmpty) {
            return const Center(
              child: Text('No strains available. Add strains first.', style: TextStyle(color: AppTheme.textMuted)),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildInstructions(),
                const SizedBox(height: 24),
                _buildStrainSelectors(strains),
                const SizedBox(height: 24),
                if (_selectedMaleStrain != null && _selectedFemaleStrain != null)
                  _buildPredictionResults(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentCyan.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.accentCyan.withOpacity(0.3)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.science, color: AppTheme.accentCyan),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Select a Male and Female strain to predict the possible traits of their offspring (F1 Generation) based on simplified Mendelian genetics.',
              style: TextStyle(color: AppTheme.textMuted, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStrainSelectors(List<Strain> strains) {
    return Row(
      children: [
        Expanded(
          child: _buildDropdown(
            label: 'Male Strain',
            icon: Icons.male,
            value: _selectedMaleStrain,
            items: strains,
            onChanged: (Strain? newValue) {
              setState(() => _selectedMaleStrain = newValue);
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildDropdown(
            label: 'Female Strain',
            icon: Icons.female,
            value: _selectedFemaleStrain,
            items: strains,
            onChanged: (Strain? newValue) {
              setState(() => _selectedFemaleStrain = newValue);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required Strain? value,
    required List<Strain> items,
    required ValueChanged<Strain?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppTheme.accentCyan),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
          ],
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<Strain>(
          value: value,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: items.map((Strain strain) {
            return DropdownMenuItem<Strain>(
              value: strain,
              child: Text(strain.name, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildPredictionResults() {
    final colorPrefs = GeneticPredictor.predictColor(_selectedMaleStrain!.visualColor, _selectedFemaleStrain!.visualColor);
    final dorsalPrefs = GeneticPredictor.predictTraits(_selectedMaleStrain!.dorsalFinTraits, _selectedFemaleStrain!.dorsalFinTraits);
    final tailPrefs = GeneticPredictor.predictTraits(_selectedMaleStrain!.tailFinTraits, _selectedFemaleStrain!.tailFinTraits);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration,
      child: Column(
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
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),
          _buildTraitSection('Color / Pattern', colorPrefs),
          const SizedBox(height: 16),
          _buildTraitSection('Dorsal Fin', dorsalPrefs),
          const SizedBox(height: 16),
          _buildTraitSection('Tail Fin', tailPrefs),
        ],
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
        if (predictions.isEmpty)
          const Text('No predictions available', style: TextStyle(color: AppTheme.textMuted))
        else
          ...predictions.entries.map((entry) {
            final percentage = (entry.value * 100).toStringAsFixed(0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(entry.key, style: const TextStyle(color: Colors.white)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('$percentage%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
