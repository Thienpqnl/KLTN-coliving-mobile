import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/core/network/api_client.dart';
import 'package:flutter_application_kltn/injection/service_locator.dart';

class PreferenceQuestionnaireScreen extends StatefulWidget {
  const PreferenceQuestionnaireScreen({super.key});

  @override
  State<PreferenceQuestionnaireScreen> createState() =>
      _PreferenceQuestionnaireScreenState();
}

class _PreferenceQuestionnaireScreenState
    extends State<PreferenceQuestionnaireScreen> {
  int _currentStep = 1;
  final int _totalSteps = 4;
  bool _isSaving = false;
  final _budgetMinController = TextEditingController(text: '3000000');
  final _budgetMaxController = TextEditingController(text: '10000000');
  String _preferredDistrict = '';
  String _lifestyleArchetype = 'Young Professional';
  double _priorityCleanliness = 3.0;
  double _prioritySocialEnvironment = 3.0;
  bool _acceptSmokingRoommates = false;
  bool _acceptPets = false;

  @override
  void dispose() {
    _budgetMinController.dispose();
    _budgetMaxController.dispose();
    super.dispose();
  }

  void _handleNext() {
    if (_currentStep < _totalSteps) {
      setState(() => _currentStep++);
    }
  }

  void _handlePrev() {
    if (_currentStep > 1) {
      setState(() => _currentStep--);
    }
  }

  Future<void> _submitPreferences() async {
    final apiClient = getIt<ApiClient>();
    final Map<String, dynamic> payload = {
      "budgetMinVnd": int.tryParse(_budgetMinController.text) ?? 0,
      "budgetMaxVnd": int.tryParse(_budgetMaxController.text) ?? 20000000,
      "preferredDistrict": _preferredDistrict.isNotEmpty
          ? _preferredDistrict
          : null,
      "lifestyleArchetype": _lifestyleArchetype,
      "priorityCleanliness": _priorityCleanliness.toInt(),
      "prioritySocialEnvironment": _prioritySocialEnvironment.toInt(),
      "acceptSmokingRoommates": _acceptSmokingRoommates,
      "acceptPets": _acceptPets,
    };

    try {
      print('Sending Preferences Payload: $payload');
      await apiClient.post('/preferences', data: payload);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lưu thành công! Đang tìm phòng phù hợp...'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushNamed(context, '/preferences');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    double progress = (_currentStep - 1) / (_totalSteps - 1);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bộ Câu Hỏi Sở Thích',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 1. THANH TIẾN TRÌNH (PROGRESS BAR)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Bước $_currentStep/$_totalSteps',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[200],
                  color: Colors.orange,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),

          // 2. NỘI DUNG TỪNG BƯỚC KHẢO SÁT
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: _buildCurrentStepContent(),
            ),
          ),
          _buildNavigationRow(),
        ],
      ),
    );
  }

  Widget _buildCurrentStepContent() {
    switch (_currentStep) {
      case 1:
        return _buildStepBudget();
      case 2:
        return _buildStepLocationAndLifestyle();
      case 3:
        return _buildStepEnvironment();
      case 4:
        return _buildStepAdditional();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStepBudget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ngân sách hàng tháng',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Xác định mức giá phòng hợp với tài chính của bạn.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _budgetMinController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Tối thiểu (VND)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.money_off),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _budgetMaxController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Tối đa (VND)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.attach_money),
          ),
        ),
      ],
    );
  }

  Widget _buildStepLocationAndLifestyle() {
    final archetypes = [
      {
        'val': 'Privacy Seeker',
        'title': 'Cần riêng tư',
        'desc': 'Không ồn ào, ít giao tiếp',
      },
      {
        'val': 'Remote Worker',
        'title': 'Làm việc ở nhà',
        'desc': 'Cần không gian yên tĩnh',
      },
      {
        'val': 'Social Butterfly',
        'title': 'Thích giao tiếp',
        'desc': 'Vui vẻ, thường có bạn',
      },
      {'val': 'Student', 'title': 'Sinh viên', 'desc': 'Linh hoạt, ít ở nhà'},
      {
        'val': 'Young Professional',
        'title': 'Chuyên gia trẻ',
        'desc': 'Cân bằng công việc & cuộc sống',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Khu vực mong muốn',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _preferredDistrict.isEmpty ? null : _preferredDistrict,
          hint: const Text('-- Không ưu tiên khu vực --'),
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: const [
            DropdownMenuItem(value: 'TD', child: Text('Thành phố Thủ Đức')),

            // Các Quận nội thành
            DropdownMenuItem(value: 'Q1', child: Text('Quận 1')),
            DropdownMenuItem(value: 'Q3', child: Text('Quận 3')),
            DropdownMenuItem(value: 'Q4', child: Text('Quận 4')),
            DropdownMenuItem(value: 'Q5', child: Text('Quận 5')),
            DropdownMenuItem(value: 'Q6', child: Text('Quận 6')),
            DropdownMenuItem(value: 'Q7', child: Text('Quận 7')),
            DropdownMenuItem(value: 'Q8', child: Text('Quận 8')),
            DropdownMenuItem(value: 'Q10', child: Text('Quận 10')),
            DropdownMenuItem(value: 'Q11', child: Text('Quận 11')),
            DropdownMenuItem(value: 'Q12', child: Text('Quận 12')),
            DropdownMenuItem(value: 'BTan', child: Text('Quận Bình Tân')),
            DropdownMenuItem(value: 'BTh', child: Text('Quận Bình Thạnh')),
            DropdownMenuItem(value: 'GV', child: Text('Quận Gò Vấp')),
            DropdownMenuItem(value: 'PN', child: Text('Quận Phú Nhuận')),
            DropdownMenuItem(value: 'TB', child: Text('Quận Tân Bình')),
            DropdownMenuItem(value: 'TPhu', child: Text('Quận Tân Phú')),

            // Các Huyện ngoại thành
            DropdownMenuItem(value: 'BC', child: Text('Huyện Bình Chánh')),
            DropdownMenuItem(value: 'CG', child: Text('Huyện Cần Giờ')),
            DropdownMenuItem(value: 'CC', child: Text('Huyện Củ Chi')),
            DropdownMenuItem(value: 'HM', child: Text('Huyện Hóc Môn')),
            DropdownMenuItem(value: 'NB', child: Text('Huyện Nhà Bè')),
          ],
          onChanged: (val) => setState(() => _preferredDistrict = val ?? ''),
        ),
        const SizedBox(height: 28),
        const Text(
          'Lối sống của bạn',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...archetypes.map((opt) {
          bool isSelected = _lifestyleArchetype == opt['val'];
          return Card(
            color: isSelected ? Colors.purple[50] : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isSelected ? Colors.purple : Colors.grey[300]!,
                width: 2,
              ),
            ),
            child: ListTile(
              title: Text(
                opt['title']!,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(opt['desc']!),
              onTap: () => setState(() => _lifestyleArchetype = opt['val']!),
            ),
          );
        }),
      ],
    );
  }

  // BƯỚC 3: ĐỘ SẠCH SẼ & MÔI TRƯỜNG
  Widget _buildStepEnvironment() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Độ sạch thế nào?',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Bình thường'),
            Text(
              '${_priorityCleanliness.toInt()}/5',
              style: const TextStyle(
                fontSize: 20,
                color: Colors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text('Rất sạch'),
          ],
        ),
        Slider(
          value: _priorityCleanliness,
          min: 1,
          max: 5,
          divisions: 4,
          activeColor: Colors.orange,
          onChanged: (val) => setState(() => _priorityCleanliness = val),
        ),
        const SizedBox(height: 32),
        const Text(
          'Môi trường sống của bạn?',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Cần riêng tư, yên tĩnh'),
            Text(
              '${_prioritySocialEnvironment.toInt()}/5',
              style: const TextStyle(
                fontSize: 20,
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text('Thích hội hè, đông người'),
          ],
        ),
        Slider(
          value: _prioritySocialEnvironment,
          min: 1,
          max: 5,
          divisions: 4,
          activeColor: Colors.blue,
          onChanged: (val) => setState(() => _prioritySocialEnvironment = val),
        ),
      ],
    );
  }

  // BƯỚC 4: ĐIỀU KIỆN ROOMMATE & TÓM TẮT
  Widget _buildStepAdditional() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tùy chọn khác',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        CheckboxListTile(
          title: const Text('Chấp nhận roommate hút thuốc?'),
          value: _acceptSmokingRoommates,
          activeColor: Colors.orange,
          onChanged: (val) =>
              setState(() => _acceptSmokingRoommates = val ?? false),
        ),
        CheckboxListTile(
          title: const Text('Chấp nhận roommate nuôi thú cưng?'),
          value: _acceptPets,
          activeColor: Colors.blue,
          onChanged: (val) => setState(() => _acceptPets = val ?? false),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.amber[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.amber),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tóm tắt khảo sát của bạn:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              Text(
                '• Quận mong muốn: ${_preferredDistrict.isEmpty ? "Không ưu tiên" : _preferredDistrict}',
              ),
              Text('• Kiểu Lối sống: $_lifestyleArchetype'),
              Text(
                '• Ưu tiên không gian yên tĩnh/ít người: ${_prioritySocialEnvironment <= 2.0 ? "Đúng (Yên tĩnh)" : "Không (Thích nhộn nhịp)"}',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationRow() {
    bool isLastStep = _currentStep == _totalSteps;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _currentStep == 1 ? null : _handlePrev,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('← QUAY LẠI'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _isSaving
                  ? null
                  : (isLastStep ? _submitPreferences : _handleNext),
              style: ElevatedButton.styleFrom(
                backgroundColor: isLastStep ? Colors.green : Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      isLastStep ? 'TÌM PHÒNG NGAY' : 'TIẾP TỤC →',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
