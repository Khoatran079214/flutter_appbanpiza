class Promo {
  final String code;
  final double percent; // ví dụ 10 = giảm 10%
  final bool isActive;
  final double minOrder; // đơn tối thiểu để áp dụng

  const Promo({
    required this.code,
    required this.percent,
    this.isActive = true,
    this.minOrder = 0,
  });

  Promo copyWith({
    String? code,
    double? percent,
    bool? isActive,
    double? minOrder,
  }) {
    return Promo(
      code: code ?? this.code,
      percent: percent ?? this.percent,
      isActive: isActive ?? this.isActive,
      minOrder: minOrder ?? this.minOrder,
    );
  }
}
