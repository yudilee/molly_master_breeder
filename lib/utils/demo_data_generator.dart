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
import '../../providers/strain_provider.dart';
import '../../providers/fish_provider.dart';
import '../../providers/breeding_provider.dart';
import '../../providers/fry_provider.dart';

class DemoDataGenerator {
  static Future<String?> _copyAssetToLocal(String assetName, String fileName) async {
    final byteData = await rootBundle.load('assets/demo_images/$assetName');
    final dir = await getApplicationDocumentsDirectory();
    final targetDir = Directory(p.join(dir.path, 'molly_images'));
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }
    final file = File(p.join(targetDir.path, fileName));
    await file.writeAsBytes(byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes));
    return file.path;
  }

  static Future<void> generateDemoData(BuildContext context) async {
    try {
      final platImagePath = await _copyAssetToLocal('platinum_molly.png', 'demo_plat_molly.png');
      final blackImagePath = await _copyAssetToLocal('black_molly.png', 'demo_black_molly.png');

      final strainProv = context.read<StrainProvider>();
      final fishProv = context.read<FishProvider>();
      final breedProv = context.read<BreedingProvider>();
      final fryProv = context.read<FryProvider>();

      // 1. Strains
      final strain1 = Strain(
        id: const Uuid().v4(),
        name: 'Platinum Lyretail',
        visualColor: 'Silver/White',
        dorsalFinTraits: 'Standard',
        tailFinTraits: 'Lyretail',
        imagePath: platImagePath,
      );
      final strain2 = Strain(
        id: const Uuid().v4(),
        name: 'Black Sailfin',
        visualColor: 'Midnight Black',
        dorsalFinTraits: 'Sailfin',
        tailFinTraits: 'Standard',
        imagePath: blackImagePath,
      );
      
      await strainProv.addStrain(strain1);
      await strainProv.addStrain(strain2);

      // 2. Foundation Fishes (F0)
      final f0Male1 = BreederFish(
        id: const Uuid().v4(),
        name: 'Alpha Platinum',
        gender: 'Male',
        strainId: strain1.id,
        origin: 'Bought',
        birthDate: DateTime.now().subtract(const Duration(days: 300)),
        imagePath: platImagePath,
      );
      final f0Female1 = BreederFish(
        id: const Uuid().v4(),
        name: 'Bella Platinum',
        gender: 'Female',
        strainId: strain1.id,
        origin: 'Bought',
        birthDate: DateTime.now().subtract(const Duration(days: 305)),
        imagePath: platImagePath,
      );

      final f0Male2 = BreederFish(
        id: const Uuid().v4(),
        name: 'Shadow',
        gender: 'Male',
        strainId: strain2.id,
        origin: 'Bought',
        birthDate: DateTime.now().subtract(const Duration(days: 250)),
        imagePath: blackImagePath,
      );
      final f0Female2 = BreederFish(
        id: const Uuid().v4(),
        name: 'Midnight',
        gender: 'Female',
        strainId: strain2.id,
        origin: 'Bought',
        birthDate: DateTime.now().subtract(const Duration(days: 260)),
        imagePath: blackImagePath,
      );

      await fishProv.addFish(f0Male1);
      await fishProv.addFish(f0Female1);
      await fishProv.addFish(f0Male2);
      await fishProv.addFish(f0Female2);

      // 3. F0 Breeding Pairs
      final pair1 = BreedingPair(
        id: const Uuid().v4(),
        strainId: strain1.id,
        maleFishId: f0Male1.id!,
        femaleFishIds: [f0Female1.id!],
        startDate: DateTime.now().subtract(const Duration(days: 120)),
        imagePath: platImagePath,
      );
      final pair2 = BreedingPair(
        id: const Uuid().v4(),
        strainId: strain2.id,
        maleFishId: f0Male2.id!,
        femaleFishIds: [f0Female2.id!],
        startDate: DateTime.now().subtract(const Duration(days: 90)),
        imagePath: blackImagePath,
      );

      await breedProv.addPair(pair1);
      await breedProv.addPair(pair2);

      // 4. F1 Fry Batches
      final fry1 = FryBatch(
        id: const Uuid().v4(),
        breedingPairId: pair1.id,
        birthDate: DateTime.now().subtract(const Duration(days: 90)),
        initialCount: 45,
        imagePath: platImagePath,
      );
      final fry2 = FryBatch(
        id: const Uuid().v4(),
        breedingPairId: pair2.id,
        birthDate: DateTime.now().subtract(const Duration(days: 60)),
        initialCount: 38,
        imagePath: blackImagePath,
      );

      await fryProv.addBatch(fry1);
      await fryProv.addBatch(fry2);

      // 5. F1 Breeder Fishes (From Fry 1)
      final f1Male1 = BreederFish(
        id: const Uuid().v4(),
        name: 'Silver Bullet (F1)',
        gender: 'Male',
        strainId: strain1.id,
        origin: 'Bred',
        sourceBatchId: fry1.id,
        birthDate: fry1.birthDate,
        imagePath: platImagePath,
      );
      final f1Female1 = BreederFish(
        id: const Uuid().v4(),
        name: 'Pearl (F1)',
        gender: 'Female',
        strainId: strain1.id,
        origin: 'Bred',
        sourceBatchId: fry1.id,
        birthDate: fry1.birthDate,
        imagePath: platImagePath,
      );
      final f1Female2 = BreederFish(
        id: const Uuid().v4(),
        name: 'Snow (F1)',
        gender: 'Female',
        strainId: strain1.id,
        origin: 'Bred',
        sourceBatchId: fry1.id,
        birthDate: fry1.birthDate,
        imagePath: platImagePath,
      );

      await fishProv.addFish(f1Male1);
      await fishProv.addFish(f1Female1);
      await fishProv.addFish(f1Female2);

      // 6. F1 Breeding Pair
      final f1Pair = BreedingPair(
        id: const Uuid().v4(),
        strainId: strain1.id,
        maleFishId: f1Male1.id!,
        femaleFishIds: [f1Female1.id!, f1Female2.id!],
        startDate: DateTime.now().subtract(const Duration(days: 10)),
        imagePath: platImagePath,
      );

      await breedProv.addPair(f1Pair);

      // 7. F2 Fry Batch
      final f2Fry = FryBatch(
        id: const Uuid().v4(),
        breedingPairId: f1Pair.id,
        birthDate: DateTime.now().subtract(const Duration(days: 2)),
        initialCount: 62,
        imagePath: platImagePath,
      );

      await fryProv.addBatch(f2Fry);

      // Refresh UI Providers
      await strainProv.loadStrains();
      await fishProv.loadFishes();
      await breedProv.loadPairs();
      await fryProv.loadBatches();

      // Show success
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demo Data Generated (With Images)!')),
        );
      }
    } catch (e, stacktrace) {
      debugPrint('Demo Data Error: \$e');
      debugPrint('Stacktrace: \$stacktrace');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: \$e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 10),
          ),
        );
      }
    }
  }
}
