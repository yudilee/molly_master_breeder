import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tank_provider.dart';
import '../../theme/app_theme.dart';
import 'tank_form_screen.dart';
import 'tank_detail_screen.dart';

class TankListScreen extends StatelessWidget {
  const TankListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tank Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TankFormScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<TankProvider>(
        builder: (context, provider, child) {
          final tanks = provider.tanks;

          if (tanks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 64, color: AppTheme.textMuted.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  const Text('No tanks added yet', style: TextStyle(color: AppTheme.textMuted)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TankFormScreen()),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Your First Tank'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentCyan,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tanks.length,
            itemBuilder: (context, index) {
              final tank = tanks[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: AppTheme.cardDecoration,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: tank.imagePath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(tank.imagePath!),
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _getTankColor(tank.type).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(_getTankIcon(tank.type), color: _getTankColor(tank.type)),
                        ),
                  title: Text(tank.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${tank.type}${tank.location != null ? ' • ${tank.location}' : ''}'),
                  trailing: const Icon(Icons.chevron_right, color: AppTheme.textMuted),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TankDetailScreen(tank: tank),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  IconData _getTankIcon(String type) {
    switch (type) {
      case 'Breeding': return Icons.favorite;
      case 'Nursery': return Icons.child_care;
      case 'Quarantine': return Icons.medical_services;
      case 'Display': return Icons.auto_awesome;
      default: return Icons.water;
    }
  }

  Color _getTankColor(String type) {
    switch (type) {
      case 'Breeding': return AppTheme.accentCyan;
      case 'Nursery': return AppTheme.successGreen;
      case 'Quarantine': return AppTheme.errorRed;
      case 'Display': return AppTheme.warningAmber;
      default: return AppTheme.textMuted;
    }
  }
}
