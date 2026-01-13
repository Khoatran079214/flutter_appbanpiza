class Pizza {
  final String id;
  final String name;
  final String description;
  final double price;
  final String image; // asset path
  final double rating;

  const Pizza({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.rating,
  });

  Pizza copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? image,
    double? rating,
  }) {
    return Pizza(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      image: image ?? this.image,
      rating: rating ?? this.rating,
    );
  }
}
