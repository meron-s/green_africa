class CartItem {
  final String id;
  final String name; // Renamed for consistency
  final String image; // Renamed for consistency
  final String unit; // Added unit (e.g., kg, liter)
  final double price;
  final int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.image,
    required this.unit,
    required this.price,
    this.quantity = 1,
  });

  /// Calculates the total price for this specific line item
  double get totalItemPrice => price * quantity;

  /// Returns a new instance with updated fields (crucial for Riverpod state)
  CartItem copyWith({
    String? id,
    String? name,
    String? image,
    String? unit,
    double? price,
    int? quantity,
  }) {
    return CartItem(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      unit: unit ?? this.unit,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
    );
  }

  /// Converts the object to a Map (useful if you want to save to Local Storage/Firebase)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'unit': unit,
      'price': price,
      'quantity': quantity,
    };
  }

  /// Creates a CartItem from a Map
  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      image: map['image'] ?? '',
      unit: map['unit'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      quantity: map['quantity'] ?? 1,
    );
  }

  /// Converts to JSON for storage
  Map<String, dynamic> toJson() => toMap();

  /// Creates from JSON
  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem.fromMap(json);
}