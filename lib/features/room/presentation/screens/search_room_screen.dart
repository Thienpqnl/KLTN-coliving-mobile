import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:flutter_application_kltn/features/profile/presentation/bloc/profile_state.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/room_bloc.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/room_event.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/room_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchRoomScreen extends StatefulWidget {
  const SearchRoomScreen({super.key});

  @override
  State<SearchRoomScreen> createState() => _SearchRoomScreenState();
}

class _SearchRoomScreenState extends State<SearchRoomScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _currentSortBy = 'newest';
  double? _minPrice;
  double? _maxPrice;
  String? _selectedQuickDistrict;

  @override
  void initState() {
    super.initState();
    _triggerSearch();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _triggerSearch() {
    final Map<String, dynamic> queryParams = {
      'page': 1,
      'limit': 12,
      'sortBy': _currentSortBy,
    };

    final String text = _searchController.text.trim();
    if (text.isNotEmpty) {
      queryParams['search'] = text;
    } else if (_selectedQuickDistrict != null) {
      queryParams['search'] = _selectedQuickDistrict;
    }

    if (_minPrice != null) queryParams['minPrice'] = _minPrice;
    if (_maxPrice != null) queryParams['maxPrice'] = _maxPrice;

    context.read<RoomBloc>().add(SearchRoomsTriggered(queryParams));
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _selectedQuickDistrict = null;
      });
      _triggerSearch();
    });
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const Text(
                    'Bộ lọc tìm kiếm',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Sắp xếp theo',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _currentSortBy,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'newest',
                                child: Text('Mới nhất'),
                              ),
                              DropdownMenuItem(
                                value: 'price-low',
                                child: Text('Giá thấp đến cao'),
                              ),
                              DropdownMenuItem(
                                value: 'price-high',
                                child: Text('Giá cao đến thấp'),
                              ),
                              DropdownMenuItem(
                                value: 'area-large',
                                child: Text('Diện tích lớn nhất'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setModalState(() => _currentSortBy = value);
                              }
                            },
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Mức giá thuê',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          RadioGroup<double?>(
                            groupValue:
                                _maxPrice, // Quản lý giá trị đang chọn tập trung tại đây
                            onChanged: (double? value) {
                              setModalState(() {
                                // Cập nhật giá trị hiển thị của nút Radio được chọn
                                _maxPrice = value;

                                // Xử lý logic gán _minPrice tương ứng với từng mức giá chọn
                                if (value == null) {
                                  _minPrice = null;
                                } else if (value == 3000000) {
                                  _minPrice = 0;
                                } else if (value == 5000000) {
                                  _minPrice = 0;
                                }
                              });
                            },
                            child: Column(
                              children: [
                                // 1. Mức giá: Mọi mức giá
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Mọi mức giá'),
                                  leading: Radio<double?>(
                                    value: null,
                                    activeColor: Colors.orange.shade700,
                                    // Đã xóa groupValue và onChanged
                                  ),
                                ),

                                // 2. Mức giá: Dưới 3 triệu
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Dưới 3 triệu'),
                                  leading: Radio<double?>(
                                    value: 3000000,
                                    activeColor: Colors.orange.shade700,
                                    // Đã xóa groupValue và onChanged
                                  ),
                                ),

                                // 3. Mức giá: Dưới 5 triệu
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Dưới 5 triệu'),
                                  leading: Radio<double?>(
                                    value: 5000000,
                                    activeColor: Colors.orange.shade700,
                                    // Đã xóa groupValue và onChanged
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Khu vực nút bấm luôn cố định ở đáy, không bị cuộn mất
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade700,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {});
                        _triggerSearch();
                      },
                      child: const Text(
                        'Áp dụng bộ lọc',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
        title: TextField(
          controller: _searchController,
          onChanged: _onSearchChanged,
          decoration: InputDecoration(
            hintText: 'Tìm theo tên hoặc địa chỉ...',
            prefixIcon: const Icon(Icons.search, color: Colors.grey),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.grey),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                      _triggerSearch();
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.grey.shade100,
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.black),
            onPressed: _showFilterBottomSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          // Thanh chọn nhanh khu vực / tiện ích giống Filter Chips trên web
          Container(
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  _buildFilterChip(
                    'Tân Bình',
                    _selectedQuickDistrict == 'Tân Bình',
                    () {
                      _toggleQuickDistrict('Tân Bình');
                    },
                  ),
                  _buildFilterChip(
                    'Quận 7',
                    _selectedQuickDistrict == 'Quận 7',
                    () {
                      _toggleQuickDistrict('Quận 7');
                    },
                  ),
                  _buildFilterChip('Dưới 5 triệu', _maxPrice == 5000000, () {
                    setState(() {
                      if (_maxPrice == 5000000) {
                        _minPrice = null;
                        _maxPrice = null;
                      } else {
                        _minPrice = 0;
                        _maxPrice = 5000000;
                      }
                    });
                    _triggerSearch();
                  }),
                  _buildFilterChip(
                    'Đại học Nông Lâm',
                    _searchController.text == 'Đại học Nông Lâm',
                    () {
                      setState(() {
                        if (_searchController.text == 'Đại học Nông Lâm') {
                          _searchController.clear();
                        } else {
                          _searchController.text = 'Đại học Nông Lâm';
                        }
                      });
                      _triggerSearch();
                    },
                  ),
                ],
              ),
            ),
          ),

          // Hiển thị kết quả danh sách phòng dựa theo State của BLoC
          Expanded(
            child: BlocBuilder<RoomBloc, RoomState>(
              builder: (context, state) {
                if (state is RoomLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.orange),
                  );
                } else if (state is SearchRoomsSuccess) {
                  if (state.rooms.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.villa_outlined,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Không tìm thấy phòng phù hợp',
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.rooms.length,
                    itemBuilder: (context, index) {
                      final room = state.rooms[index];
                      String imageUrl =
                          'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af';
                      if (room.images != [] && room.images.isNotEmpty) {
                        imageUrl = room.images[0] is Map
                            ? room.images[0]['url']
                            : room.images[0].toString();
                      } else if (room.images != [] && room.images.isNotEmpty) {
                        imageUrl = room.images[0].toString();
                      }
                      return InkWell(
                        onTap: () {
                          final profileState = context
                              .read<ProfileBloc>()
                              .state;
                          String currentUserId = '';

                          if (profileState is ProfileLoaded) {
                            currentUserId = profileState.profile.id;
                          } else if (profileState is ProfileUpdateSuccess) {
                            currentUserId = profileState.profile.id;
                          }

                          Navigator.pushNamed(
                            context,
                            '/room_detail',
                            arguments: {
                              'roomId': room.id,
                              'userId': currentUserId,
                            },
                          );
                        },
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          clipBehavior: Clip.antiAlias,
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Tầng hiển thị Ảnh phòng + Nhãn trạng thái phòng trống
                              Stack(
                                children: [
                                  Image.network(
                                    imageUrl,
                                    height: 180,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                              height: 180,
                                              color: Colors.grey.shade200,
                                              child: const Icon(
                                                Icons.broken_image,
                                                color: Colors.grey,
                                              ),
                                            ),
                                  ),
                                  Positioned(
                                    top: 12,
                                    left: 12,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: room.status == 'AVAILABLE'
                                            ? Colors.white
                                            : Colors.black87,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        room.status == 'AVAILABLE'
                                            ? 'Còn trống'
                                            : 'Đã đủ người',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: room.status == 'AVAILABLE'
                                              ? Colors.orange.shade800
                                              : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              // Tầng hiển thị thông tin Text chi tiết phòng
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            room.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.star,
                                              color: Colors.amber,
                                              size: 16,
                                            ),
                                            Text(
                                              ' ${room.rating}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      room.address,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${(room.price).toString()} đ/tháng',
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: Colors.orange.shade800,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          '${room.area}',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.grey.shade800,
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
                      );
                    },
                  );
                } else if (state is RoomFailure) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'Lỗi tải dữ liệu: ${state.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }
                return const Center(
                  child: Text('Vui lòng nhập từ khóa để quét phòng trọ'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _toggleQuickDistrict(String district) {
    setState(() {
      if (_selectedQuickDistrict == district) {
        _selectedQuickDistrict = null;
      } else {
        _selectedQuickDistrict = district;
        _searchController.clear();
      }
    });
    _triggerSearch();
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: Colors.orange.shade100,
        backgroundColor: Colors.grey.shade100,
        side: BorderSide(
          color: isSelected ? Colors.orange : Colors.grey.shade300,
          width: 0.8,
        ),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? Colors.orange.shade900 : Colors.black87,
        ),
      ),
    );
  }
}
