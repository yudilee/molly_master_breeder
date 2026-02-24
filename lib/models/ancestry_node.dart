class AncestryNode {
  final String id;
  final String name;
  final String gender;
  final String? imagePath;
  final String origin; // 'Bought' or 'Bred'
  final List<AncestryNode> parents;

  AncestryNode({
    required this.id,
    required this.name,
    required this.gender,
    this.imagePath,
    required this.origin,
    this.parents = const [],
  });
}
