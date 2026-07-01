class UtilityBillEntity {
  final String id;
  final String contractId;
  final int month;
  final int year;
  final int? previousReading;
  final int? currentReading;
  final int electricityUsage;
  final int waterUsage;
  final int electricityCost;
  final int waterCost;
  final int totalCost;
  final String status;
  final String? paymentProofUrl;
  final DateTime? paymentProofSubmittedAt;
  final DateTime? approvedAt;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  UtilityBillEntity({
    required this.id,
    required this.contractId,
    required this.month,
    required this.year,
    this.previousReading,
    this.currentReading,
    required this.electricityUsage,
    required this.waterUsage,
    required this.electricityCost,
    required this.waterCost,
    required this.totalCost,
    required this.status,
    this.paymentProofUrl,
    this.paymentProofSubmittedAt,
    this.approvedAt,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isPaid => status == 'PAID';
  bool get isPending => status == 'PENDING';
  bool get hasPaymentProof => paymentProofUrl != null && paymentProofUrl!.isNotEmpty;
}
