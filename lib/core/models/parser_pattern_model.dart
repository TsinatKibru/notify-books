class ParserPatternModel {
  final int? id;
  final String name;
  final String pattern;
  final String transactionType; // 'credit' or 'debit'
  final String sourceLabel;
  final bool isBuiltin;
  final bool isActive;

  ParserPatternModel({
    this.id,
    required this.name,
    required this.pattern,
    required this.transactionType,
    required this.sourceLabel,
    required this.isBuiltin,
    required this.isActive,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'pattern': pattern,
      'transaction_type': transactionType,
      'source_label': sourceLabel,
      'is_builtin': isBuiltin ? 1 : 0,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory ParserPatternModel.fromMap(Map<String, dynamic> map) {
    return ParserPatternModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      pattern: map['pattern'] as String,
      transactionType: map['transaction_type'] as String,
      sourceLabel: map['source_label'] as String,
      isBuiltin: (map['is_builtin'] as int) == 1,
      isActive: (map['is_active'] as int) == 1,
    );
  }

  ParserPatternModel copyWith({
    int? id,
    String? name,
    String? pattern,
    String? transactionType,
    String? sourceLabel,
    bool? isBuiltin,
    bool? isActive,
  }) {
    return ParserPatternModel(
      id: id ?? this.id,
      name: name ?? this.name,
      pattern: pattern ?? this.pattern,
      transactionType: transactionType ?? this.transactionType,
      sourceLabel: sourceLabel ?? this.sourceLabel,
      isBuiltin: isBuiltin ?? this.isBuiltin,
      isActive: isActive ?? this.isActive,
    );
  }
}
