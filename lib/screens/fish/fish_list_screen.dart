import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/fish_provider.dart';
import '../../theme/app_theme.dart';
import 'fish_form_screen.dart';
import 'fish_pedigree_screen.dart';
import '../sales/sale_form_screen.dart';

class FishListScreen extends StatefulWidget {
  const FishListScreen({super.key});

  @override
  State<FishListScreen> createState() => _FishListScreenState();
}

class _FishListScreenState extends State<FishListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FishProvider>().loadFishes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<FishProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.fishes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.set_meal_outlined,
                      size: 64, color: AppTheme.textMuted.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  Text(
                    'No breeder fishes yet.',
                    style: TextStyle(
                        color: AppTheme.textMuted.withOpacity(0.7),
                        fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 16, bottom: 80, left: 16, right: 16),
            itemCount: provider.fishes.length,
            itemBuilder: (context, index) {
              final fish = provider.fishes[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: AppTheme.cardDecoration,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppTheme.deepWaterBlue.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: fish.gender == 'Male'
                            ? Colors.blue.withOpacity(0.5)
                            : Colors.pink.withOpacity(0.5),
                      ),
                      image: fish.imagePath != null
                          ? DecorationImage(
                              image: FileImage(File(fish.imagePath!)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: fish.imagePath == null
                        ? Icon(Icons.set_meal,
                            color: AppTheme.accentCyan.withOpacity(0.4), size: 28)
                        : null,
                  ),
                  title: Row(
                    children: [
                      Text(
                        fish.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        fish.gender == 'Male' ? Icons.male : Icons.female,
                        color: fish.gender == 'Male' ? Colors.blue : Colors.pink,
                        size: 18,
                      ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (fish.strainName != null && fish.strainName!.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.accentCyan.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppTheme.accentCyan.withOpacity(0.3)),
                              ),
                              child: Text(
                                fish.strainName!,
                                style: const TextStyle(
                                    fontSize: 12, color: AppTheme.accentCyan),
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: fish.origin == 'Bred'
                                  ? AppTheme.forestGreen.withOpacity(0.15)
                                  : AppTheme.warningAmber.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: fish.origin == 'Bred'
                                    ? AppTheme.forestGreen.withOpacity(0.4)
                                    : AppTheme.warningAmber.withOpacity(0.4),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  fish.origin == 'Bred' ? Icons.home : Icons.shopping_bag,
                                  size: 12,
                                  color: fish.origin == 'Bred'
                                      ? AppTheme.forestGreen
                                      : AppTheme.warningAmber,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  fish.origin == 'Bred'
                                      ? (fish.parentMaleName != null
                                          ? 'F1: ${fish.parentMaleName} × ♀'
                                          : 'Bred In-House')
                                      : fish.origin,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: fish.origin == 'Bred'
                                        ? AppTheme.forestGreen
                                        : AppTheme.warningAmber,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (fish.origin == 'Bred')
                        IconButton(
                          icon: const Icon(Icons.account_tree, color: AppTheme.accentCyan),
                          tooltip: 'View Pedigree',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FishPedigreeScreen(fish: fish),
                              ),
                            );
                          },
                        ),
                      if (fish.status == 'Active')
                        IconButton(
                          icon: const Icon(Icons.point_of_sale, color: AppTheme.accentCyan),
                          tooltip: 'Sell Fish',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SaleFormScreen(initialItem: fish),
                              ),
                            );
                          },
                        ),
                      const Icon(Icons.chevron_right, color: AppTheme.textMuted),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FishFormScreen(fish: fish),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_fish_fab',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FishFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
