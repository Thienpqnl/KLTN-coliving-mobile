// features/host/presentation/screens/host_room_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_bloc.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_event.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_state.dart';
import 'package:flutter_application_kltn/features/host/presentation/screen/host_occupant_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HostRoomDetailScreen extends StatelessWidget {
  final String roomId;

  const HostRoomDetailScreen({super.key, required this.roomId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: BlocBuilder<HostRoomsBloc, HostRoomsState>(
        builder: (context, state) {
          if (state is HostRoomDetailLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF2563EB)),
            );
          }

          if (state is HostRoomsFailure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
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
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<HostRoomsBloc>().add(
                          FetchRoomDetailEvent(roomId: roomId),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                      ),
                      child: const Text(
                        "Thử lại",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is HostRoomDetailLoaded) {
            final room = state.room;
            final List<dynamic> images = room.images;

            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 240,
                  pinned: true,
                  backgroundColor: Colors.white,
                  iconTheme: const IconThemeData(color: Colors.white),
                  flexibleSpace: FlexibleSpaceBar(
                    background: images.isNotEmpty
                        ? Image.network(images[0], fit: BoxFit.cover)
                        : Container(
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.image_not_supported,
                              size: 50,
                            ),
                          ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: room.status == 'AVAILABLE'
                                    ? Colors.green[50]
                                    : Colors.amber[50],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                room.status == 'AVAILABLE'
                                    ? "Còn trống"
                                    : "Đã đầy",
                                style: TextStyle(
                                  color: room.status == 'AVAILABLE'
                                      ? Colors.green[700]
                                      : Colors.amber[700],
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          room.name.isNotEmpty ? room.name : 'Không có tiêu đề',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "${room.price} VND / Tháng",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                        const Divider(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildMeta(Icons.straighten, "Diện tích", "-- m²"),
                            _buildMeta(
                              Icons.group_outlined,
                              "Sức chứa tối đa",
                              "1 người",
                            ),
                          ],
                        ),
                        const Divider(height: 32),
                        _buildTitle("Địa chỉ căn phòng"),
                        Text(
                          room.address.isNotEmpty
                              ? room.address
                              : 'Chưa cập nhật địa chỉ',
                          style: const TextStyle(
                            color: Color(0xFF475569),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTitle("Mô tả từ chủ nhà"),
                        Text(
                          (room.description ?? '').isNotEmpty
                              ? room.description!
                              : 'Không có mô tả',
                          style: const TextStyle(
                            color: Color(0xFF475569),
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTitle("Tiện nghi"),
                        if (room.amenities.isEmpty)
                          const Text(
                            'Chưa cập nhật tiện nghi',
                            style: TextStyle(
                              color: Color(0xFF475569),
                              fontSize: 13,
                            ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: room.amenities
                                .map(
                                  (amenity) => Chip(
                                    label: Text(
                                      amenity,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    backgroundColor: const Color(0xFFEFF6FF),
                                  ),
                                )
                                .toList(),
                          ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          return const Center(child: Text("Đang tải dữ liệu phòng..."));
        },
      ),
      bottomSheet: BlocBuilder<HostRoomsBloc, HostRoomsState>(
        builder: (context, state) {
          if (state is HostRoomDetailLoaded) {
            return Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BlocProvider.value(
                              value: context.read<HostRoomsBloc>(),
                              child: HostOccupantsScreen(
                                roomId: state.room.id,
                                roomTitle: state.room.name.isNotEmpty
                                    ? state.room.name
                                    : 'Chi tiết phòng',
                              ),
                            ),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.people_alt_outlined,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: const Text(
                        "Xem người đang ở (View Occupants)",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }

  Widget _buildMeta(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.grey),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ],
    );
  }
}
