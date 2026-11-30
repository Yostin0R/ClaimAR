import 'package:flutter/material.dart';

import '../../core/constants/enums.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.phone,
  });

  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final String phone;

  String get initials => fullName
      .split(' ')
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0])
      .join();
}

class Vehicle {
  const Vehicle({
    required this.plate,
    required this.brand,
    required this.model,
    required this.year,
    required this.color,
    required this.policyNumber,
    this.vin = '',
    this.ownerName = 'Asegurado (anonimizado)',
  });

  final String plate;
  final String brand;
  final String model;
  final int year;
  final String color;
  final String policyNumber;
  final String vin;
  final String ownerName;

  String get description => '$brand $model $year';
}

class Damage {
  const Damage({
    required this.part,
    required this.severity,
    required this.confidence,
    required this.description,
  });

  final VehiclePart part;
  final Severity severity;
  final double confidence;
  final String description;
}

class CasePhoto {
  CasePhoto({
    required this.angle,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    this.accuracy = 8,
    this.fromGallery = false,
    this.synced = false,
  });

  final PhotoAngle angle;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final double accuracy;
  final bool fromGallery;
  bool synced;
}

class ClaimCase {
  ClaimCase({
    required this.id,
    required this.caseNumber,
    required this.vehicle,
    required this.status,
    required this.accidentType,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.accidentDateTime,
    required this.description,
    required this.inspectorName,
    this.severityIa,
    this.severityConfidence,
    List<String>? fraudFlags,
    List<Damage>? damages,
    List<CasePhoto>? photos,
    this.synced = true,
  })  : fraudFlags = fraudFlags ?? [],
        damages = damages ?? [],
        photos = photos ?? [];

  final String id;
  final String caseNumber;
  final Vehicle vehicle;
  CaseStatus status;
  final AccidentType accidentType;
  final double latitude;
  final double longitude;
  final String address;
  final DateTime accidentDateTime;
  final String description;
  final String inspectorName;
  Severity? severityIa;
  double? severityConfidence;
  List<String> fraudFlags;
  List<Damage> damages;
  List<CasePhoto> photos;
  bool synced;

  bool get hasAnalysis => severityIa != null;

  int get requiredPhotosTaken => photos
      .where((p) => p.angle.required)
      .map((p) => p.angle)
      .toSet()
      .length;

  CasePhoto? photoFor(PhotoAngle angle) {
    for (final p in photos) {
      if (p.angle == angle) return p;
    }
    return null;
  }

  Severity? severityForPart(VehiclePart part) {
    for (final d in damages) {
      if (d.part == part) return d.severity;
    }
    return null;
  }
}

enum NotificationKind {
  nuevoCaso(Icons.assignment_ind),
  cambioEstado(Icons.sync_alt),
  syncCompleta(Icons.cloud_done),
  analisisIa(Icons.auto_awesome);

  const NotificationKind(this.icon);
  final IconData icon;
}

class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    required this.kind,
    this.caseId,
    this.read = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime date;
  final NotificationKind kind;
  final String? caseId;
  bool read;
}
