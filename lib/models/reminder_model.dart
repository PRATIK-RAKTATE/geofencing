import 'package:cloud_firestore/cloud_firestore.dart';

/// Reminder Model
class ReminderModel {
  final String id;
  final String locationId;
  final String title;
  final String? description;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastTriggered;
  final int triggerCount;
  final DateTime? reminderDate; // Optional custom date for reminder
  final bool hasTriggeredToday; // Prevents multiple popups per day
  final String?
  lastTriggeredDate; // Date string (YYYY-MM-DD) to track which day was triggered

  ReminderModel({
    required this.id,
    required this.locationId,
    required this.title,
    this.description,
    this.isActive = true,
    required this.createdAt,
    this.lastTriggered,
    this.triggerCount = 0,
    this.reminderDate,
    this.hasTriggeredToday = false,
    this.lastTriggeredDate,
  });

  /// Create from Firestore document
  factory ReminderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReminderModel(
      id: doc.id,
      locationId: data['locationId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'],
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastTriggered: data['lastTriggered'] != null
          ? (data['lastTriggered'] as Timestamp).toDate()
          : null,
      triggerCount: data['triggerCount'] ?? 0,
      reminderDate: data['reminderDate'] != null
          ? (data['reminderDate'] as Timestamp).toDate()
          : null,
      hasTriggeredToday: data['hasTriggeredToday'] ?? false,
      lastTriggeredDate: data['lastTriggeredDate'] as String?,
    );
  }

  /// Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'locationId': locationId,
      'title': title,
      'description': description,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastTriggered': lastTriggered != null
          ? Timestamp.fromDate(lastTriggered!)
          : null,
      'triggerCount': triggerCount,
      'reminderDate': reminderDate != null
          ? Timestamp.fromDate(reminderDate!)
          : null,
      'hasTriggeredToday': hasTriggeredToday,
      'lastTriggeredDate': lastTriggeredDate,
    };
  }

  /// Copy with method
  ReminderModel copyWith({
    String? id,
    String? locationId,
    String? title,
    String? description,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastTriggered,
    int? triggerCount,
    DateTime? reminderDate,
    bool? hasTriggeredToday,
    String? lastTriggeredDate,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      locationId: locationId ?? this.locationId,
      title: title ?? this.title,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastTriggered: lastTriggered ?? this.lastTriggered,
      triggerCount: triggerCount ?? this.triggerCount,
      reminderDate: reminderDate ?? this.reminderDate,
      hasTriggeredToday: hasTriggeredToday ?? this.hasTriggeredToday,
      lastTriggeredDate: lastTriggeredDate ?? this.lastTriggeredDate,
    );
  }
}
