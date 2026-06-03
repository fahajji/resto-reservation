class RestaurantTable {
  final int id;
  final int restaurantId;
  final int tableNumber;
  final int capacity;
  final bool isOccupied;
  final bool? isNumberDuplicate;
  final int? minRequiredCapacity;

  RestaurantTable({
    required this.id,
    required this.restaurantId,
    required this.tableNumber,
    required this.capacity,
    required this.isOccupied,
    this.isNumberDuplicate,
    this.minRequiredCapacity,
  });

  factory RestaurantTable.fromJson(Map<String, dynamic> json) {
    return RestaurantTable(
      id: json['id'] as int,
      restaurantId: json['restaurant'] as int,
      tableNumber: json['table_number'] as int,
      capacity: json['capacity'] as int,
      isOccupied: json['is_occupied'] as bool? ?? false,
      isNumberDuplicate: json['is_number_duplicate'],
      minRequiredCapacity: json['min_required_capacity'] ?? 1,    );
  }
}