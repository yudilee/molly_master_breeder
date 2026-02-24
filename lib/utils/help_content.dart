class HelpContent {
  final String title;
  final String description;
  final List<String> bulletPoints;

  const HelpContent({
    required this.title,
    required this.description,
    this.bulletPoints = const [],
  });
}

class AppHelp {
  // Main Navigation Tabs
  static const HelpContent dashboard = HelpContent(
    title: 'Dashboard Help',
    description: 'The dashboard gives you an overview of your entire breeding operation.',
    bulletPoints: [
      'Total Fish: Breakdown of all males, females, and unsexed fish.',
      'Active Breeding: Number of breeding pairs currently active.',
      'Total Fry: Total number of fry batches being raised.',
      'Recent System Activity: See the latest events and updates.',
      'Tap on any summary card to jump to its corresponding section.'
    ],
  );

  static const HelpContent strains = HelpContent(
    title: 'Master Strains',
    description: 'Manage your fish genetic lines and strains.',
    bulletPoints: [
      'View all your established strains.',
      'Tap a strain to view detailed statistics including total fish, breeding pairs, and fry.',
      'Add new strains using the + button.',
      'Keep track of different genetic lines easily.'
    ],
  );

  static const HelpContent fishes = HelpContent(
    title: 'My Fishes',
    description: 'Your complete inventory of individual fish.',
    bulletPoints: [
      'List of all individual fish you track, including breeders and show fish.',
      'Filter by gender, strain, or status.',
      'Tap a fish to view details, pedigree, and breeding history.',
      'Add new individuals using the + button.'
    ],
  );
  
  static const HelpContent breeding = HelpContent(
    title: 'Breeding Pairs',
    description: 'Track and manage your active breeding pairs.',
    bulletPoints: [
      'View all active and past breeding pairs.',
      'Monitor pairing dates and expected spawn dates.',
      'Separate pairs when breeding is complete.',
      'Add new breeding pairs to start producing fry.'
    ],
  );
  
  static const HelpContent fry = HelpContent(
    title: 'Fry Tracking',
    description: 'Monitor the growth and survival of your fry batches.',
    bulletPoints: [
      'Track individual batches of fry from spawn to maturity.',
      'Record weekly updates for growth and survival rates.',
      'Cull fry to maintain quality or when separating by sex.',
      'Graduate fry into the main "My Fishes" inventory once they reach maturity.'
    ],
  );

  // Detail Screens
  static const HelpContent strainDetail = HelpContent(
    title: 'Strain Details',
    description: 'Detailed view of a specific strain.',
    bulletPoints: [
      'See aggregated statistics for this specific strain.',
      'View all individual fish belonging to this strain.',
      'See all breeding pairs of this strain.',
      'Edit or delete the strain if needed.'
    ],
  );
  
  static const HelpContent fishDetail = HelpContent(
    title: 'Fish Details',
    description: 'Detailed view of a specific fish.',
    bulletPoints: [
      'View pedigree by tapping "View Pedigree".',
      'Check its breeding involvements and records.',
      'Update its status (Active, Sold, Dead, etc).',
      'Edit or delete the record if necessary.'
    ],
  );
  
  static const HelpContent pedigree = HelpContent(
    title: 'Pedigree Visualizer',
    description: 'View the ancestral family tree of this fish.',
    bulletPoints: [
      'Trace back up to 3 generations of ancestry.',
      'Navigate the tree visually to identify lineages.',
      'Understand genetic background for better breeding decisions.'
    ],
  );

  static const HelpContent breedingDetail = HelpContent(
    title: 'Breeding Pair Details',
    description: 'Manage this specific pairing.',
    bulletPoints: [
      'Track pairing and spawning dates.',
      'Record multiple spawns from the same pair.',
      'Log when separation occurred.',
      'Tap "Add Spawn" when a new batch of fry is produced.'
    ],
  );
  
  static const HelpContent fryDetail = HelpContent(
    title: 'Fry Batch Details',
    description: 'Detailed progress of a specific fry batch.',
    bulletPoints: [
      'View the survival rate and current count over time.',
      'Log Weekly Updates to monitor growth.',
      'Use the Cull action to remove specific numbers or cull completely.',
      'When they reach maturity (usually > 1.5 - 2 inches), Graduate them individually into "My Fishes".'
    ],
  );

  // Forms
  static const HelpContent genericForm = HelpContent(
    title: 'Form Help',
    description: 'Fill out the required information.',
    bulletPoints: [
      'Fields marked with an asterisk (*) are typically required.',
      'Ensure dates are logically correct (e.g., spawn date after pairing date).',
      'Save your changes using the save button at the bottom.'
    ],
  );
}
