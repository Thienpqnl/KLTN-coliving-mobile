import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_bloc.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_event.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_state.dart';
import 'package:flutter_application_kltn/features/shared_resources/presentation/screens/host_shared_resources_screen.dart';
import 'package:flutter_application_kltn/features/utility_bills/presentation/screens/utility_bills_host_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HostManageRoomsScreen extends StatefulWidget {
  const HostManageRoomsScreen({super.key});

  @override
  State<HostManageRoomsScreen> createState() => _HostManageRoomsScreenState();
}

class _HostManageRoomsScreenState extends State<HostManageRoomsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<HostRoomsBloc>().add(FetchHostRooms());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Room Inventory',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/host_create_room'),
        label: const Text("Add New Room"),
        icon: const Icon(Icons.add),
        backgroundColor: const Color(0xFF2563EB),
      ),
      body: BlocBuilder<HostRoomsBloc, HostRoomsState>(
        builder: (context, state) {
          if (state is HostRoomsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is HostRoomsLoaded) {
            final rooms = state.rooms;
            if (rooms.isEmpty) {
              return const Center(child: Text("Bạn chưa đăng tải phòng nào."));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: rooms.length,
              itemBuilder: (context, index) {
                final room = rooms[index];

                // Giả lập dữ liệu số người ở cho khớp UI Mockup
                int currentOcc = (index % 2 == 0) ? 3 : 2;
                int maxOcc = 4;

                return Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ảnh bìa phòng trọ
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                            child: Image.network(
                              room.images.isNotEmpty
                                  ? room.images.first
                                  : 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267',
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green[600],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                "✓ Available",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Thông tin chi tiết phòng (Đã bọc lại vào widget Padding chuẩn)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    room.name,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                ),
                                Text(
                                  '${room.price}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              room.address,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 12),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "$currentOcc / $maxOcc occupants",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: currentOcc / maxOcc,
                                backgroundColor: Colors.grey[200],
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFF2563EB),
                                ),
                                minHeight: 6,
                              ),
                            ),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              HostSharedResourcesScreen(
                                                roomId: room.id,
                                              ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.devices, size: 16),
                                    label: const Text("Tài nguyên"),
                                    style: OutlinedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              UtilityBillsHostScreen(
                                                roomId: room.id,
                                              ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.water_drop,
                                      size: 16,
                                    ),
                                    label: const Text("Điện nước"),
                                    style: OutlinedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        '/host_room_occupant',
                                        arguments: {
                                          'roomId': room.id.toString(),
                                          'roomTitle': room.name,
                                        },
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text("Người ở"),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        '/host_room_detail',
                                        arguments: {'room': room},
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF2563EB),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text("Chi tiết"),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          } else if (state is HostRoomsFailure) {
            return Center(child: Text(state.error));
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
