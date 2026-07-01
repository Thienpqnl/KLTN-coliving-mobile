import '../../domain/entities/host_stats_entity.dart';

class HostStatsModel extends HostStatsEntity {
  const HostStatsModel({
    required super.totalBookings,
    required super.pendingCount,
    required super.confirmedCount,
    required super.completedCount,
    required super.occupancyPercentage,
    required super.projectedRevenue,
  });

  factory HostStatsModel.fromJson(Map<String, dynamic> json) {
    return HostStatsModel(
      totalBookings: json['total'] as int? ?? 0,
      pendingCount: json['pendingCount'] as int? ?? 0,
      confirmedCount: json['confirmed'] as int? ?? 0,
      completedCount: json['completed'] as int? ?? 0,
      occupancyPercentage: (json['occupancyPercentage'] as num? ?? 0.0)
          .toDouble(),
      projectedRevenue: (json['projectedRevenue'] as num? ?? 0.0).toDouble(),
    );
  }
  HostStatsEntity toEntity() {
    return HostStatsEntity(
      totalBookings: totalBookings,
      pendingCount: pendingCount,
      confirmedCount: confirmedCount,
      completedCount: completedCount,
      occupancyPercentage: occupancyPercentage,
      projectedRevenue: projectedRevenue,
    );
  }
}
