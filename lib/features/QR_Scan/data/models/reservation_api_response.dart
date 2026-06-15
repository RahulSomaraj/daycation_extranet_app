import 'package:extranet_app/features/QR_Scan/domain/entities/reservation.dart';

int? _readInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return int.tryParse(trimmed);
  }
  if (value is Map) {
    final m = Map<String, dynamic>.from(value);
    for (final key in [
      'id',
      'passInstanceId',
      'pass_instance_id',
      'passId',
      'pass_id',
    ]) {
      final nested = _readInt(m[key]);
      if (nested != null) return nested;
    }
  }
  return null;
}

int _readIntOrZero(dynamic value) => _readInt(value) ?? 0;

double? _readDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return double.tryParse(trimmed);
  }
  return null;
}

double _readDoubleOrZero(dynamic value) => _readDouble(value) ?? 0;

class ReservationApiResponse {
  ReservationApiResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory ReservationApiResponse.fromJson(Map<String, dynamic> json) {
    return ReservationApiResponse(
      status: json['status'] as bool? ?? false,
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 0,
      message: json['message'] as String? ?? '',
      data: json['data'] == null
          ? null
          : ReservationDataDto.fromJson(json['data'] as Map<String, dynamic>),
    );
  }

  final bool status;
  final int statusCode;
  final String message;
  final ReservationDataDto? data;
}

class ReservationDataDto {
  ReservationDataDto({
    required this.id,
    required this.confirmationNumber,
    required this.status,
    required this.checkIn,
    required this.reservationDate,
    required this.propertyName,
    required this.guestName,
    required this.items,
    required this.passes,
  });

  factory ReservationDataDto.fromJson(Map<String, dynamic> json) {
    final property = json['property'] as Map<String, dynamic>?;
    final guest = json['guest'] as Map<String, dynamic>?;
    final rawItems = (json['items'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>();
    final rawPasses = (json['passes'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>();
    final firstItemReservationDate = rawItems
        .map((item) => item['reservationDate'] as String?)
        .firstWhere(
          (value) => value != null && value.trim().isNotEmpty,
          orElse: () => null,
        );

    return ReservationDataDto(
      id: _readIntOrZero(json['id']),
      confirmationNumber: json['confirmationNumber'] as String? ?? '',
      status: json['status'] as String? ?? '',
      checkIn: DateTime.tryParse(json['checkIn'] as String? ?? ''),
      reservationDate:
          (json['reservationDate'] as String?) ?? firstItemReservationDate,
      propertyName: property?['name'] as String? ?? '',
      guestName: guest?['name'] as String? ?? '',
      items: rawItems.map(ReservationItemDto.fromJson).toList(),
      passes: rawPasses.map(ReservationPassSummaryDto.fromJson).toList(),
    );
  }

  final int id;
  final String confirmationNumber;
  final String status;
  final DateTime? checkIn;
  final String? reservationDate;
  final String propertyName;
  final String guestName;
  final List<ReservationItemDto> items;
  final List<ReservationPassSummaryDto> passes;

  Reservation toEntity() {
    return Reservation(
      id: id,
      confirmationNumber: confirmationNumber,
      status: status,
      checkIn: checkIn,
      reservationDate: reservationDate,
      propertyName: propertyName,
      guestName: guestName,
      items: items.map((e) => e.toEntity()).toList(),
      passes: passes.map((e) => e.toEntity()).toList(),
    );
  }
}

class ReservationPassSummaryDto {
  ReservationPassSummaryDto({
    required this.passId,
    required this.checkedIn,
    required this.passInstances,
  });

  factory ReservationPassSummaryDto.fromJson(Map<String, dynamic> json) {
    final rawInstances =
        json['passInstanceIds'] as List<dynamic>? ?? <dynamic>[];
    return ReservationPassSummaryDto(
      passId: _readIntOrZero(json['passId']),
      checkedIn: json['checkedIn'] as bool? ?? false,
      passInstances: rawInstances
          .map(ReservationPassInstanceDto.fromJson)
          .whereType<ReservationPassInstanceDto>()
          .toList(),
    );
  }

  final int passId;
  final bool checkedIn;
  final List<ReservationPassInstanceDto> passInstances;

  ReservationPassSummary toEntity() {
    return ReservationPassSummary(
      passId: passId,
      checkedIn: checkedIn,
      passInstances: passInstances.map((e) => e.toEntity()).toList(),
    );
  }
}

class ReservationPassInstanceDto {
  ReservationPassInstanceDto({required this.id, required this.passCode});

  static ReservationPassInstanceDto? fromJson(dynamic value) {
    if (value is Map<String, dynamic>) {
      return ReservationPassInstanceDto(
        id: _readIntOrZero(value['id']),
        passCode: value['passCode'] as String? ?? '',
      );
    }
    final id = _readInt(value);
    if (id == null) return null;
    return ReservationPassInstanceDto(id: id, passCode: '');
  }

  final int id;
  final String passCode;

  ReservationPassInstance toEntity() {
    return ReservationPassInstance(id: id, passCode: passCode);
  }
}

class ReservationItemDto {
  ReservationItemDto({
    required this.id,
    required this.passId,
    required this.passName,
    this.passThumbnail,
    required this.guestType,
    required this.quantity,
    required this.totalPrice,
  });

  factory ReservationItemDto.fromJson(Map<String, dynamic> json) {
    final pass = json['pass'] as Map<String, dynamic>?;
    return ReservationItemDto(
      id: _readIntOrZero(json['id']),
      passId: _readIntOrZero(pass?['id']),
      passName: pass?['name'] as String? ?? '',
      passThumbnail: pass?['thumbnail'] as String?,
      guestType: json['guestType'] as String? ?? '',
      quantity: _readIntOrZero(json['quantity']),
      totalPrice: _readDoubleOrZero(json['totalPrice']),
    );
  }

  final int id;
  final int passId;
  final String passName;
  final String? passThumbnail;
  final String guestType;
  final int quantity;
  final double totalPrice;

  ReservationItem toEntity() {
    return ReservationItem(
      id: id,
      passId: passId,
      passName: passName,
      passThumbnail: passThumbnail,
      guestType: guestType,
      quantity: quantity,
      totalPrice: totalPrice,
    );
  }
}
