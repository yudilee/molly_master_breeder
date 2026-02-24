import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/strain.dart';
import '../../theme/app_theme.dart';
import 'strain_form_screen.dart';
import '../../widgets/help_dialog.dart';
import '../../utils/help_content.dart';

class StrainDetailScreen extends StatelessWidget {
  final Strain strain;

  const StrainDetailScreen({super.key, required this.strain});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(strain.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => HelpDialog.show(context, AppHelp.strainDetail),
            tooltip: 'Screen Help',
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StrainFormScreen(strain: strain),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Hero Image ──
            if (strain.imagePath != null && strain.imagePath!.isNotEmpty)
              SizedBox(
                height: 250,
                child: Image.file(
                  File(strain.imagePath!),
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              )
            else
              Container(
                height: 200,
                color: AppTheme.deepWaterBlue.withOpacity(0.15),
                child: Center(
                  child: Icon(
                    Icons.pets,
                    size: 80,
                    color: AppTheme.accentCyan.withOpacity(0.4),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Name & Color ──
                  Text(
                    strain.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: _parseColor(strain.visualColor),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        strain.visualColor,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Fin Traits ──
                  _buildSection(context, 'Fin Traits', [
                    _buildDetailRow(
                        context, 'Dorsal', strain.dorsalFinTraits),
                    _buildDetailRow(context, 'Tail', strain.tailFinTraits),
                    _buildDetailRow(context, 'Anal', strain.analFinTraits),
                  ]),
                  const SizedBox(height: 16),

                  // ── Other Details ──
                  _buildSection(context, 'Other Details', [
                    _buildDetailRow(context, 'Eye Color', strain.eyeColor),
                  ]),
                  if (strain.patternDescription.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildSection(context, 'Pattern Description', [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Text(
                          strain.patternDescription,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ]),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
      BuildContext context, String title, List<Widget> children) {
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    gradient: AppTheme.greenGradient,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(color: AppTheme.accentCyan),
                ),
              ],
            ),
          ),
          ...children,
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String colorName) {
    final lower = colorName.toLowerCase();
    if (lower.contains('red')) return Colors.red;
    if (lower.contains('blue')) return Colors.blue;
    if (lower.contains('green')) return Colors.green;
    if (lower.contains('yellow')) return Colors.yellow;
    if (lower.contains('orange')) return Colors.orange;
    if (lower.contains('purple')) return Colors.purple;
    if (lower.contains('black')) return Colors.black;
    if (lower.contains('white')) return Colors.white;
    if (lower.contains('gold')) return Colors.amber;
    if (lower.contains('silver')) return Colors.grey;
    if (lower.contains('pink')) return Colors.pink;
    return AppTheme.accentCyan;
  }
}
