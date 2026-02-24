import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/breeder_fish.dart';
import '../../models/ancestry_node.dart';
import '../../providers/fish_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/help_dialog.dart';
import '../../utils/help_content.dart';
import 'certificate_screen.dart';

class FishPedigreeScreen extends StatefulWidget {
  final BreederFish fish;

  const FishPedigreeScreen({super.key, required this.fish});

  @override
  State<FishPedigreeScreen> createState() => _FishPedigreeScreenState();
}

class _FishPedigreeScreenState extends State<FishPedigreeScreen> {
  AncestryNode? _rootNode;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPedigree();
  }

  Future<void> _loadPedigree() async {
    final fishProv = context.read<FishProvider>();
    final node = await fishProv.getFishAncestry(widget.fish.id!);
    if (mounted) {
      setState(() {
        _rootNode = node;
        _isLoading = false;
      });
    }
  }

  Widget _buildNodeCard(AncestryNode node) {
    final isMale = node.gender == 'Male';
    return Container(
      width: 160,
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isMale ? Colors.blue.withOpacity(0.5) : Colors.pink.withOpacity(0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            child: node.imagePath != null
                ? Image.file(
                    File(node.imagePath!),
                    height: 100,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 100,
                    width: double.infinity,
                    color: AppTheme.surfaceDark,
                    child: Icon(
                      Icons.set_meal,
                      size: 40,
                      color: AppTheme.textMuted.withOpacity(0.5),
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Text(
                  node.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isMale ? Icons.male : Icons.female,
                      size: 14,
                      color: isMale ? Colors.blue : Colors.pink,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      node.origin,
                      style: TextStyle(
                        fontSize: 10,
                        color: node.origin == 'Bred'
                            ? AppTheme.accentCyan
                            : AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranch(AncestryNode node) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildNodeCard(node),
        if (node.parents.isNotEmpty) ...[
          Container(
            width: 40,
            height: 2,
            color: AppTheme.accentCyan.withOpacity(0.4),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: AppTheme.accentCyan.withOpacity(0.4),
                  width: 2,
                ),
              ),
            ),
            padding: const EdgeInsets.only(left: 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              // Reverse the list so Male is visually on top of Females
              children: node.parents.reversed.map((p) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: _buildBranch(p),
              )).toList(),
            ),
          ),
        ]
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.fish.name} Pedigree'),
        backgroundColor: AppTheme.cardDark,
        actions: [
          if (_rootNode != null)
            IconButton(
              icon: const Icon(Icons.workspace_premium),
              tooltip: 'Generate Certificate',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CertificateScreen(fish: _rootNode!),
                  ),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: 'Help',
            onPressed: () {
              HelpDialog.show(context, AppHelp.pedigree);
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accentCyan))
          : _rootNode == null
              ? const Center(child: Text('Ancestry data not found.'))
              : InteractiveViewer(
                  boundaryMargin: const EdgeInsets.all(100),
                  minScale: 0.2,
                  maxScale: 2.0,
                  constrained: false, // Allows infinite panning
                  child: Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: _buildBranch(_rootNode!),
                  ),
                ),
    );
  }
}
