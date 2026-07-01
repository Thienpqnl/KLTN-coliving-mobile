class HostStatsEntity {
  final int totalBookings;
  final int pendingCount;
  final int confirmedCount;
  final int completedCount;
  final double occupancyPercentage;
  final double projectedRevenue;

  const HostStatsEntity({
    required this.totalBookings,
    required this.pendingCount,
    required this.confirmedCount,
    required this.completedCount,
    required this.occupancyPercentage,
    required this.projectedRevenue,
  });
}
