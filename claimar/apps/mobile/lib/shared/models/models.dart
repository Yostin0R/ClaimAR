import 'dart:typed_data';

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

/// Póliza del asegurado: define qué tipos de siniestro cubre.
class Policy {
  const Policy({
    required this.number,
    required this.holderId,
    required this.plan,
    required this.vehicle,
    required this.coveredTypes,
    this.exclusions = const [],
  });

  final String number;
  final String holderId;
  final String plan;
  final Vehicle vehicle;
  final Set<AccidentType> coveredTypes;
  final List<String> exclusions;
}

/// Revisión del inspector sobre el análisis de la IA.
class InspectorReview {
  const InspectorReview({
    required this.inspectorName,
    required this.confirmed,
    required this.severity,
    required this.coverage,
    required this.notes,
    required this.requiresVisit,
    required this.date,
  });

  final String inspectorName;

  /// true = confirmó a la IA; false = la rectificó.
  final bool confirmed;
  final Severity severity;
  final CoverageSuggestion coverage;
  final String notes;
  final bool requiresVisit;
  final DateTime date;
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
    this.image,
    this.gpsDelTelefono = false,
    this.avisosCalidad = const [],
  });

  final PhotoAngle angle;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final double accuracy;
  final bool fromGallery;
  bool synced;

  /// JPEG o PNG de la captura. Nulo en las fotos de demo.
  final Uint8List? image;

  /// true si latitud/longitud vienen del GPS del teléfono al tomar la foto;
  /// false si se usó la ubicación declarada del siniestro (sin señal).
  final bool gpsDelTelefono;

  /// Problemas de calidad que la persona decidió aceptar ("usar igual").
  /// El perito los ve como aviso.
  final List<String> avisosCalidad;

  /// Texto corto del origen de la ubicación (las fotos de demo traen GPS).
  String get resumenUbicacion => gpsDelTelefono || image == null
      ? 'GPS ±${accuracy.round()} m'
      : 'Ubicación del reporte (sin GPS)';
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
    this.origin = CaseOrigin.campo,
    this.reportedById,
    this.reportedByName,
    this.severityIa,
    this.severityConfidence,
    this.coverageIa,
    this.coverageReason,
    this.review,
    List<String>? fraudFlags,
    List<Damage>? damages,
    List<CasePhoto>? photos,
    this.synced = true,
    this.favorite = false,
  }) : fraudFlags = fraudFlags ?? [],
       damages = damages ?? [],
       photos = photos ?? [];

  final CaseOrigin origin;
  final String? reportedById;
  final String? reportedByName;
  CoverageSuggestion? coverageIa;
  String? coverageReason;
  InspectorReview? review;

  /// Severidad vigente: la del inspector si ya revisó, si no la de la IA.
  Severity? get effectiveSeverity => review?.severity ?? severityIa;

  /// Cobertura vigente: la del inspector si ya revisó, si no la de la IA.
  CoverageSuggestion? get effectiveCoverage => review?.coverage ?? coverageIa;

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
  String inspectorName;
  Severity? severityIa;
  double? severityConfidence;
  List<String> fraudFlags;
  List<Damage> damages;
  List<CasePhoto> photos;
  bool synced;
  bool favorite;

  bool get hasAnalysis => severityIa != null;

  int get requiredPhotosTaken =>
      photos.where((p) => p.angle.required).map((p) => p.angle).toSet().length;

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
