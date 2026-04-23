class ActivityLog {
  final String id, action, details;
  final DateTime timestamp;

  ActivityLog({
    required this.id, required this.action, required this.details,
    required this.timestamp,
  });

  factory ActivityLog.fromMap(Map<dynamic, dynamic> map) {
    return ActivityLog(
      id: map['id'] ?? '',
      action: map['action'] ?? '',
      details: map['details'] ?? '',
      timestamp: DateTime.parse(map['timestamp'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'action': action, 'details': details,
    'timestamp': timestamp.toIso8601String(),
  };
}
