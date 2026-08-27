class UserPreferences {
  final List<String> dietary;
  final int familySize;
  final double monthlyBudget;
  final String selectedStore;

  const UserPreferences({
    this.dietary = const ['balanced'],
    this.familySize = 1,
    this.monthlyBudget = 15000,
    this.selectedStore = '',
  });

  double get weeklyBudget => monthlyBudget / 4;

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      dietary: (json['dietary'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          ['balanced'],
      familySize: (json['familySize'] as num?)?.toInt() ?? 1,
      monthlyBudget: (json['monthlyBudget'] as num?)?.toDouble() ?? 15000,
      selectedStore: json['selectedStore'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'dietary': dietary,
        'familySize': familySize,
        'monthlyBudget': monthlyBudget,
        'selectedStore': selectedStore,
      };

  UserPreferences copyWith({
    List<String>? dietary,
    int? familySize,
    double? monthlyBudget,
    String? selectedStore,
  }) {
    return UserPreferences(
      dietary: dietary ?? this.dietary,
      familySize: familySize ?? this.familySize,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      selectedStore: selectedStore ?? this.selectedStore,
    );
  }
}
