import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Location Model
class LocationModel {
  final String id;
  final String userId;
  final String name;
  final double latitude;
  final double longitude;
  final double radius; // in meters
  final String? address;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isActive;
  final String status; // e.g. 'active' or 'triggered'
  final int reminderCount;
  final List<String>? reminders;

  LocationModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radius,
    this.address,
    required this.createdAt,
    this.updatedAt,
    this.isActive = true,
    this.reminderCount = 0,
    this.reminders,
    this.status = 'active',
  });

  /// Get LatLng for Google Maps
  LatLng get latLng => LatLng(latitude, longitude);

  /// Create from Firestore document
  factory LocationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final reminders = data['reminders'] as List<dynamic>? ?? [];
    return LocationModel(
      id: doc.id,
      userId: data['userId'] ?? '', // Will be set by the service
      name: data['name'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      radius: (data['radius'] ?? 100.0).toDouble(),
      address: data['address'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
      isActive: data['isActive'] ?? true,
      status: data['status'] ?? 'active',
      reminderCount: reminders.length,
      reminders: reminders.map((e) => e.toString()).toList(),
    );
  }

  /// Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
      'address': address,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'isActive': isActive,
      'status': status,
      'reminderCount': reminderCount,
      'reminders': reminders ?? [],
    };
  }

  /// Copy with method
  LocationModel copyWith({
    String? id,
    String? userId,
    String? name,
    double? latitude,
    double? longitude,
    double? radius,
    String? address,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    int? reminderCount,
    List<String>? reminders,
    String? status,
  }) {
    return LocationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radius: radius ?? this.radius,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      reminderCount: reminderCount ?? this.reminderCount,
      reminders: reminders ?? this.reminders,
      status: status ?? this.status,
    );
  }
}

/// Notification History Model
class NotificationHistoryModel {
  final String id;
  final String userId;
  final String locationId;
  final String locationName;
  final List<String> reminderTitles;
  final DateTime triggeredAt;
  final String triggerType; // 'enter' or 'exit'

  NotificationHistoryModel({
    required this.id,
    required this.userId,
    required this.locationId,
    required this.locationName,
    required this.reminderTitles,
    required this.triggeredAt,
    required this.triggerType,
  });

  /// Create from Firestore document
  factory NotificationHistoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotificationHistoryModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      locationId: data['locationId'] ?? '',
      locationName: data['locationName'] ?? '',
      reminderTitles: List<String>.from(data['reminderTitles'] ?? []),
      triggeredAt: (data['triggeredAt'] as Timestamp).toDate(),
      triggerType: data['triggerType'] ?? 'enter',
    );
  }

  /// Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'locationId': locationId,
      'locationName': locationName,
      'reminderTitles': reminderTitles,
      'triggeredAt': Timestamp.fromDate(triggeredAt),
      'triggerType': triggerType,
    };
  }
}
