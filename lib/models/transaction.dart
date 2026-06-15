/// Representa um lançamento financeiro (receita ou despesa).
///
/// Obs.: o nome é "TransactionRecord" (e não "Transaction") porque o
/// pacote sqflite já possui uma classe chamada "Transaction" — usar o
/// mesmo nome causaria conflito de importação.
class TransactionRecord {
  final int? id;
  final String title;
  final double amount;

  /// 'receita' ou 'despesa'
  final String type;

  final String category;
  final DateTime date;

  TransactionRecord({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'date': date.toIso8601String(),
    };
  }

  factory TransactionRecord.fromMap(Map<String, dynamic> map) {
    return TransactionRecord(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: map['type'] as String,
      category: map['category'] as String,
      date: DateTime.parse(map['date'] as String),
    );
  }
}
