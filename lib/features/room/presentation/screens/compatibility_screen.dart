import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/features/room/domain/entities/ai_models.dart';

class CompatibilityDetailScreen extends StatelessWidget {
  final CompatibilityDetailEntity compatibility;

  const CompatibilityDetailScreen({super.key, required this.compatibility});

  @override
  Widget build(BuildContext context) {
    final double overallScore = compatibility.overallScore;
    final Map<String, dynamic> scores = compatibility.scores;
    final String statusText = compatibility.status;
    final String explanationText = compatibility.explanation;
    final List<dynamic> positiveReasons = compatibility.positiveReasons;
    final List<dynamic> concerns = compatibility.concerns;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Phân tích Sự Tương Thích AI'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 140,
                            height: 140,
                            child: CircularProgressIndicator(
                              value: overallScore / 100,
                              strokeWidth: 12,
                              backgroundColor: Colors.grey.shade100,
                              color: _getScoreColor(overallScore),
                            ),
                          ),
                          Text(
                            '${overallScore.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      statusText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _getScoreColor(overallScore),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Chi tiết các chỉ số tương thích',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Column(
                  children: [
                    _buildFactorRow(
                      'Hợp túi tiền (Ngân sách)',
                      scores['budget_similarity'],
                    ),
                    const Divider(),
                    _buildFactorRow(
                      'Giờ giấc nghỉ ngơi',
                      scores['sleep_similarity'],
                    ),
                    const Divider(),
                    _buildFactorRow(
                      'Tiêu chuẩn ngăn nắp',
                      scores['cleanliness_similarity'],
                    ),
                    const Divider(),
                    _buildFactorRow(
                      'Mức độ cởi mở xã hội',
                      scores['social_similarity'],
                    ),
                    const Divider(),
                    _buildFactorRow(
                      'Chính sách đón tiếp khách',
                      scores['guest_similarity'],
                    ),
                    const Divider(),
                    _buildFactorRow(
                      'Mật độ thành viên phòng',
                      scores['occupancy_ratio'],
                    ),
                    const Divider(),
                    _buildFactorRow(
                      'Tương thích bạn cùng phòng',
                      scores['roommate_compatibility'],
                    ),
                    const Divider(),
                    _buildFactorRow(
                      'Mức độ gần vị trí ưu tiên',
                      scores['location_similarity'],
                    ),
                    const Divider(),
                    _buildFactorRow(
                      'Thói quen hút thuốc',
                      scores['smoking_match'],
                    ),
                    const Divider(),
                    _buildFactorRow(
                      'Mức độ hòa hợp thú cưng',
                      scores['pet_match'],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            if (explanationText.isNotEmpty) ...[
              const Text(
                'Phân tích chuyên sâu từ AI',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                color: Colors.blue.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.blue.shade100),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    explanationText,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blueGrey.shade900,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            if (positiveReasons.isNotEmpty) ...[
              const Text(
                ' Điểm cộng của căn phòng',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 8),
              ...positiveReasons.map(
                (reason) =>
                    _buildBulletPoint(reason.toString(), Colors.green.shade700),
              ),
              const SizedBox(height: 16),
            ],

            if (concerns.isNotEmpty) ...[
              const Text(
                'Điểm cần lưu ý / Xem xét kỹ',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
              const SizedBox(height: 8),
              ...concerns.map(
                (concern) => _buildBulletPoint(
                  concern.toString(),
                  Colors.amber.shade900,
                ),
              ),
              const SizedBox(height: 30),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFactorRow(String label, dynamic rawScore) {
    double scoreValue = (rawScore as num? ?? 0.0).toDouble();
    if (scoreValue <= 1.0 && scoreValue > 0.0) {
      scoreValue = scoreValue * 100;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              Text(
                '${scoreValue.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _getScoreColor(scoreValue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: scoreValue / 100,
              minHeight: 6,
              backgroundColor: Colors.grey.shade100,
              color: _getScoreColor(scoreValue),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6.0),
            child: Icon(Icons.circle, size: 6, color: textColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }
}
