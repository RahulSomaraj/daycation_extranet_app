import 'package:extranet_app/features/QR_Scan/domain/entities/resort_pass_inventory.dart';

class ResortPassInventoryResponse {
  ResortPassInventoryResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory ResortPassInventoryResponse.fromJson(Map<String, dynamic> json) {
    return ResortPassInventoryResponse(
      status: json['status'] as bool? ?? false,
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 0,
      message: json['message'] as String? ?? '',
      data: json['data'] == null
          ? null
          : ResortPassInventoryDataDto.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
    );
  }

  final bool status;
  final int statusCode;
  final String message;
  final ResortPassInventoryDataDto? data;
}

class ResortPassInventoryDataDto {
  ResortPassInventoryDataDto({required this.count, required this.items});

  factory ResortPassInventoryDataDto.fromJson(Map<String, dynamic> json) {
    final raw = (json['data'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>();
    return ResortPassInventoryDataDto(
      count: (json['count'] as num?)?.toInt() ?? raw.length,
      items: raw.map(ResortPassItemDto.fromJson).toList(),
    );
  }

  final int count;
  final List<ResortPassItemDto> items;

  ResortPassInventory toEntity() {
    return ResortPassInventory(
      count: count,
      items: items.map((e) => e.toEntity()).toList(),
    );
  }
}

class ResortPassItemDto {
  ResortPassItemDto({
    required this.id,
    required this.passCode,
    required this.passNumber,
    required this.status,
  });

  factory ResortPassItemDto.fromJson(Map<String, dynamic> json) {
    return ResortPassItemDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      passCode: json['passCode'] as String? ?? '',
      passNumber: (json['passNumber'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? '',
    );
  }

  final int id;
  final String passCode;
  final int passNumber;
  final String status;

  ResortPassItem toEntity() {
    return ResortPassItem(
      id: id,
      passCode: passCode,
      passNumber: passNumber,
      status: status,
    );
  }
}
