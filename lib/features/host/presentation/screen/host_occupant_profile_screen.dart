// features/host/presentation/screens/host_occupant_profile_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_bloc.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_event.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HostOccupantProfileDetailScreen extends StatefulWidget {
  final String occupancyId;

  const HostOccupantProfileDetailScreen({super.key, required this.occupancyId});

  @override
  State<HostOccupantProfileDetailScreen> createState() =>
      _HostOccupantProfileDetailScreenState();
}

class _HostOccupantProfileDetailScreenState
    extends State<HostOccupantProfileDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<HostRoomsBloc>().add(
      FetchOccupantDetailEvent(occupancyId: widget.occupancyId),
    );
  }

  String _formatGender(String? gender) {
    switch (gender?.toUpperCase()) {
      case 'FEMALE':
        return 'Nữ';
      case 'MALE':
        return 'Nam';
      default:
        return gender ?? '--';
    }
  }

  String _formatDate(String? date) {
    if (date == null || date.isEmpty) return '--';
    return date.length >= 10 ? date.substring(0, 10) : date;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          "Hồ Sơ Thành Viên Cư Trú",
          style: TextStyle(
            color: Colors.black,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: BlocBuilder<HostRoomsBloc, HostRoomsState>(
        builder: (context, state) {
          if (state is HostOccupantDetailLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF2563EB)),
            );
          }

          if (state is HostRoomsFailure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.redAccent,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.error,
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        context.read<HostRoomsBloc>().add(
                          FetchOccupantDetailEvent(
                            occupancyId: widget.occupancyId,
                          ),
                        );
                      },
                      child: const Text("Thử lại"),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is HostOccupantDetailLoaded) {
            final occupant = state.occupant;
            final user = occupant.user;
            final room = occupant.room ?? {};

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: const Color(0xFF2563EB),
                        child: Text(
                          (user['fullName'] ?? user['name'] ?? 'U')
                              .toString()
                              .substring(0, 1)
                              .toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user['fullName'] ?? user['name'] ?? 'Thành viên ẩn danh',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        user['role']?.toString() ?? '--',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const Divider(height: 30),
                      _buildInfoRow(
                        "Email tài khoản",
                        user['email']?.toString() ?? '--',
                      ),
                      _buildInfoRow(
                        "Số điện thoại",
                        user['phone']?.toString() ?? 'Chưa cập nhật',
                      ),
                      _buildInfoRow(
                        "Giới tính",
                        _formatGender(user['gender']?.toString()),
                      ),
                      _buildInfoRow(
                        "Quê quán/Địa chỉ",
                        user['address']?.toString() ?? '--',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Thông tin lưu trú căn hộ",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        room['title']?.toString() ??
                            room['name']?.toString() ??
                            'Chưa cập nhật',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        room['address']?.toString() ?? '--',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const Divider(height: 20),
                      _buildInfoRow(
                        "Ngày dọn vào",
                        _formatDate(occupant.joinedAt),
                      ),
                      _buildInfoRow(
                        "Trạng thái hợp đồng",
                        occupant.status,
                      ),
                      if (occupant.terminatedAt != null)
                        _buildInfoRow(
                          "Ngày kết thúc",
                          _formatDate(occupant.terminatedAt),
                        ),
                    ],
                  ),
                ),
              ],
            );
          }

          return const Center(child: Text("Đang tải hồ sơ thành viên..."));
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Color(0xFF1E293B),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
