class Transaction {
  const Transaction({required this.id, required this.title, required this.category, required this.amount, required this.date, required this.isIncome});
  final String id;
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final bool isIncome;

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'category': category, 'amount': amount, 'date': date.toIso8601String(), 'isIncome': isIncome};
  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    id: json['id'] as String, title: json['title'] as String, category: json['category'] as String,
    amount: (json['amount'] as num).toDouble(), date: DateTime.parse(json['date'] as String), isIncome: json['isIncome'] as bool,
  );
}
