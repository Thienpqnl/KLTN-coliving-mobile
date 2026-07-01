import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/core/config/map_config.dart';
import 'package:flutter_application_kltn/core/network/clodinary_service.dart';
import 'package:flutter_application_kltn/core/services/geocoding_service.dart';
import 'package:flutter_application_kltn/core/widgets/map/map_picker.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_bloc.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_event.dart';
import 'package:flutter_application_kltn/features/host/presentation/bloc/host_rooms/host_rooms_state.dart';
import 'package:flutter_application_kltn/injection/service_locator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class HostCreateRoomScreen extends StatefulWidget {
  const HostCreateRoomScreen({super.key});

  @override
  State<HostCreateRoomScreen> createState() => _HostCreateRoomScreenState();
}

class _HostCreateRoomScreenState extends State<HostCreateRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  final CloudinaryService _cloudinaryService = CloudinaryService();

  // --- File ảnh cục bộ người dùng chọn ---
  final List<File> _selectedFiles = [];
  bool _isUploadingImages = false;

  // --- Controllers điền thông tin văn bản ---
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _areaController = TextEditingController();
  final _addressController = TextEditingController();
  final _descController = TextEditingController();
  final _occupationController = TextEditingController();
  final _curfewController = TextEditingController();
  final _maxOccupantsController = TextEditingController(text: '1');
  final _latController = TextEditingController(
    text: MapConfig.defaultLat.toString(),
  );
  final _lngController = TextEditingController(
    text: MapConfig.defaultLng.toString(),
  );

  String _cleanlinessRequired = 'medium'; // low | medium | high
  String _noiseTolerance = 'moderate'; // quiet | moderate | active
  String _guestPolicy = 'occasionally'; // no_guests | occasionally | frequently
  String _preferredSleepHabit = 'normal'; // early | normal | late
  String _preferredGender = 'any'; // male | female | any

  // --- Trạng thái Boolean Toggles ---
  bool _allowSmoking = false;
  bool _allowPets = false;

  // --- Tiện ích được lựa chọn ---
  final List<String> _selectedAmenityIds = [];
  final Map<String, String> _availableAmenities = {
    '00e6235e-c81d-4437-b76e-7a3c28afc5f3': 'Có hầm để xe',
    '3ac55957-a243-4be8-8d40-ae92912d23b0': 'Giờ giấc tự do',
    '50962634-fe2f-481b-bdcd-69e4ebd86fe1': 'Có máy giặt',
    '52052408-4ecb-4802-ba88-ea75f4522761': 'Không chung chủ',
    '603033a0-bd6e-463b-b1ba-72257e93452e': 'Có gác',
    '822c97c7-baf9-4b49-8d86-baf77192bd83': 'Có kệ bếp',
    '8a1df6e3-a421-486f-a9a2-e0be1af60ea0': 'Có tủ lạnh',
    '9db2a976-1795-4560-a388-27e931f7dfc5': 'Có thang máy',
    'd3631b23-f852-49b5-b5ba-5f70f559c8d4': 'Đầy đủ nội thất',
    'de37d754-fb50-4aa0-9d56-a95c27c6caf4': 'Có máy lạnh',
    'e7f3fe82-59d4-4055-a6b5-77baf13c4a67': 'Có bảo vệ 24/24',
  };
  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _areaController.dispose();
    _addressController.dispose();
    _descController.dispose();
    _occupationController.dispose();
    _curfewController.dispose();
    _maxOccupantsController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  // --- Hàm chọn nhiều ảnh từ thiết bị ---
  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          _selectedFiles.addAll(
            images.map((xFile) => File(xFile.path)).toList(),
          );
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi không thể mở thư viện ảnh: $e")),
      );
    }
  }

  // --- Xử lý tải ảnh lên Cloudinary và Submit Payload sang Bloc ---
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedFiles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "⚠️ Vui lòng tải lên ít nhất 1 hình ảnh thực tế của phòng trọ",
          ),
          backgroundColor: Colors.amber,
        ),
      );
      return;
    }

    setState(() {
      _isUploadingImages = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(color: Color(0xFF2563EB)),
            SizedBox(width: 20),
            Text(
              "Đang tải ảnh lên Cloudinary...",
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );

    List<String> uploadedUrls = [];
    try {
      uploadedUrls = await _cloudinaryService.uploadMultipleImages(
        _selectedFiles,
      );
    } catch (e) {
      Navigator.pop(context);
      setState(() {
        _isUploadingImages = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Upload ảnh thất bại: ${e.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pop(context);
    setState(() {
      _isUploadingImages = false;
    });
    final Map<String, dynamic> roomPayload = {
      "title": _titleController.text,
      "description": _descController.text,
      "price": double.tryParse(_priceController.text) ?? 0.0,
      "area": _areaController.text,
      "address": _addressController.text,
      "latitude": double.tryParse(_latController.text) ?? MapConfig.defaultLat,
      "longitude": double.tryParse(_lngController.text) ?? MapConfig.defaultLng,
      "cleanlinessRequired": _cleanlinessRequired,
      "noiseTolerance": _noiseTolerance,
      "guestPolicy": _guestPolicy,
      "preferredSleepHabit": _preferredSleepHabit,
      "preferredOccupation": _occupationController.text.isEmpty
          ? null
          : _occupationController.text,
      "curfewPolicy": _curfewController.text.isEmpty
          ? null
          : _curfewController.text,
      "maxOccupants":
          int.tryParse(_maxOccupantsController.text) ?? 1, // Kiểu Số nguyên int
      "preferredGender": _preferredGender,
      "allowSmoking": _allowSmoking,
      "allowPets": _allowPets,
      "image":
          uploadedUrls, // Mảng chứa danh sách link ảnh nhận về từ Cloudinary
      "amenityIds": _selectedAmenityIds,
    };

    if (mounted) {
      // Trigger sang Bloc để gửi dữ liệu đi bài đăng phòng trọ mới
      context.read<HostRoomsBloc>().add(CreateRoomEvent(roomPayload));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          "Tạo Bài Đăng Phòng Mới",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: BlocListener<HostRoomsBloc, HostRoomsState>(
        listener: (context, state) {
          if (state is CreateRoomSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Đăng phòng và đồng bộ dữ liệu thành công!"),
                backgroundColor: Colors.green,
              ),
            );
            context.read<HostRoomsBloc>().add(
              FetchHostRooms(),
            ); // Làm mới lại danh sách Inventory phòng
            Navigator.pop(context); // Quay trở về màn hình Inventory phòng
          } else if (state is HostRoomsFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Gửi dữ liệu thất bại: ${state.error}"),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionTitle("1. Thông tin cơ bản căn phòng"),
              _buildTextField(
                "Tiêu đề bài viết *",
                _titleController,
                "Ví dụ: Phòng khép kín đủ đồ gần Đại Học Quốc Gia",
                validator: (v) =>
                    v!.isEmpty ? "Vui lòng điền tiêu đề bài đăng" : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      "Giá thuê (VND / Tháng) *",
                      _priceController,
                      "3500000",
                      isNumber: true,
                      validator: (v) =>
                          v!.isEmpty ? "Vui lòng nhập giá phòng" : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      "Diện tích (Ví dụ: 25 m2) *",
                      _areaController,
                      "25 m2",
                      validator: (v) =>
                          v!.isEmpty ? "Vui lòng nhập diện tích" : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildTextField(
                "Địa chỉ chi tiết nơi cho thuê *",
                _addressController,
                "Số nhà, tên ngõ, tên đường, phường, quận...",
                validator: (v) =>
                    v!.isEmpty ? "Vui lòng nhập địa chỉ cụ thể" : null,
              ),
              const SizedBox(height: 16),
              MapPicker(
                geocodingService: getIt<GeocodingService>(),
                initialLat: double.tryParse(_latController.text),
                initialLng: double.tryParse(_lngController.text),
                onLocationSelect: (lat, lng, address) {
                  _latController.text = lat.toStringAsFixed(6);
                  _lngController.text = lng.toStringAsFixed(6);
                  if (_addressController.text.trim().isEmpty ||
                      _addressController.text == 'Không tìm thấy địa chỉ') {
                    _addressController.text = address;
                  }
                  setState(() {});
                },
              ),
              const SizedBox(height: 12),
              _buildTextField(
                "Mô tả chi tiết phòng trọ *",
                _descController,
                "Các chi phí phát sinh dịch vụ (Điện, nước, internet), nội thất có sẵn...",
                maxLines: 4,
                validator: (v) => v!.length < 10
                    ? "Vui lòng viết mô tả phòng chi tiết tối thiểu 10 ký tự"
                    : null,
              ),

              const SizedBox(height: 20),
              _buildSectionTitle(
                "2. Bộ tiêu chí tìm người ở ghép (AI Matching giống Web)",
              ),
              _buildDropdownField(
                "Yêu cầu mức độ sạch sẽ",
                _cleanlinessRequired,
                {
                  'low': 'Thoải mái (Thấp)',
                  'medium': 'Trung bình (Gọn gàng)',
                  'high': 'Ngăn nắp, sạch sẽ (Cao)',
                },
                (val) => setState(() => _cleanlinessRequired = val!),
              ),
              const SizedBox(height: 12),
              _buildDropdownField(
                "Mức độ chịu tiếng ồn",
                _noiseTolerance,
                {
                  'quiet': 'Cần không gian yên tĩnh',
                  'moderate': 'Bình thường',
                  'active': 'Thoải mái, vui vẻ',
                },
                (val) => setState(() => _noiseTolerance = val!),
              ),
              const SizedBox(height: 12),
              _buildDropdownField(
                "Quy định dẫn khách/bạn bè về phòng",
                _guestPolicy,
                {
                  'rarely': 'Không cho phép dẫn bạn về',
                  'occasionally': 'Thỉnh thoảng mới được',
                  'frequently': 'Thoải mái dẫn bạn về chơi',
                },
                (val) => setState(() => _guestPolicy = val!),
              ),
              const SizedBox(height: 12),
              _buildDropdownField(
                "Thói quen sinh hoạt/Giờ ngủ",
                _preferredSleepHabit,
                {
                  'early': 'Dậy sớm ngủ sớm (Trước 23h)',
                  'normal': 'Giờ giấc bình thường',
                  'late': 'Cú đêm sinh hoạt muộn',
                },
                (val) => setState(() => _preferredSleepHabit = val!),
              ),
              const SizedBox(height: 12),
              _buildDropdownField(
                "Giới tính ưu tiên tuyển",
                _preferredGender,
                {
                  'male': 'Chỉ tìm Nam ở ghép',
                  'female': 'Chỉ tìm Nữ ở ghép',
                  'any': 'Nam hoặc Nữ đều được',
                },
                (val) => setState(() => _preferredGender = val!),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      "Nghề nghiệp ưu tiên",
                      _occupationController,
                      "Ví dụ: Sinh viên / Người đi làm",
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      "Số người ở tối đa trong phòng",
                      _maxOccupantsController,
                      "1",
                      isNumber: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildTextField(
                "Chính sách nội quy giờ giấc (Curfew)",
                _curfewController,
                "Ví dụ: Không về muộn sau 23h đêm",
              ),
              const SizedBox(height: 8),

              SwitchListTile(
                title: const Text(
                  "Cho phép người thuê hút thuốc",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                value: _allowSmoking,
                activeThumbColor: const Color(0xFF2563EB),
                onChanged: (val) => setState(() => _allowSmoking = val),
              ),
              SwitchListTile(
                title: const Text(
                  "Cho phép nuôi thú cưng (Chó, mèo...)",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                value: _allowPets,
                activeThumbColor: const Color(0xFF2563EB),
                onChanged: (val) => setState(() => _allowPets = val),
              ),

              const SizedBox(height: 20),
              _buildSectionTitle("3. Danh sách tiện ích phòng trọ cung cấp"),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _availableAmenities.entries.map((entry) {
                  final isSelected = _selectedAmenityIds.contains(entry.key);
                  return FilterChip(
                    label: Text(
                      entry.value,
                      style: TextStyle(
                        color: isSelected
                            ? const Color(0xFF2563EB)
                            : Colors.black,
                        fontSize: 13,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: const Color(
                      0xFF2563EB,
                    ).withValues(alpha: 0.12),
                    checkmarkColor: const Color(0xFF2563EB),
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          _selectedAmenityIds.add(entry.key);
                        } else {
                          _selectedAmenityIds.remove(entry.key);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),
              _buildSectionTitle("4. Tải lên hình ảnh thực tế phòng trọ"),
              _buildImagePickerComponent(),

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isUploadingImages ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: _isUploadingImages
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        "Đăng Tải Phòng Lên Hệ Thống",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1E293B),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    String hint, {
    bool isNumber = false,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF475569),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: isNumber
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          maxLines: maxLines,
          validator: validator,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Color(0xFF2563EB),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 1),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(
    String label,
    String value,
    Map<String, String> items,
    Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF475569),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF475569)),
              style: const TextStyle(color: Colors.black, fontSize: 14),
              onChanged: onChanged,
              items: items.entries.map((entry) {
                return DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(entry.value),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePickerComponent() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.blue[50]?.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFF2563EB).withValues(alpha: 0.3),
            ),
          ),
          child: InkWell(
            onTap: _pickImages,
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_photo_alternate_outlined,
                  color: Color(0xFF2563EB),
                  size: 30,
                ),
                SizedBox(height: 4),
                Text(
                  "Bấm chọn hình ảnh từ máy ảnh / Gallery",
                  style: TextStyle(
                    color: Color(0xFF2563EB),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_selectedFiles.isNotEmpty)
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedFiles.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(right: 10),
                  width: 90,
                  height: 90,
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          _selectedFiles[index],
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedFiles.removeAt(index)),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.black38,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
