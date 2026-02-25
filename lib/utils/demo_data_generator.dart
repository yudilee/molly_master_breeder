import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import '../../models/strain.dart';
import '../../models/breeder_fish.dart';
import '../../models/breeding_pair.dart';
import '../../models/fry_batch.dart';
import '../../models/tank.dart';
import '../../models/water_log.dart';
import '../../models/task_reminder.dart';
import '../../models/sale_record.dart';
import '../../models/mortality_log.dart';
import '../../providers/strain_provider.dart';
import '../../providers/fish_provider.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/fry_provider.dart';
import '../../providers/tank_provider.dart';
import '../../providers/water_log_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/sales_provider.dart';
import '../../models/inventory_item.dart';
import '../../providers/inventory_provider.dart';

class DemoDataGenerator {
  static Future<String?> _copyAssetToLocal(String assetName, String fileName) async {
    try {
      final byteData = await rootBundle.load('assets/demo_images/$assetName');
      final dir = await getApplicationDocumentsDirectory();
      final targetDir = Directory(p.join(dir.path, 'molly_images'));
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }
      final file = File(p.join(targetDir.path, fileName));
      await file.writeAsBytes(byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes));
      return file.path;
    } catch (e) {
      debugPrint('Failed to copy asset $assetName: $e');
      return null;
    }
  }

  static Future<void> generateDemoData(BuildContext context) async {
    try {
      // 1. Copy Images
      final platImagePath = await _copyAssetToLocal('platinum_molly.png', 'demo_plat_molly.png');
      final blackImagePath = await _copyAssetToLocal('black_molly.png', 'demo_black_molly.png');
      final orangeImagePath = await _copyAssetToLocal('balloon_molly_orange.png', 'demo_orange_balloon.png');
      final dalmatianImagePath = await _copyAssetToLocal('balloon_molly_dalmatian.png', 'demo_dalmatian_balloon.png');

      final strainProv = context.read<StrainProvider>();
      final fishProv = context.read<FishProvider>();
      final breedProv = context.read<BreedingProvider>();
      final fryProv = context.read<FryProvider>();
      final tankProv = context.read<TankProvider>();
      final waterProv = context.read<WaterLogProvider>();
      final taskProv = context.read<TaskProvider>();
      final salesProv = context.read<SalesProvider>();
      final invProv = context.read<InventoryProvider>();

      // 2. Tanks
      final tank1 = Tank(id: const Uuid().v4(), name: 'Breeding Rack A1', type: 'Breeding', capacity: 20, createdAt: DateTime.now());
      final tank2 = Tank(id: const Uuid().v4(), name: 'Breeding Rack A2', type: 'Breeding', capacity: 20, createdAt: DateTime.now());
      final tank3 = Tank(id: const Uuid().v4(), name: 'Nursery Tank 1', type: 'Nursery', capacity: 10, createdAt: DateTime.now());
      final tank4 = Tank(id: const Uuid().v4(), name: 'Grow-Out Pond', type: 'Grow-out', capacity: 100, createdAt: DateTime.now());

      await tankProv.addTank(tank1);
      await tankProv.addTank(tank2);
      await tankProv.addTank(tank3);
      await tankProv.addTank(tank4);

      // 3. Strains
      final strain1 = Strain(id: const Uuid().v4(), name: 'Platinum Lyretail', visualColor: 'Silver/White', dorsalFinTraits: 'Standard', tailFinTraits: 'Lyretail', imagePath: platImagePath);
      final strain2 = Strain(id: const Uuid().v4(), name: 'Black Sailfin', visualColor: 'Midnight Black', dorsalFinTraits: 'Sailfin', tailFinTraits: 'Standard', imagePath: blackImagePath);
      final strain3 = Strain(id: const Uuid().v4(), name: 'Orange Balloon', visualColor: 'Vibrant Orange', dorsalFinTraits: 'Standard', tailFinTraits: 'Standard', imagePath: orangeImagePath);
      final strain4 = Strain(id: const Uuid().v4(), name: 'Dalmatian Balloon', visualColor: 'White w/ Black Spots', dorsalFinTraits: 'Standard', tailFinTraits: 'Standard', imagePath: dalmatianImagePath);

      await strainProv.addStrain(strain1);
      await strainProv.addStrain(strain2);
      await strainProv.addStrain(strain3);
      await strainProv.addStrain(strain4);

      // 4. Breeder Fishes (Individual)
      final f0Male1 = BreederFish(id: const Uuid().v4(), name: 'Alpha Platinum', gender: 'Male', strainId: strain1.id, origin: 'Bought', tankId: tank1.id, birthDate: DateTime.now().subtract(const Duration(days: 300)), imagePath: platImagePath);
      final f0Female1 = BreederFish(id: const Uuid().v4(), name: 'Bella Platinum', gender: 'Female', strainId: strain1.id, origin: 'Bought', tankId: tank1.id, birthDate: DateTime.now().subtract(const Duration(days: 305)), imagePath: platImagePath);
      final f0Male2 = BreederFish(id: const Uuid().v4(), name: 'Shadow', gender: 'Male', strainId: strain2.id, origin: 'Bought', tankId: tank2.id, birthDate: DateTime.now().subtract(const Duration(days: 250)), imagePath: blackImagePath);
      final f0Female2 = BreederFish(id: const Uuid().v4(), name: 'Midnight', gender: 'Female', strainId: strain2.id, origin: 'Bought', tankId: tank2.id, birthDate: DateTime.now().subtract(const Duration(days: 260)), imagePath: blackImagePath);
      final bMale1 = BreederFish(id: const Uuid().v4(), name: 'Sunny', gender: 'Male', strainId: strain3.id, origin: 'Bought', tankId: tank1.id, birthDate: DateTime.now().subtract(const Duration(days: 150)), imagePath: orangeImagePath);

      await fishProv.addFish(f0Male1);
      await fishProv.addFish(f0Female1);
      await fishProv.addFish(f0Male2);
      await fishProv.addFish(f0Female2);
      await fishProv.addFish(bMale1);

      // 5. Bulk Fishes
      final bulkDalmatians = BreederFish(id: const Uuid().v4(), name: 'Imported Dalmatian Juveniles', gender: 'Mixed', isBulk: true, quantity: 50, strainId: strain4.id, origin: 'Bought', tankId: tank4.id, birthDate: DateTime.now().subtract(const Duration(days: 60)), imagePath: dalmatianImagePath);
      await fishProv.addFish(bulkDalmatians);

      // 6. Mortality Log (for Bulk)
      final mortality = MortalityLog(date: DateTime.now().subtract(const Duration(days: 2)), fishId: bulkDalmatians.id!, quantity: 2, reason: 'Transport stress');
      await fishProv.logMortality(bulkDalmatians.id!, mortality);

      // 7. Breeding Pairs
      final pair1 = BreedingPair(id: const Uuid().v4(), strainId: strain1.id, maleFishId: f0Male1.id!, femaleFishIds: [f0Female1.id!], tankId: tank1.id, startDate: DateTime.now().subtract(const Duration(days: 120)), imagePath: platImagePath);
      final pair2 = BreedingPair(id: const Uuid().v4(), strainId: strain2.id, maleFishId: f0Male2.id!, femaleFishIds: [f0Female2.id!], tankId: tank2.id, startDate: DateTime.now().subtract(const Duration(days: 90)), imagePath: blackImagePath);
      await breedProv.addPair(pair1);
      await breedProv.addPair(pair2);

      // 8. Fry Batches
      final fry1 = FryBatch(id: const Uuid().v4(), breedingPairId: pair1.id, tankId: tank3.id, birthDate: DateTime.now().subtract(const Duration(days: 90)), initialCount: 45, imagePath: platImagePath);
      final fry2 = FryBatch(id: const Uuid().v4(), breedingPairId: pair2.id, tankId: tank3.id, birthDate: DateTime.now().subtract(const Duration(days: 60)), initialCount: 38, imagePath: blackImagePath);
      await fryProv.addBatch(fry1);
      await fryProv.addBatch(fry2);

      // 9. Water Logs
      await waterProv.addLog(WaterLog(id: const Uuid().v4(), date: DateTime.now().subtract(const Duration(days: 1)), ph: 7.2, temperature: 26.5, ammonia: 0.0, nitrate: 10.0, tankId: tank1.id, tankType: 'Breeding', notes: 'Weekly check', createdAt: DateTime.now()));
      await waterProv.addLog(WaterLog(id: const Uuid().v4(), date: DateTime.now().subtract(const Duration(days: 2)), ph: 7.4, temperature: 27.0, ammonia: 0.0, nitrate: 5.0, tankId: tank3.id, tankType: 'Nursery', notes: 'After partial water change', createdAt: DateTime.now()));

      // 10. Task Reminders
      await taskProv.addTask(TaskReminder(title: 'Feed BBS to Fry', notes: 'Platinum and Black fry in Nursery', dueDate: DateTime.now().add(const Duration(hours: 4)), createdAt: DateTime.now(), sourceId: tank3.id));
      await taskProv.addTask(TaskReminder(title: 'Water Change (20%)', notes: 'Grow-out pond needs refreshing', dueDate: DateTime.now().add(const Duration(days: 1)), createdAt: DateTime.now(), sourceId: tank4.id));
      await taskProv.addTask(TaskReminder(title: 'Separate Platinum Pair', notes: 'Female looks stressed', dueDate: DateTime.now().subtract(const Duration(days: 1)), isCompleted: true, createdAt: DateTime.now(), sourceId: pair1.id));

      // 11. Sales Records
      await salesProv.addSale(SaleRecord(id: const Uuid().v4(), itemType: 'Fry', itemId: fry1.id!, itemName: 'Platinum Lyretail Fry', saleDate: DateTime.now().subtract(const Duration(days: 5)), buyerName: 'Local Fish Store', quantity: 10, price: 5.0, createdAt: DateTime.now()));
      await salesProv.addSale(SaleRecord(id: const Uuid().v4(), itemType: 'Fish', itemId: f0Male1.id!, itemName: 'Alpha Platinum', saleDate: DateTime.now().subtract(const Duration(days: 1)), buyerName: 'John Doe', quantity: 1, price: 15.0, createdAt: DateTime.now()));

      // 12. Inventory Items
      final item1 = InventoryItem(id: const Uuid().v4(), itemName: 'Premium Flake Food', type: 'Food', totalQuantity: 1000, currentQuantity: 150, unit: 'g', dailyConsumptionRate: 15);
      final item2 = InventoryItem(id: const Uuid().v4(), itemName: 'Live Bloodworms', type: 'Food', totalQuantity: 500, currentQuantity: 50, unit: 'g', dailyConsumptionRate: 20); // Low stock
      final item3 = InventoryItem(id: const Uuid().v4(), itemName: 'Methylene Blue', type: 'Medication', totalQuantity: 100, currentQuantity: 80, unit: 'ml', dailyConsumptionRate: 0);
      final item4 = InventoryItem(id: const Uuid().v4(), itemName: 'Sponge Filters', type: 'Equipment', totalQuantity: 10, currentQuantity: 2, unit: 'pcs', dailyConsumptionRate: 0); // Low stock

      await invProv.addItem(item1);
      await invProv.addItem(item2);
      await invProv.addItem(item3);
      await invProv.addItem(item4);

      // Refresh UI Providers
      await strainProv.loadStrains();
      await fishProv.loadFishes();
      await breedProv.loadPairs();
      await fryProv.loadBatches();
      await tankProv.fetchTanks();
      await waterProv.fetchLogs();
      await taskProv.fetchTasks();
      await salesProv.fetchSales();
      await invProv.loadItems();

      // Show success
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Comprehensive Demo Data Generated!')),
        );
      }
    } catch (e, stacktrace) {
      debugPrint('Demo Data Error: $e');
      debugPrint('Stacktrace: $stacktrace');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 10),
          ),
        );
      }
    }
  }
}
