import '../../domain/entities/utility_bill.dart';

class UtilityBillModel extends UtilityBillEntity {
  UtilityBillModel({
    required super.id,
    required super.contractId,
    required super.month,
    required super.year,
    super.previousReading,
    super.currentReading,
    required super.electricityUsage,
    required super.waterUsage,
    required super.electricityCost,
    required super.waterCost,
    required super.totalCost,
    required super.status,
    super.paymentProofUrl,
    super.paymentProofSubmittedAt,
    super.approvedAt,
    required super.notes,
    required super.createdAt,
    required super.updatedAt,
  });

  factory UtilityBillModel.fromJson(Map<String, dynamic> json) {
    return UtilityBillModel(
      id: json['id']?.toString() ?? '',
      contractId: json['contractId']?.toString() ?? '',
      month: json['month'] as int? ?? 0,
      year: json['year'] as int? ?? 0,
      previousReading: json['previousReading'] as int?,
      currentReading: json['currentReading'] as int?,
      electricityUsage: json['electricityUsage'] as int? ?? 0,
      waterUsage: json['waterUsage'] as int? ?? 0,
      electricityCost: json['electricityCost'] as int? ?? 0,
      waterCost: json['waterCost'] as int? ?? 0,
      totalCost: json['totalCost'] as int? ?? 0,
      status: json['status']?.toString() ?? '',
      paymentProofUrl: json['paymentProofUrl']?.toString(),
      paymentProofSubmittedAt: json['paymentProofSubmittedAt'] != null
          ? DateTime.parse(json['paymentProofSubmittedAt'])
          : null,
      approvedAt: json['approvedAt'] != null
          ? DateTime.parse(json['approvedAt'])
          : null,
      notes: json['notes']?.toString() ?? '',
      createdAt: DateTime.parse(
        json['createdAt']?.toString() ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updatedAt']?.toString() ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  static List<UtilityBillModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((e) => UtilityBillModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Map<String, dynamic> toJsonForProof() {
    return {'paymentProofUrl': paymentProofUrl};
  }
}
