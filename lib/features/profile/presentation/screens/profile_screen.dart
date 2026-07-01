import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/features/occupancy/presentation/bloc/occupancy_bloc.dart';
import 'package:flutter_application_kltn/features/occupancy/presentation/bloc/occupancy_event.dart';
import 'package:flutter_application_kltn/features/occupancy/presentation/bloc/occupancy_state.dart';
import 'package:flutter_application_kltn/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:flutter_application_kltn/features/profile/presentation/bloc/profile_event.dart';
import 'package:flutter_application_kltn/features/profile/presentation/bloc/profile_state.dart';
import 'package:flutter_application_kltn/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:flutter_application_kltn/features/profile/presentation/screens/preference_questionnaire_screen.dart';
import 'package:flutter_application_kltn/features/shared_resources/presentation/screens/shared_resources_screen.dart';
// import 'package:flutter_application_kltn/features/recommendation/presentation/screens/suggested_rooms_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(FetchProfileData());
    context.read<OccupancyBloc>().add(FetchOccupancy());
  }

  // Hàm format tiền tệ VNĐ cho trực quan (Ví dụ: 3,500,000 đ)
  String _formatCurrency(dynamic value) {
    if (value == null) return '0 đ';
    final formatter = NumberFormat('#,###', 'vi_VN');
    return '${formatter.format(value)} đ';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.grey.shade100, // Đổi sang nền xám nhạt cao cấp hơn
      appBar: AppBar(
        title: const Text(
          'Hồ sơ & Lối sống AI',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error)));
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.orange),
            );
          } else if (state is ProfileLoaded || state is ProfileUpdateSuccess) {
            final profile = (state is ProfileLoaded)
                ? state.profile
                : (state as ProfileUpdateSuccess).profile;

            return BlocBuilder<OccupancyBloc, OccupancyState>(
              builder: (context, occupancyState) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.orange.shade400,
                              Colors.deepOrange.shade600,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(32),
                            bottomRight: Radius.circular(32),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withValues(alpha: 0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                        child: Row(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 38,
                                    backgroundColor: Colors.grey.shade200,
                                    backgroundImage: NetworkImage(
                                      profile.avatar ??
                                          'https://i.pravatar.cc/150?img=33',
                                    ),
                                  ),
                                ),
                                if (profile.verified)
                                  Positioned(
                                    bottom: 2,
                                    right: 2,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.verified,
                                        color: Colors.blue,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.name,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    profile.email,
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                      fontSize: 13,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    profile.phone ?? 'Chưa cấu hình SĐT',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Material(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                              child: IconButton(
                                icon: const Icon(
                                  Icons.edit_rounded,
                                  color: Colors.white,
                                ),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        EditProfileScreen(profile: profile),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (profile.bio != null &&
                                profile.bio!.isNotEmpty) ...[
                              const Text(
                                'Giới thiệu bản thân',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                                child: Text(
                                  '“${profile.bio}”',
                                  style: TextStyle(
                                    fontStyle: FontStyle.italic,
                                    color: Colors.grey.shade700,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],

                            const Row(
                              children: [
                                Icon(
                                  Icons.tune_rounded,
                                  size: 20,
                                  color: Colors.orange,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Tiêu chuẩn không gian & Bạn ghép',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.03),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(18.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Thông tin cơ bản dạng Row (Đã fix lỗi căn chỉnh vị trí sang 2 bên)
                                  _buildInfoRow(
                                    'Ngân sách tối thiểu',
                                    _formatCurrency(profile.budgetMin),
                                  ),
                                  _buildInfoRow(
                                    'Ngân sách tối đa',
                                    _formatCurrency(profile.budgetMax),
                                  ),
                                  _buildInfoRow(
                                    'Khu vực ưu tiên',
                                    profile.neighborhoods.isNotEmpty &&
                                            profile.neighborhoods.first !=
                                                'Chưa chọn'
                                        ? profile.neighborhoods.join(', ')
                                        : 'Chưa cập nhật',
                                  ),
                                  _buildInfoRow(
                                    'Kiểu lối sống',
                                    _getLifestyleArchetypeVn(
                                      profile.lifestyleArchetype,
                                    ),
                                  ),

                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 14.0,
                                    ),
                                    child: Divider(height: 1, thickness: 1),
                                  ),

                                  // Phần hiển thị các Tag
                                  Text(
                                    'Đặc điểm tương thích lý tưởng:',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8.0,
                                    runSpacing: 8.0,
                                    children: [
                                      _buildPreferenceTag(
                                        profile.cleanliness == 'very_clean'
                                            ? 'Rất sạch sẽ, kĩ tính'
                                            : 'Sạch sẽ vừa đủ',
                                        Colors.orange,
                                      ),
                                      _buildPreferenceTag(
                                        profile.noiseLevel == 'quiet'
                                            ? 'Không gian yên tĩnh'
                                            : 'Không gian sôi động',
                                        Colors.blue,
                                      ),
                                      _buildPreferenceTag(
                                        _getSocialEnvironmentLabel(
                                          profile.prioritySocialEnvironment,
                                        ),
                                        Colors.teal,
                                      ),
                                      _buildPreferenceTag(
                                        profile.acceptSmokingRoommates == true
                                            ? 'Chấp nhận khói thuốc'
                                            : 'Không hút thuốc',
                                        profile.acceptSmokingRoommates == true
                                            ? Colors.red
                                            : Colors.green,
                                      ),
                                      _buildPreferenceTag(
                                        profile.acceptPets == true
                                            ? 'Chấp nhận thú cưng'
                                            : 'Không nuôi động vật',
                                        Colors.purple,
                                      ),
                                    ],
                                  ),

                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 18.0,
                                    ),
                                    child: Divider(height: 1, thickness: 1),
                                  ),

                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const PreferenceQuestionnaireScreen(),
                                              ),
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.edit_note_rounded,
                                            size: 22,
                                            color: Colors.orange,
                                          ),
                                          label: const Text(
                                            'Sửa ưu tiên',
                                            style: TextStyle(
                                              color: Colors.orange,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            side: const BorderSide(
                                              color: Colors.orange,
                                              width: 1.5,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 14,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),

                                      Expanded(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.orange.withValues(
                                                  alpha: 0.25,
                                                ),
                                                blurRadius: 10,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: ElevatedButton.icon(
                                            onPressed: () {
                                              Navigator.pushNamed(
                                                context,
                                                '/preferences',
                                              );

                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: const Row(
                                                    children: [
                                                      Icon(
                                                        Icons.auto_awesome,
                                                        color: Colors.white,
                                                      ),
                                                      SizedBox(width: 10),
                                                      Text(
                                                        'Đang dùng thuật toán AI lọc phòng phù hợp...',
                                                      ),
                                                    ],
                                                  ),
                                                  backgroundColor:
                                                      Colors.orange.shade700,
                                                  behavior:
                                                      SnackBarBehavior.floating,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10,
                                                        ),
                                                  ),
                                                ),
                                              );
                                            },
                                            icon: const Icon(
                                              Icons.auto_awesome,
                                              size: 18,
                                              color: Colors.white,
                                            ),
                                            label: const Text(
                                              'Xem gợi ý',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.orange,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 14,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              elevation: 0,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Occupancy Section
                      if (occupancyState is OccupancyLoaded &&
                          occupancyState.response.hasOccupancy) ...[
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.home_rounded,
                                    size: 20,
                                    color: Colors.orange,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Phòng đang thuê',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.03,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(18.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      occupancyState
                                          .response
                                          .occupancy!
                                          .room
                                          .title,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.location_on,
                                          size: 16,
                                          color: Colors.grey[600],
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            occupancyState
                                                .response
                                                .occupancy!
                                                .room
                                                .address,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    const Divider(),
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
                                                      SharedResourcesScreen(
                                                        roomId: occupancyState
                                                            .response
                                                            .occupancy!
                                                            .roomId,
                                                      ),
                                                ),
                                              );
                                            },
                                            icon: const Icon(
                                              Icons.devices,
                                              size: 18,
                                            ),
                                            label: const Text(
                                              'Tài nguyên chung',
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.blue,
                                              minimumSize: const Size(0, 44),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: () {
                                              Navigator.pushNamed(
                                                context,
                                                '/water_bill',
                                                arguments: {
                                                  'roomId': occupancyState
                                                      .response
                                                      .occupancy!
                                                      .roomId,
                                                },
                                              );
                                            },
                                            icon: const Icon(
                                              Icons.receipt_long,
                                              size: 18,
                                            ),
                                            label: const Text('Tiền điện nước'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green,
                                              minimumSize: const Size(0, 44),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          }
          return const Center(
            child: Text('Lỗi tải dữ liệu. Vui lòng thử lại.'),
          );
        },
      ),
    );
  }

  // SỬA ĐỔI CHÍNH: Thay đổi sang MainAxisAlignment.spaceBetween để đẩy thông tin về 2 rìa màn hình cực đẹp
  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferenceTag(String text, Color baseColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: baseColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: baseColor.withValues(alpha: 0.35), width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: baseColor.withValues(alpha: 0.9),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _getSocialEnvironmentLabel(int? priority) {
    final val = priority ?? 3;
    if (val <= 2) return 'Cần riêng tư, ít người';
    if (val >= 4) return 'Thích sôi động, đông người';
    return 'Giao tiếp vừa phải';
  }

  String _getLifestyleArchetypeVn(String? archetype) {
    switch (archetype) {
      case 'Privacy Seeker':
        return 'Cần riêng tư';
      case 'Remote Worker':
        return 'Làm việc tự do (Remote)';
      case 'Social Butterfly':
        return 'Giao thiệp rộng rãi';
      case 'Student':
        return 'Sinh viên học sinh';
      case 'Young Professional':
        return 'Người đi làm trẻ';
      default:
        return 'Cân bằng';
    }
  }
}
