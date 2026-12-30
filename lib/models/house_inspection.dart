enum ConditionRating {
  good,
  fair,
  needsRepair,
}

extension ConditionRatingX on ConditionRating {
  String get label {
    switch (this) {
      case ConditionRating.good:
        return 'Good';
      case ConditionRating.fair:
        return 'Fair';
      case ConditionRating.needsRepair:
        return 'Needs Repair';
    }
  }
}

enum DamageSeverity {
  low,
  moderate,
  high,
}

extension DamageSeverityX on DamageSeverity {
  String get label {
    switch (this) {
      case DamageSeverity.low:
        return 'Low';
      case DamageSeverity.moderate:
        return 'Moderate';
      case DamageSeverity.high:
        return 'High';
    }
  }
}

enum PhotoTag {
  roomOverview,
  damage,
  furniture,
  meterReading,
}

extension PhotoTagX on PhotoTag {
  String get label {
    switch (this) {
      case PhotoTag.roomOverview:
        return 'Overview';
      case PhotoTag.damage:
        return 'Damage';
      case PhotoTag.furniture:
        return 'Furniture';
      case PhotoTag.meterReading:
        return 'Meter';
    }
  }
}

class FurnitureItem {
  const FurnitureItem({
    required this.id,
    required this.name,
    required this.status,
    this.note = '',
  });

  final String id;
  final String name;
  final ConditionRating status;
  final String note;

  FurnitureItem copyWith({
    ConditionRating? status,
    String? note,
  }) {
    return FurnitureItem(
      id: id,
      name: name,
      status: status ?? this.status,
      note: note ?? this.note,
    );
  }
}

class ExistingDamage {
  const ExistingDamage({
    required this.id,
    required this.description,
    required this.severity,
    required this.recordedAt,
  });

  final String id;
  final String description;
  final DamageSeverity severity;
  final DateTime recordedAt;
}

class PhotoRecord {
  const PhotoRecord({
    required this.id,
    required this.caption,
    required this.fileRef,
    required this.tag,
    required this.capturedAt,
  });

  final String id;
  final String caption;
  final String fileRef;
  final PhotoTag tag;
  final DateTime capturedAt;
}

class RoomInspection {
  const RoomInspection({
    required this.id,
    required this.roomName,
    required this.condition,
    this.furniture = const [],
    this.damages = const [],
    this.notes = '',
    this.photos = const [],
  });

  final String id;
  final String roomName;
  final ConditionRating condition;
  final List<FurnitureItem> furniture;
  final List<ExistingDamage> damages;
  final String notes;
  final List<PhotoRecord> photos;

  RoomInspection copyWith({
    ConditionRating? condition,
    List<FurnitureItem>? furniture,
    List<ExistingDamage>? damages,
    String? notes,
    List<PhotoRecord>? photos,
  }) {
    return RoomInspection(
      id: id,
      roomName: roomName,
      condition: condition ?? this.condition,
      furniture: furniture ?? this.furniture,
      damages: damages ?? this.damages,
      notes: notes ?? this.notes,
      photos: photos ?? this.photos,
    );
  }
}

class HouseInspectionReport {
  const HouseInspectionReport({
    required this.id,
    required this.propertyName,
    required this.inspectorName,
    required this.inspectionDate,
    required this.rooms,
    this.overallNotes = '',
  });

  final String id;
  final String propertyName;
  final String inspectorName;
  final DateTime inspectionDate;
  final List<RoomInspection> rooms;
  final String overallNotes;

  int get totalFurniture =>
      rooms.fold(0, (sum, room) => sum + room.furniture.length);

  int get totalDamages =>
      rooms.fold(0, (sum, room) => sum + room.damages.length);

  int get totalPhotos => rooms.fold(0, (sum, room) => sum + room.photos.length);

  int get roomsNeedingRepair => rooms
      .where((room) => room.condition == ConditionRating.needsRepair)
      .length;

  HouseInspectionReport copyWith({
    List<RoomInspection>? rooms,
    String? overallNotes,
  }) {
    return HouseInspectionReport(
      id: id,
      propertyName: propertyName,
      inspectorName: inspectorName,
      inspectionDate: inspectionDate,
      rooms: rooms ?? this.rooms,
      overallNotes: overallNotes ?? this.overallNotes,
    );
  }
}
