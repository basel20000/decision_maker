import '../models/criterion.dart';
import '../models/decision.dart';
import '../models/decision_option.dart';

// Fresh examples for each session.
List<Decision> samples() {
  final now = DateTime.now();
  return [
    Decision(
      id: 'laptop',
      title: 'Buy a Laptop',
      description:
          'Compare premium laptops for university, work, and everyday use.',
      category: 'Technology',
      options: const [
        DecisionOption(
          id: 'mac',
          name: 'MacBook Air',
          subtitle: 'Lightweight and efficient',
        ),
        DecisionOption(
          id: 'dell',
          name: 'Dell XPS',
          subtitle: 'Powerful Windows ultrabook',
        ),
        DecisionOption(
          id: 'lenovo',
          name: 'Lenovo ThinkPad',
          subtitle: 'Reliable business laptop',
        ),
      ],
      criteria: const [
        Criterion(id: 'price', name: 'Price', weight: 30, isCost: true),
        Criterion(id: 'performance', name: 'Performance', weight: 25),
        Criterion(id: 'battery', name: 'Battery Life', weight: 20),
        Criterion(id: 'portability', name: 'Portability', weight: 15),
        Criterion(id: 'reliability', name: 'Reliability', weight: 10),
      ],
      ratings: const {
        'price': {'mac': 7, 'dell': 8, 'lenovo': 9},
        'performance': {'mac': 9, 'dell': 8.5, 'lenovo': 7.5},
        'battery': {'mac': 9.5, 'dell': 7, 'lenovo': 6.5},
        'portability': {'mac': 9, 'dell': 7, 'lenovo': 6.5},
        'reliability': {'mac': 8.5, 'dell': 7, 'lenovo': 7.5},
      },
      status: DecisionStatus.completed,
      createdAt: now.subtract(const Duration(days: 20)),
      updatedAt: now.subtract(const Duration(days: 2)),
    ),
    Decision(
      id: 'major',
      title: 'Choose a University Major',
      description:
          'Balance personal interest, career options, and long-term growth.',
      category: 'Education',
      options: const [
        DecisionOption(id: 'cs', name: 'Computer Science'),
        DecisionOption(id: 'business', name: 'Business Administration'),
        DecisionOption(id: 'design', name: 'Digital Design'),
      ],
      criteria: const [
        Criterion(id: 'interest', name: 'Personal Interest', weight: 35),
        Criterion(id: 'career', name: 'Career Opportunities', weight: 35),
        Criterion(id: 'growth', name: 'Future Growth', weight: 30),
      ],
      ratings: const {
        'interest': {'cs': 7, 'business': 8, 'design': 9},
        'career': {'cs': 9, 'business': 8, 'design': 7},
        'growth': {'cs': 9, 'business': 8, 'design': 7},
      },
      status: DecisionStatus.completed,
      createdAt: now.subtract(const Duration(days: 35)),
      updatedAt: now.subtract(const Duration(days: 8)),
    ),
    Decision(
      id: 'travel',
      title: 'Travel Destination',
      description: 'Pick the best destination for a relaxing summer trip.',
      category: 'Travel',
      options: const [
        DecisionOption(id: 'bali', name: 'Bali'),
        DecisionOption(id: 'istanbul', name: 'Istanbul'),
        DecisionOption(id: 'rome', name: 'Rome'),
      ],
      criteria: const [
        Criterion(
          id: 'budget',
          name: 'Budget Friendly',
          weight: 40,
          isCost: true,
        ),
        Criterion(id: 'activities', name: 'Activities', weight: 30),
        Criterion(id: 'relax', name: 'Relaxation', weight: 30),
      ],
      ratings: const {
        'budget': {'bali': 7, 'istanbul': 8, 'rome': 6},
        'activities': {'bali': 9, 'istanbul': 8, 'rome': 9},
        'relax': {'bali': 10, 'istanbul': 7, 'rome': 7},
      },
      status: DecisionStatus.completed,
      createdAt: now.subtract(const Duration(days: 42)),
      updatedAt: now.subtract(const Duration(days: 11)),
    ),
    Decision(
      id: 'job',
      title: 'Job Offer Comparison',
      description: 'Compare two offers beyond salary alone.',
      category: 'Career',
      options: const [
        DecisionOption(id: 'offerA', name: 'Company A'),
        DecisionOption(id: 'offerB', name: 'Company B'),
      ],
      criteria: const [
        Criterion(id: 'salary', name: 'Salary', weight: 35),
        Criterion(id: 'culture', name: 'Culture', weight: 25),
        Criterion(id: 'growth', name: 'Growth', weight: 25),
        Criterion(id: 'commute', name: 'Commute', weight: 15, isCost: true),
      ],
      ratings: const {
        'salary': {'offerA': 8, 'offerB': 9},
        'culture': {'offerA': 9, 'offerB': 7},
        'growth': {'offerA': 9, 'offerB': 8},
        'commute': {'offerA': 7, 'offerB': 8},
      },
      status: DecisionStatus.active,
      createdAt: now.subtract(const Duration(days: 9)),
      updatedAt: now.subtract(const Duration(days: 3)),
    ),
    Decision(
      id: 'apartment',
      title: 'Apartment Options',
      description:
          'Choose the best apartment for price, location, and comfort.',
      category: 'Home',
      options: const [
        DecisionOption(id: 'aptA', name: 'Riverside Apartment'),
        DecisionOption(id: 'aptB', name: 'Downtown Studio'),
      ],
      criteria: const [
        Criterion(id: 'rent', name: 'Rent Value', weight: 40, isCost: true),
        Criterion(id: 'location', name: 'Location', weight: 35),
        Criterion(id: 'space', name: 'Space', weight: 25),
      ],
      ratings: const {
        'rent': {'aptA': 7, 'aptB': 8},
        'location': {'aptA': 8, 'aptB': 9},
        'space': {'aptA': 9, 'aptB': 6},
      },
      status: DecisionStatus.completed,
      createdAt: now.subtract(const Duration(days: 50)),
      updatedAt: now.subtract(const Duration(days: 18)),
    ),
    Decision(
      id: 'phone',
      title: 'Smartphone Upgrade',
      description:
          'Shortlist my next phone based on camera, battery, and value.',
      category: 'Technology',
      options: const [
        DecisionOption(id: 'phoneA', name: 'Phone A'),
        DecisionOption(id: 'phoneB', name: 'Phone B'),
      ],
      criteria: const [
        Criterion(id: 'camera', name: 'Camera', weight: 35),
        Criterion(id: 'battery', name: 'Battery', weight: 35),
        Criterion(id: 'value', name: 'Value', weight: 30, isCost: true),
      ],
      ratings: const {
        'camera': {'phoneA': 8, 'phoneB': 9},
        'battery': {'phoneA': 9, 'phoneB': 8},
        'value': {'phoneA': 8, 'phoneB': 7},
      },
      status: DecisionStatus.draft,
      createdAt: now.subtract(const Duration(days: 4)),
      updatedAt: now.subtract(const Duration(days: 1)),
    ),
  ];
}
