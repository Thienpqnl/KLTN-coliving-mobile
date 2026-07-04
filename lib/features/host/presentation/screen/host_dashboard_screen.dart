import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_bookings/host_bookings_bloc.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_bookings/host_bookings_events.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_bookings/host_bookings_state.dart';
import 'package:flutter_application_kltn/features/notification/presentation/bloc/notification_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';

class HostDashboardScreen extends StatefulWidget {
  final String userId;
  const HostDashboardScreen({super.key, required this.userId});

  @override
  State<HostDashboardScreen> createState() => _HostDashboardScreenState();
}

class _HostDashboardScreenState extends State<HostDashboardScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationBloc>().add(FetchNotifications(widget.userId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'NestSync Host',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none, color: Colors.black),
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/notifications',
                    arguments: {'userId': widget.userId},
                  );
                },
              ),
              BlocBuilder<NotificationBloc, NotificationState>(
                builder: (context, state) {
                  if (state is NotificationLoaded && state.unreadCount > 0) {
                    return Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          state.unreadCount > 99
                              ? '99+'
                              : state.unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              backgroundImage: NetworkImage(
                'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e',
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<HostBookingsBloc>().add(FetchHostDashboardData());
        },
        child: BlocBuilder<HostBookingsBloc, HostBookingsState>(
          builder: (context, state) {
            if (state is HostBookingsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is HostDashboardLoaded) {
              final stats = state.stats;
              final bookings = state.bookings;

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Welcome back, Host Admin",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.4,
                      children: [
                        _buildMetricCard(
                          "Total Rooms",
                          "${stats.totalBookings + 5}",
                          Icons.king_bed_outlined,
                          Colors.blue,
                        ),
                        _buildMetricCard(
                          "Occupied",
                          "${stats.completedCount + stats.confirmedCount}",
                          Icons.check_circle_outline,
                          Colors.green,
                        ),
                        _buildMetricCard(
                          "Pending",
                          "${stats.pendingCount}",
                          Icons.hourglass_empty,
                          Colors.amber,
                        ),
                        _buildMetricCard(
                          "Monthly Revenue",
                          "\$${stats.projectedRevenue.toStringAsFixed(0)}",
                          Icons.monetization_on,
                          Colors.indigo,
                          isPrimary: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // --- KHU VỰC BIỂU ĐỒ THỰC TẾ (LINE CHART) ---
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Occupancy Rate Trend",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[800],
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                "${stats.occupancyPercentage}% Optimized",
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Khởi tạo Line Chart thực tế thay cho placeholder cũ
                          _buildOccupancyLineChart(
                            stats.occupancyPercentage.toDouble(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- LATEST BOOKINGS ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Latest Bookings",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/host_rooms');
                          },
                          child: const Text("View All"),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: bookings.length > 3 ? 3 : bookings.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final booking = bookings[index];
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.person,
                                  color: Colors.blue,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      booking.roomTitle,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      booking.tenantName,
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: booking.status == "CONFIRMED"
                                          ? Colors.green[50]
                                          : Colors.amber[50],
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      booking.status,
                                      style: TextStyle(
                                        color: booking.status == "CONFIRMED"
                                            ? Colors.green
                                            : Colors.amber[800],
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            }
            return const Center(child: Text("No data found"));
          },
        ),
      ),
    );
  }

  // --- WIDGET VẼ BIỂU ĐỒ ĐƯỜNG (LINE CHART REAL) ---
  Widget _buildOccupancyLineChart(double currentRate) {
    // Dữ liệu giả lập xu hướng lấp đầy phòng qua các tháng trước đó và tháng hiện tại
    final List<FlSpot> points = [
      const FlSpot(0, 45), // Tháng 1: 45%
      const FlSpot(1, 58), // Tháng 2: 58%
      const FlSpot(2, 52), // Tháng 3: 52%
      const FlSpot(3, 68), // Tháng 4: 68%
      const FlSpot(4, 74), // Tháng 5: 74%
      FlSpot(5, currentRate), // Tháng hiện tại lấy trực tiếp từ API của bạn
    ];

    return SizedBox(
      height: 180, // Tăng chiều cao để biểu đồ thoáng và đẹp mắt hơn
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false), // Ẩn các lưới ô vuông nền
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            // Cấu hình hiển thị trục Y (Tỷ lệ phần trăm)
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                interval: 25,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}%',
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 10,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  const months = [
                    'Jan',
                    'Feb',
                    'Mar',
                    'Apr',
                    'May',
                    'Jun',
                    'Jul',
                    'Aug',
                  ];
                  if (value.toInt() >= 0 && value.toInt() < months.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        months[value.toInt()],
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 10,
                        ),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: 5,
          minY: 0,
          maxY: 100,
          lineBarsData: [
            LineChartBarData(
              spots: points,
              isCurved: true,
              color: const Color(0xFF2563EB),
              barWidth: 3.5,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: spot.x == 5 ? 5 : 0,
                    color: const Color(0xFF2563EB),
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF2563EB).withOpacity(0.2),
                    const Color(0xFF2563EB).withOpacity(0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    bool isPrimary = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isPrimary ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Icon(icon, color: isPrimary ? Colors.white70 : color)],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isPrimary ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: isPrimary ? Colors.white60 : Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
