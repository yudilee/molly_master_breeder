import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import 'dashboard/dashboard_screen.dart';
import 'strain/strain_list_screen.dart';
import 'fish/fish_list_screen.dart';
import 'breeding/breeding_list_screen.dart';
import 'fry/fry_list_screen.dart';
import 'sales/sales_ledger_screen.dart';
import 'water/water_log_screen.dart';
import '../utils/backup_helper.dart';
import '../utils/demo_data_generator.dart';
import '../widgets/help_dialog.dart';
import '../utils/help_content.dart';
import '../providers/strain_provider.dart';
import '../providers/fish_provider.dart';
import '../providers/breeding_provider.dart';
import '../providers/fry_provider.dart';
import '../providers/sales_provider.dart';
import '../providers/water_log_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    StrainListScreen(),
    FishListScreen(),
    BreedingListScreen(),
    FryListScreen(),
    SalesLedgerScreen(),
    WaterLogScreen(),
  ];

  final List<String> _titles = const [
    'Dashboard',
    'Master Strains',
    'My Fishes',
    'Breeding Pairs',
    'Fry Tracking',
    'Sales Ledger',
    'Water Quality',
  ];

  Future<void> _handleMenuSelection(String value) async {
    switch (value) {
      case 'demo':
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppTheme.cardDark,
            title: const Text('Generate Demo Data?'),
            content: const Text(
                'This will add several generations of sample data to your database.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  DemoDataGenerator.generateDemoData(context);
                },
                child: const Text('Generate', style: TextStyle(color: AppTheme.accentCyan)),
              ),
            ],
          ),
        );
        break;
      case 'clear':
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppTheme.cardDark,
            title: const Text('Clean All Data?', style: TextStyle(color: AppTheme.errorRed)),
            content: const Text(
                'This will permanently delete all strains, fishes, breeding pairs, and fry batches. Are you sure?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await context.read<FryProvider>().clearAll();
                  await context.read<BreedingProvider>().clearAll();
                  await context.read<FishProvider>().clearAll();
                  await context.read<StrainProvider>().clearAll();
                  await context.read<SalesProvider>().clearAll();
                  await context.read<WaterLogProvider>().clearAll();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('All data cleared successfully.')),
                    );
                  }
                },
                child: const Text('Clean All', style: TextStyle(color: AppTheme.errorRed)),
              ),
            ],
          ),
        );
        break;
      case 'backup':
        await BackupHelper.createBackup(context);
        break;
      case 'restore':
        final success = await BackupHelper.restoreBackup(context);
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Restore successful! Restart app to apply.')),
          );
        }
        break;
    }
  }

  void _showHelp() {
    HelpContent content;
    switch (_currentIndex) {
      case 0:
        content = AppHelp.dashboard;
        break;
      case 1:
        content = AppHelp.strains;
        break;
      case 2:
        content = AppHelp.fishes;
        break;
      case 3:
        content = AppHelp.breeding;
        break;
      case 4:
        content = AppHelp.fry;
        break;
      case 5:
        // Sales help
        content = AppHelp.dashboard;
        break;
      case 6:
        // Water help
        content = AppHelp.dashboard;
        break;
      default:
        content = AppHelp.dashboard;
    }
    HelpDialog.show(context, content);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.water, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _titles[_currentIndex],
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const Text(
                  'Molly Master Breeder',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: _showHelp,
            tooltip: 'Screen Help',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: _handleMenuSelection,
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'demo',
                child: ListTile(
                  leading: Icon(Icons.generating_tokens, color: AppTheme.accentCyan),
                  title: Text('Generate Demo Data'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'backup',
                child: ListTile(
                  leading: Icon(Icons.save_alt, color: AppTheme.forestGreen),
                  title: Text('Backup Data'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem<String>(
                value: 'restore',
                child: ListTile(
                  leading: Icon(Icons.restore, color: AppTheme.warningAmber),
                  title: Text('Restore Backup'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'clear',
                child: ListTile(
                  leading: Icon(Icons.delete_forever, color: AppTheme.errorRed),
                  title: Text('Clean All Data', style: TextStyle(color: AppTheme.errorRed)),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceDark,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.pets),
              activeIcon: Icon(Icons.pets),
              label: 'Strains',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.set_meal_outlined),
              activeIcon: Icon(Icons.set_meal),
              label: 'Fishes',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_outline),
              activeIcon: Icon(Icons.favorite),
              label: 'Breeding',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.child_care_outlined),
              activeIcon: Icon(Icons.child_care),
              label: 'Fry',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.point_of_sale_outlined),
              activeIcon: Icon(Icons.point_of_sale),
              label: 'Sales',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.opacity_outlined),
              activeIcon: Icon(Icons.opacity),
              label: 'Water',
            ),
          ],
        ),
      ),
    );
  }
}
