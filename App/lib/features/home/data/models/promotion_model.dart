class Promotion {
  final String id;
  final String code;
  final String discountType;
  final double amount;
  final DateTime expirationDate;
  final bool active;
  final List<String> productIds;

  Promotion({
    required this.id,
    required this.code,
    required this.discountType,
    required this.amount,
    required this.expirationDate,
    required this.active,
    required this.productIds,
  });

  factory Promotion.fromJson(Map<String, dynamic> json) {
    return Promotion(
      id: json['_id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      discountType: json['discountType']?.toString() ?? 'percentage',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      expirationDate: json['expirationDate'] != null
          ? DateTime.tryParse(json['expirationDate'].toString()) ?? DateTime.now()
          : DateTime.now(),
      active: json['active'] ?? true,
      productIds: (json['productIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  String get displayDiscount =>
      discountType == 'percentage' ? '${amount.toInt()}% OFF' : '${amount.toInt()} ETB OFF';

  bool get isExpired => DateTime.now().isAfter(expirationDate);
}
