class GameItem {
  final String id;
  final String name; // e.g., "Medicine"
  final String category; // "Need" or "Want" (Case insensitive in logic)
  final String icon; // Emoji (💊) or Image URL

  GameItem({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
  });

  factory GameItem.fromMap(Map<String, dynamic> data) {
    return GameItem(
      id: data['id'] ?? '',
      name: data['name'] ?? 'Unknown Item',
      category: data['category'] ?? 'Want',
      icon: data['icon'] ?? '📦', // Default icon if missing
    );
  }
}
