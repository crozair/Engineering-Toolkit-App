// substance_data.dart

class Substance {
  final String name;
  final double p1;
  final double t1;
  final double hvap;
  final bool isCustom;

  const Substance({
    required this.name,
    required this.p1,
    required this.t1,
    required this.hvap,
    this.isCustom = false,
  });

  factory Substance.fromJson(Map<String, dynamic> json) {
    return Substance(
      // Handles type safety for numbers coming from JSON
      name: json['name'] as String,
      p1: json['p1'] is int
          ? (json['p1'] as int).toDouble()
          : json['p1'] as double,
      t1: json['t1'] is int
          ? (json['t1'] as int).toDouble()
          : json['t1'] as double,
      hvap: json['hvap'] is int
          ? (json['hvap'] as int).toDouble()
          : json['hvap'] as double,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'p1': p1,
      't1': t1,
      'hvap': hvap,
      'isCustom': isCustom,
    };
  }
}

// Placeholder for user input
const Substance customSubstancePlaceholder = Substance(
  name: 'Other / Custom Input',
  p1: 0.0,
  t1: 0.0,
  hvap: 0.0,
  isCustom: false,
);

// Predefined substances list
const List<Substance> predefinedSubstances = [
  Substance(
    name: 'Water',
    p1: 101.325, // kPa
    t1: 100.0, // °C
    hvap: 40.7, // kJ/mol
  ),
  Substance(name: 'Ethanol', p1: 101.325, t1: 78.3, hvap: 38.6),
  Substance(name: 'Methanol', p1: 101.325, t1: 64.7, hvap: 35.2),
];
