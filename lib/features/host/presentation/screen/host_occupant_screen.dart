// features/host/presentation/screens/host_occupants_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_bloc.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_event.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_state.dart';
import 'package:flutter_application_kltn/features/host/presentation/screen/host_occupant_profile_screen.dart';
import 'package:flutter_application_kltn/features/host/domain/repositories/host_repository.dart';
import 'package:flutter_application_kltn/injection/service_locator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HostOccupantsScreen extends StatefulWidget {
  final String roomId;
  final String roomTitle;

  const HostOccupantsScreen({
    super.key,
    required this.roomId,
    required this.roomTitle,
  });

  @override
  State<HostOccupantsScreen> createState() => _HostOccupantsScreenState();
}

class _HostOccupantsScreenState extends State<HostOccupantsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    context.read<HostRoomsBloc>().add(
      FetchRoomOccupancyDataEvent(roomId: widget.roomId),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Quản lý cư trú (Occupants)",
              style: TextStyle(
                color: Colors.black,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.roomTitle,
              style: const TextStyle(color: Colors.grey, fontSize: 11),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF2563EB),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF2563EB),
          tabs: const [
            Tab(text: "Thành viên hiện tại"),
            Tab(text: "Lịch sử phòng"),
          ],
        ),
      ),
      // Lắng nghe trạng thái từ Bloc để render UI
      body: BlocBuilder<HostRoomsBloc, HostRoomsState>(
        builder: (context, state) {
          if (state is HostOccupancyDataLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF2563EB)),
            );
          }

          if (state is HostOccupancyDataLoaded) {
            return TabBarView(
              controller: _tabController,
              children: [
                _buildOccupantList(state.activeOccupants, isHistory: false),
                _buildOccupantList(state.historyOccupants, isHistory: true),
              ],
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
                          FetchRoomOccupancyDataEvent(roomId: widget.roomId),
                        );
                      },
                      child: const Text("Thử lại"),
                    ),
                  ],
                ),
              ),
            );
          }

          return const Center(child: Text("Đang chuẩn bị tải dữ liệu..."));
        },
      ),
    );
  }

  // Khối Widget hiển thị danh sách người ở map từ HostOccupantModel của bạn
  Widget _buildOccupantList(List<dynamic> list, {required bool isHistory}) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 54, color: Colors.grey[300]),
            const SizedBox(height: 8),
            Text(
              isHistory ? "Chưa có lịch sử cư trú." : "Phòng hiện đang trống.",
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final occupant = list[index];
        final user =
            occupant.user; // Bóc dữ liệu Map 'user' lồng phía trong Model ra

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              backgroundColor: isHistory
                  ? Colors.grey[200]
                  : const Color(0xFF2563EB).withOpacity(0.1),
              child: Text(
                (user['fullName'] ?? user['name'] ?? 'U')[0]
                    .toString()
                    .toUpperCase(),
                style: TextStyle(
                  color: isHistory ? Colors.grey : const Color(0xFF2563EB),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    user['fullName'] ?? user['name'] ?? 'Thành viên ẩn danh',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: occupant.status == "ACTIVE"
                        ? Colors.green[50]
                        : Colors.grey[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    occupant.status,
                    style: TextStyle(
                      color: occupant.status == "ACTIVE"
                          ? Colors.green[700]
                          : Colors.grey[600],
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                "Email: ${user['email'] ?? '--'}\nSĐT: ${user['phone'] ?? 'Chưa cập nhật'}\nNgày gia nhập: ${occupant.joinedAt.toString().substring(0, 10)}",
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  height: 1.4,
                ),
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Colors.grey,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider(
                    create: (_) => HostRoomsBloc(
                      repository: getIt<HostRepository>(),
                    ),
                    child: HostOccupantProfileDetailScreen(
                      occupancyId: occupant.id,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
