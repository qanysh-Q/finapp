class TransactionCategories {
  const TransactionCategories._();

  static const expenses = [
    'Продукты',
    'Кафе',
    'Доставка',
    'Транспорт',
    'Бензин',
    'Жильё',
    'Коммунальные',
    'Связь и интернет',
    'Покупки',
    'Одежда',
    'Здоровье',
    'Образование',
    'Развлечения',
    'Подписки',
    'Путешествия',
    'Спорт',
    'Питомцы',
    'Подарки',
    'Кредиты',
    'Другое',
  ];
  static const incomes = [
    'Зарплата',
    'Подработка',
    'Фриланс',
    'Бизнес',
    'Кэшбэк',
    'Подарок',
    'Продажа',
    'Инвестиции',
    'Другое',
  ];

  static const icons = <String, String>{
    'Продукты': '🛒',
    'Кафе': '☕',
    'Доставка': '🥡',
    'Еда': '🍽️',
    'Покупки': '🛍️',
    'Транспорт': '🚕',
    'Бензин': '⛽',
    'Жильё': '🏠',
    'Коммунальные': '💡',
    'Связь и интернет': '📡',
    'Связь': '📱',
    'Одежда': '👟',
    'Подписки': '📺',
    'Путешествия': '🚀',
    'Питомцы': '🐾',
    'Кредиты': '💳',
    'Доход': '💸',
    'Расход': '🧾',
    'Здоровье': '💊',
    'Развлечения': '🕹️',
    'Спорт': '🏆',
    'Образование': '📚',
    'Зарплата': '💼',
    'Подработка': '🧰',
    'Фриланс': '💻',
    'Бизнес': '🏢',
    'Кэшбэк': '🪙',
    'Подарок': '🎁',
    'Продажа': '📦',
    'Инвестиции': '📈',
    'Другое': '✨',
  };

  static String iconFor(String category) => icons[category] ?? '✨';

  static List<String> forType(bool isIncome) => isIncome ? incomes : expenses;
}

class Transaction {
  const Transaction({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.isIncome,
    this.comment = '',
    this.tags = const [],
  });

  final String id;
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final bool isIncome;
  final String comment;
  final List<String> tags;

  Transaction copyWith({
    String? title,
    String? category,
    double? amount,
    DateTime? date,
    bool? isIncome,
    String? comment,
    List<String>? tags,
  }) => Transaction(
    id: id,
    title: title ?? this.title,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    isIncome: isIncome ?? this.isIncome,
    comment: comment ?? this.comment,
    tags: tags ?? this.tags,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'amount': amount,
    'date': date.toIso8601String(),
    'isIncome': isIncome,
    'comment': comment,
    'tags': tags,
  };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    id: json['id'] as String,
    title: json['title'] as String,
    category: json['category'] as String? ?? 'Другое',
    amount: (json['amount'] as num).toDouble(),
    date: DateTime.parse(json['date'] as String),
    isIncome: json['isIncome'] as bool,
    comment: json['comment'] as String? ?? '',
    tags: (json['tags'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList(),
  );
}
