class GeneticPredictor {
  /// Simple Mendelian prediction combining two parent traits.
  /// Returns a map of combined trait possibilities and their estimated probability.
  static Map<String, double> predictTraits(String maleTrait, String femaleTrait) {
    if (maleTrait == femaleTrait) {
      return {maleTrait: 1.0}; // 100% chance
    }
    
    // Very simplified assumption: Strains are heterozygous, resulting in a 50/50 split of F1 showing either trait,
    // or a 25/50/25 split if a codominant/new trait emerges.
    // For simplicity in this app, we will use a basic distribution.
    return {
      maleTrait: 0.5,
      femaleTrait: 0.5,
    };
  }

  /// Calculates a combined strain name based on parent strains.
  static Map<String, double> predictColor(String maleColor, String femaleColor) {
    if (maleColor == femaleColor) {
      return {maleColor: 1.0};
    }

    // Special combinations can go here in the future
    if ((maleColor.contains('Black') && femaleColor.contains('Silver')) || 
        (maleColor.contains('Silver') && femaleColor.contains('Black'))) {
       return {
         'Dalmatian (Marbled)': 0.5,
         maleColor: 0.25,
         femaleColor: 0.25,
       };
    }

    return {
      maleColor: 0.5,
      femaleColor: 0.5,
    };
  }
}
