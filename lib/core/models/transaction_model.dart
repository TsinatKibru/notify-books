class TransactionModel {
  final int? id;
  final double amount;
  final String type; // 'credit' or 'debit'
  final String description;
  final String source; // 'telebirr' | 'cbe' | 'awash' | 'dashen' | 'boa' | 'manual' | 'unknown'
  final int timestamp; // Unix epoch milliseconds (UTC)
  final String? rawText;
  final String? packageName;
  final bool isManual;
  final int createdAt;

  TransactionModel({
    this.id,
    required this.amount,
    required this.type,
    required this.description,
    required this.source,
    required this.timestamp,
    this.rawText,
    this.packageName,
    required this.isManual,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'type': type,
      'description': description,
      'source': source,
      'timestamp': timestamp,
      'raw_text': rawText,
      'package_name': packageName,
      'is_manual': isManual ? 1 : 0,
      'created_at': createdAt,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      type: map['type'] as String,
      description: map['description'] as String,
      source: map['source'] as String,
      timestamp: map['timestamp'] as int,
      rawText: map['raw_text'] as String?,
      packageName: map['package_name'] as String?,
      isManual: (map['is_manual'] as int) == 1,
      createdAt: map['created_at'] as int,
    );
  }

  TransactionModel copyWith({
    int? id,
    double? amount,
    String? type,
    String? description,
    String? source,
    int? timestamp,
    String? rawText,
    String? packageName,
    bool? isManual,
    int? createdAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      description: description ?? this.description,
      source: source ?? this.source,
      timestamp: timestamp ?? this.timestamp,
      rawText: rawText ?? this.rawText,
      packageName: packageName ?? this.packageName,
      isManual: isManual ?? this.isManual,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
