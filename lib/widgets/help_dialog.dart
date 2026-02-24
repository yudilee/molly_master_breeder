import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/help_content.dart';

class HelpDialog extends StatelessWidget {
  final HelpContent content;

  const HelpDialog({super.key, required this.content});

  static void show(BuildContext context, HelpContent content) {
    showDialog(
      context: context,
      builder: (context) => HelpDialog(content: content),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.cardDark,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.help_outline, color: AppTheme.accentCyan),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              content.title,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              content.description,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 14),
            ),
            if (content.bulletPoints.isNotEmpty) ...[
              const SizedBox(height: 16),
              ...content.bulletPoints.map((point) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ',
                            style: TextStyle(
                              color: AppTheme.accentCyan,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            )),
                        Expanded(
                          child: Text(
                            point,
                            style: const TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Got it',
            style: TextStyle(
              color: AppTheme.accentCyan,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppTheme.dividerColor.withOpacity(0.5)),
      ),
    );
  }
}
