import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/core/widgets/map/rooms_map.dart';
import 'package:flutter_application_kltn/features/occupancy/presentation/bloc/occupancy_bloc.dart';
import 'package:flutter_application_kltn/features/occupancy/presentation/bloc/occupancy_event.dart';
import 'package:flutter_application_kltn/features/occupancy/presentation/bloc/occupancy_state.dart';
import 'package:flutter_application_kltn/features/room/domain/entities/room.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/room_bloc.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/room_event.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/room_state.dart';
import 'package:flutter_application_kltn/features/shared_resources/presentation/screens/shared_resources_screen.dart';
import 'package:flutter_application_kltn/features/notification/presentation/bloc/notification_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeScreen extends StatefulWidget {
  final String userId;
  const HomeScreen({super.key, required this.userId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  RoomEntity? _selectedMapRoom;

  @override
  void initState() {
    super.initState();
    context.read<RoomBloc>().add(FetchHomeData(widget.userId));
    context.read<OccupancyBloc>().add(FetchOccupancy());
    context.read<NotificationBloc>().add(FetchNotifications(widget.userId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: BlocBuilder<RoomBloc, RoomState>(
          buildWhen: (previous, current) {
            if (previous is HomeDataLoaded && current is HomeDataLoaded) {
              return previous.nearbyRooms != current.nearbyRooms ||
                  previous.needsPreferences != current.needsPreferences;
            }
            return previous.runtimeType != current.runtimeType;
          },
          builder: (context, state) {
            if (state is RoomLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is HomeDataLoaded) {
              return BlocBuilder<OccupancyBloc, OccupancyState>(
                builder: (context, occupancyState) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(context),
                        if (occupancyState is OccupancyLoaded &&
                            occupancyState.response.hasOccupancy)
                          _buildRentedRoomCard(
                            context,
                            occupancyState.response.occupancy!,
                          ),
                        if (state.needsPreferences)
                          _buildPreferencesBanner(context),
                        _buildQuickActions(context),
                        RepaintBoundary(
                          key: const ValueKey('repaint_boundary_map'),
                          child: _buildMapSection(state.nearbyRooms),
                        ),
                      ],
                    ),
                  );
                },
              );
            } else if (state is RoomFailure) {
              return Center(child: Text('Đã xảy ra lỗi: ${state.error}'));
            }
            return const Center(child: Text('Không có dữ liệu'));
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Good Morning,',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              SizedBox(height: 4),
              Text(
                'Thien',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Row(
            children: [
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.notifications_none_outlined,
                      color: Colors.black,
                      size: 28,
                    ),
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
                      if (state is NotificationLoaded &&
                          state.unreadCount > 0) {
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
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  Navigator.pushNamed(context, '/profile');
                },
                child: const CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.grey,
                  backgroundImage: NetworkImage(
                    'https://i.pravatar.cc/150?img=33',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRentedRoomCard(BuildContext context, dynamic occupancy) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade400, Colors.blue.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.home_rounded, color: Colors.white, size: 24),
              const SizedBox(width: 8),
              const Text(
                'Phòng đang thuê',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            occupancy.room.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.white70, size: 16),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  occupancy.room.address,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            SharedResourcesScreen(roomId: occupancy.roomId),
                      ),
                    );
                  },
                  icon: const Icon(Icons.devices, size: 16),
                  label: const Text('Tài nguyên chung'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue,
                    minimumSize: const Size(0, 36),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/water_bill',
                      arguments: {'roomId': occupancy.roomId},
                    );
                  },
                  icon: const Icon(Icons.receipt_long, size: 16),
                  label: const Text('Tiền điện nước'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white24,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 36),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final List<Map<String, dynamic>> actions = [
      {'icon': Icons.search, 'title': 'Tìm phòng', 'route': '/search'},
      {
        'icon': Icons.psychology,
        'title': 'AI Matching',
        'route': '/ai_recommend',
      },
      {
        'icon': Icons.bookmark_border,
        'title': 'Lịch đặt',
        'route': '/bookings',
      },
      {
        'icon': Icons.favorite_border,
        'title': 'Yêu thích',
        'route': '/favorites',
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.95,
        ),
        itemCount: actions.length,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () => Navigator.pushNamed(context, actions[index]['route']),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    actions[index]['icon'],
                    color: Colors.blue.shade700,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  actions[index]['title'],
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPreferencesBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.orange.shade800),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Vui lòng điền thông tin sở thích để nhận gợi ý phòng từ AI.',
              style: TextStyle(color: Colors.orange.shade900, fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/profile'),
            child: const Text('Cập nhật'),
          ),
        ],
      ),
    );
  }

  Widget _buildMapSection(List<RoomEntity> rooms) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'KHÁM PHÁ TRÊN BẢN ĐỒ',
                  style: TextStyle(
                    color: Colors.orange.shade800,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tìm phòng theo vị trí',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Chọn một marker trên bản đồ để xem nhanh thông tin phòng.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 300,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          clipBehavior: Clip.antiAlias,
          child: RoomsMap(
            key: const PageStorageKey('unique_home_map_key'),
            rooms: rooms,
            height: 300,
            onSelectRoom: (room) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() => _selectedMapRoom = room);
                }
              });
            },
          ),
        ),
        const SizedBox(height: 12),
        if (_selectedMapRoom != null)
          _buildSelectedRoomCard(_selectedMapRoom!)
        else
          const _NoSelectedRoomPlaceholder(),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildSelectedRoomCard(RoomEntity room) {
    String imageUrl =
        'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af';
    if (room.images.isNotEmpty) {
      final first = room.images.first;
      if (first is String && first.isNotEmpty) {
        imageUrl = first;
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(
            imageUrl,
            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Container(height: 160, color: Colors.grey.shade200),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  room.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${room.price.toString()} đ/tháng',
                  style: TextStyle(
                    color: Colors.orange.shade700,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  room.address,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/room_detail',
                        arguments: {'roomId': room.id, 'userId': widget.userId},
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Xem chi tiết',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoSelectedRoomPlaceholder extends StatelessWidget {
  const _NoSelectedRoomPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.location_on, color: Colors.orange.shade700),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Hãy nhấn vào một marker trên bản đồ để xem chi tiết.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
