enum TxnType { income, expense }

class FinanceTxn {
  final String id;
  String title;
  double amount;
  String category;
  TxnType type;
  DateTime dateTime;

  FinanceTxn({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.type,
    required this.dateTime,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'amount': amount,
        'category': category,
        'type': type.index,
        'dateTime': dateTime.millisecondsSinceEpoch,
      };

  factory FinanceTxn.fromMap(Map<String, dynamic> map) => FinanceTxn(
        id: map['id'],
        title: map['title'],
        amount: (map['amount'] as num).toDouble(),
        category: map['category'],
        type: TxnType.values[map['type'] ?? 1],
        dateTime: DateTime.fromMillisecondsSinceEpoch(map['dateTime']),
      );
}
