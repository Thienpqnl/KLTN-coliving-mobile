import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/core/widgets/map/room_location_map.dart';
import 'package:flutter_application_kltn/features/room/domain/entities/ai_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/detail/detail_bloc.dart';
import '../bloc/detail/detail_event.dart';
import '../bloc/detail/detail_state.dart';
import '../bloc/matching/matching_bloc.dart';
import '../bloc/matching/matching_event.dart';
import '../bloc/matching/matching_state.dart';

class RoomDetailScreen extends StatefulWidget {
  final String roomId;
  final String userId;
  const RoomDetailScreen({
    super.key,
    required this.roomId,
    required this.userId,
  });

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DetailBloc>().add(
      FetchRoomDetailData(userId: widget.userId, roomId: widget.roomId),
    );
    context.read<MatchingBloc>().add(
      FetchRoommateMatching(userId: widget.userId, roomId: widget.roomId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _buildBottomStickyBar(),
      body: BlocBuilder<DetailBloc, DetailState>(
        builder: (context, detailState) {
          if (detailState is DetailLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (detailState is RoomDetailLoaded) {
            final room = detailState.room;
            final comp = detailState.compatibility;

            String imageUrl =
                'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af';
            try {
              if (room.images.isNotEmpty) {
                final firstImage = room.images[0];
                if (firstImage is String) {
                  imageUrl = firstImage;
                } else if (firstImage is Map) {
                  imageUrl = firstImage['url'] as String? ?? imageUrl;
                }
              }
            } catch (_) {}

            double overallScore = comp.overallScore;

            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 280,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image, size: 50),
                    ),
                  ),
                ),

                SliverList(
                  delegate: SliverChildListDelegate([
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            room.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${room.price} đ/tháng',
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            room.address,
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 20),

                          const Text(
                            'Vị trí trên bản đồ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (room.hasLocation)
                            RoomLocationMap(
                              latitude: room.latitude!,
                              longitude: room.longitude!,
                              title: room.name,
                            )
                          else
                            RoomLocationPlaceholder(address: room.address),
                          const Divider(height: 30),

                          InkWell(
                            onTap: () => Navigator.pushNamed(
                              context,
                              '/compatibility_detail',
                              arguments: comp,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.blue.shade600,
                                    Colors.indigo.shade700,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Độ tương thích AI của bạn',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${overallScore.toStringAsFixed(1)}% Thích Hợp',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_ios,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          const Text(
                            'Mô tả chi tiết',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            room.description ?? 'Chưa có mô tả.',
                            style: const TextStyle(
                              color: Colors.black87,
                              height: 1.5,
                            ),
                          ),
                          const Divider(height: 30),

                          const Text(
                            'Tiện ích căn hộ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildAmenitiesGrid(room.amenities),
                          const Divider(height: 40),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Thành viên phòng hiện tại',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'AI So Sánh',
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          BlocBuilder<MatchingBloc, MatchingState>(
                            builder: (context, matchingState) {
                              if (matchingState is MatchingLoading) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                );
                              }

                              if (matchingState is RoommateMatchingSuccess) {
                                final List<RoommateMatchEntity> roommates =
                                    matchingState.roommates;

                                if (roommates.isEmpty) {
                                  return Text(
                                    'Phòng này hiện chưa có thành viên nào dọn vào ở.',
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 13,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  );
                                }

                                return ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: roommates.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final item = roommates[index];

                                    final String name =
                                        item.roommateName as String? ??
                                        'Ẩn danh';
                                    final double scoreRaw =
                                        (item.compatibilityScore as num? ?? 0.0)
                                            .toDouble();
                                    final double scorePercent = scoreRaw <= 1.0
                                        ? scoreRaw * 100
                                        : scoreRaw;
                                    final List<dynamic> reasons =
                                        item.compatibilityReasons
                                            as List<dynamic>? ??
                                        [];

                                    return Card(
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        side: BorderSide(
                                          color: Colors.grey.shade200,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                CircleAvatar(
                                                  backgroundColor:
                                                      Colors.blue.shade100,
                                                  radius: 20,
                                                  child: Text(
                                                    name.isNotEmpty
                                                        ? name[0].toUpperCase()
                                                        : 'U',
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        name,
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 15,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                    ],
                                                  ),
                                                ),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 6,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: _getScoreBgColor(
                                                      scorePercent,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    'Hợp ${scorePercent.toStringAsFixed(0)}%',
                                                    style: TextStyle(
                                                      color: _getScoreTextColor(
                                                        scorePercent,
                                                      ),
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),

                                            if (reasons.isNotEmpty) ...[
                                              const SizedBox(height: 10),
                                              const Divider(height: 1),
                                              const SizedBox(height: 8),
                                              ...reasons.map(
                                                (reason) => Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        bottom: 4.0,
                                                      ),
                                                  child: Row(
                                                    children: [
                                                      const Icon(
                                                        Icons.check_circle,
                                                        size: 12,
                                                        color: Colors.green,
                                                      ),
                                                      const SizedBox(width: 6),
                                                      Expanded(
                                                        child: Text(
                                                          reason.toString(),
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                            color: Colors
                                                                .grey
                                                                .shade700,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }

                              if (matchingState is MatchingFailure) {
                                return Text(
                                  'Không thể tải đối sánh thành viên: ${matchingState.error}',
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 13,
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ]),
                ),
              ],
            );
          } else if (detailState is DetailFailure) {
            return Center(child: Text('Lỗi: ${detailState.error}'));
          }
          return const Center(child: Text('Không tìm thấy thông tin phòng'));
        },
      ),
    );
  }

  Widget _buildAmenitiesGrid(List<dynamic> amenities) {
    if (amenities.isEmpty) {
      return const Text(
        'Không có thông tin tiện ích',
        style: TextStyle(color: Colors.grey),
      );
    }
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: amenities.map((item) {
        String amenityName = '';
        if (item is String) {
          amenityName = item;
        } else if (item is Map) {
          if (item['amenity'] != null && item['amenity']['name'] != null) {
            amenityName = item['amenity']['name'] as String;
          } else {
            amenityName = item['name'] as String? ?? '';
          }
        }
        if (amenityName.isEmpty) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 16,
                color: Colors.green,
              ),
              const SizedBox(width: 6),
              Text(amenityName, style: const TextStyle(fontSize: 13)),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBottomStickyBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(
                Icons.favorite_border,
                color: Colors.black,
                size: 28,
              ),
              onPressed: () {},
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {},
                  child: const Text(
                    'Đặt phòng ngay',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getScoreBgColor(double score) {
    if (score >= 75) return Colors.green.shade50;
    if (score >= 50) return Colors.orange.shade50;
    return Colors.red.shade50;
  }

  Color _getScoreTextColor(double score) {
    if (score >= 75) return Colors.green.shade700;
    if (score >= 50) return Colors.orange.shade700;
    return Colors.red.shade700;
  }
}
