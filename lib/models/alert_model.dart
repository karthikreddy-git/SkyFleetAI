enum AlertPriority { critical, high, medium, low }
enum AlertCategory { security, health, driving, gps, system }

class VehicleAlert {
  final String id;
  final String type;
  final String icon;
  final String title;
  final String description;
  final DateTime timestamp;
  final String location;
  final AlertPriority priority;
  final AlertCategory category;
  bool isRead;

  VehicleAlert({
    required this.id,
    required this.type,
    required this.icon,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.location,
    required this.priority,
    required this.category,
    this.isRead = false,
  });

  VehicleAlert copyWith({
    String? id,
    String? type,
    String? icon,
    String? title,
    String? description,
    DateTime? timestamp,
    String? location,
    AlertPriority? priority,
    AlertCategory? category,
    bool? isRead,
  }) {
    return VehicleAlert(
      id: id ?? this.id,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      title: title ?? this.title,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
      location: location ?? this.location,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      isRead: isRead ?? this.isRead,
    );
  }
}
