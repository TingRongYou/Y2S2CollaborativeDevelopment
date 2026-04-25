class MemoryItem {
  final String id;
  final String name; // e.g., "Apple"
  final String icon; // Emoji 🍎 or URL

  MemoryItem({required this.id, required this.name, required this.icon});

  factory MemoryItem.fromMap(Map<String, dynamic> data) {
    return MemoryItem(
      id: data['id'] ?? '',
      name: data['name'] ?? 'Unknown',
      icon: data['icon'] ?? '❓',
    );
  }
}
