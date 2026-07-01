class HostAiEvaluateModel {
  final String status;
  final Map<String, dynamic> summary;
  final Map<String, dynamic> criticalRulesCheck;
  final Map<String, dynamic> metricBreakdownPercent;
  final Map<String, dynamic> roommateImpactAnalysis;
  final String aiDataReport;

  HostAiEvaluateModel({
    required this.status,
    required this.summary,
    required this.criticalRulesCheck,
    required this.metricBreakdownPercent,
    required this.roommateImpactAnalysis,
    required this.aiDataReport,
  });

  factory HostAiEvaluateModel.fromJson(Map<String, dynamic> json) {
    return HostAiEvaluateModel(
      status: json['status'] ?? '',
      summary: json['summary'] as Map<String, dynamic>? ?? {},
      criticalRulesCheck:
          json['critical_rules_check'] as Map<String, dynamic>? ?? {},
      metricBreakdownPercent:
          json['metric_breakdown_percent'] as Map<String, dynamic>? ?? {},
      roommateImpactAnalysis:
          json['roommate_impact_analysis'] as Map<String, dynamic>? ?? {},
      aiDataReport: json['ai_data_report'] ?? '',
    );
  }
}
