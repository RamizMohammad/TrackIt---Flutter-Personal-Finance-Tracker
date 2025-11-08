class Budget {
  double monthlyBudget;
  Budget({required this.monthlyBudget});

  Map<String, dynamic> toMap() => {'monthlyBudget': monthlyBudget};
  factory Budget.fromMap(Map<String, dynamic> map) =>
      Budget(monthlyBudget: (map['monthlyBudget'] as num).toDouble());
}
