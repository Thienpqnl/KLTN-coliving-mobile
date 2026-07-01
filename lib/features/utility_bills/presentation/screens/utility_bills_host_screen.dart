import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/core/network/clodinary_service.dart';
import 'package:flutter_application_kltn/features/utility_bills/domain/entities/utility_bill.dart';
import 'package:flutter_application_kltn/features/utility_bills/presentation/bloc/utility_bill_bloc.dart';
import 'package:flutter_application_kltn/features/utility_bills/presentation/bloc/utility_bill_event.dart';
import 'package:flutter_application_kltn/features/utility_bills/presentation/bloc/utility_bill_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class UtilityBillsHostScreen extends StatefulWidget {
  final String contractId;
  final String roomId;
  const UtilityBillsHostScreen({
    super.key,
    this.contractId = '',
    this.roomId = '',
  });

  @override
  State<UtilityBillsHostScreen> createState() => _UtilityBillsHostScreenState();
}

class _UtilityBillsHostScreenState extends State<UtilityBillsHostScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  final CloudinaryService _cloudinaryService = CloudinaryService();

  @override
  void initState() {
    super.initState();
    context.read<UtilityBillBloc>().add(
      FetchUtilityBills(contractId: widget.contractId, roomId: widget.roomId),
    );
  }

  Future<void> _pickAndUploadImage(String billId) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        final file = File(image.path);
        final imageUrl = await _cloudinaryService.uploadImage(file);
        context.read<UtilityBillBloc>().add(
          SubmitPaymentProof(billId: billId, paymentProofUrl: imageUrl),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi khi tải ảnh: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiền điện nước'),
        backgroundColor: Colors.blue,
      ),
      body: BlocConsumer<UtilityBillBloc, UtilityBillState>(
        listener: (context, state) {
          if (state is PaymentProofSubmitted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
            context.read<UtilityBillBloc>().add(
              FetchUtilityBills(
                contractId: widget.contractId,
                roomId: widget.roomId,
              ),
            );
          } else if (state is PaymentProofApproved) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
            context.read<UtilityBillBloc>().add(
              FetchUtilityBills(
                contractId: widget.contractId,
                roomId: widget.roomId,
              ),
            );
          } else if (state is UtilityBillFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error)));
          }
        },
        builder: (context, state) {
          if (state is UtilityBillLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is UtilityBillLoaded) {
            if (state.bills.isEmpty) {
              return const Center(child: Text('Không có hóa đơn nào'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.bills.length,
              itemBuilder: (context, index) {
                final bill = state.bills[index];
                return _buildBillCard(bill);
              },
            );
          } else if (state is UtilityBillFailure) {
            return Center(child: Text('Đã xảy ra lỗi: ${state.error}'));
          }
          return const Center(child: Text('Không có dữ liệu'));
        },
      ),
    );
  }

  Widget _buildBillCard(UtilityBillEntity bill) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tháng ${bill.month}/${bill.year}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                _buildStatusChip(bill.status),
              ],
            ),
            const SizedBox(height: 16),
            _buildUsageSection(
              'Điện',
              bill.electricityUsage,
              bill.electricityCost,
              Icons.bolt,
            ),
            const SizedBox(height: 12),
            _buildUsageSection(
              'Nước',
              bill.waterUsage,
              bill.waterCost,
              Icons.water_drop,
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tổng cộng',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  _formatCurrency(bill.totalCost),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            if (bill.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Ghi chú: ${bill.notes}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
            if (bill.hasPaymentProof) ...[
              const SizedBox(height: 12),
              _buildPaymentProofSection(bill),
            ] else if (bill.isPending) ...[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => _pickAndUploadImage(bill.id),
                icon: const Icon(Icons.upload_file),
                label: const Text('Tải lên bằng chứng thanh toán'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 44),
                  backgroundColor: Colors.blue,
                ),
              ),
            ],
            if (bill.isPending && bill.hasPaymentProof) ...[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  context.read<UtilityBillBloc>().add(
                    ApprovePaymentProof(bill.id),
                  );
                },
                icon: const Icon(Icons.check_circle),
                label: const Text('Duyệt thanh toán'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 44),
                  backgroundColor: Colors.green,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUsageSection(String label, int usage, int cost, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: label == 'Điện'
                ? Colors.yellow.withOpacity(0.1)
                : Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: label == 'Điện' ? Colors.yellow[700] : Colors.blue[700],
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$usage đơn vị',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        Text(
          _formatCurrency(cost),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;

    switch (status.toUpperCase()) {
      case 'PAID':
        color = Colors.green;
        label = 'Đã thanh toán';
        break;
      case 'PENDING':
        color = Colors.orange;
        label = 'Chờ thanh toán';
        break;
      default:
        color = Colors.grey;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPaymentProofSection(UtilityBillEntity bill) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                'Bằng chứng thanh toán',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () {
              // Gọi hàm hiển thị ảnh phóng to khi bấm vào
              _showFullImage(context, '${bill.paymentProofUrl}');
            },
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  '${bill.paymentProofUrl}',
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Center(child: Text('Lỗi tải hình ảnh!'));
                  },
                ),
              ),
            ),
          ),

          if (bill.paymentProofSubmittedAt != null) ...[
            const SizedBox(height: 8),
            Text(
              'Đã tải lên: ${DateFormat('dd/MM/yyyy HH:mm').format(bill.paymentProofSubmittedAt!)}',
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            ),
          ],
          if (bill.approvedAt != null) ...[
            const SizedBox(height: 4),
            Text(
              'Đã duyệt: ${DateFormat('dd/MM/yyyy HH:mm').format(bill.approvedAt!)}',
              style: TextStyle(fontSize: 10, color: Colors.green[700]),
            ),
          ],
        ],
      ),
    );
  }

  String _formatCurrency(int amount) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    return formatter.format(amount);
  }

  void _showFullImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      barrierDismissible: true, // Cho phép bấm ra ngoài vùng đen để đóng ảnh
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent, // Nền trong suốt
          insetPadding: EdgeInsets.zero, // Chiếm toàn bộ màn hình
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Vùng màu đen mờ phía sau ảnh
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(color: Colors.black.withOpacity(0.85)),
              ),

              // Hình ảnh hiển thị, có tính năng dùng 2 ngón tay thu phóng
              InteractiveViewer(
                panEnabled: true,
                minScale: 0.5,
                maxScale: 4.0,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Text(
                        'Lỗi tải hình ảnh!',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  },
                ),
              ),

              // Nút bấm X để tắt nằm ở góc trên bên phải
              Positioned(
                top: MediaQuery.of(context).padding.top + 10,
                right: 20,
                child: CircleAvatar(
                  backgroundColor: Colors.black45,
                  child: IconButton(
                    icon: Icon(Icons.close, color: Colors.white, size: 24),
                    onPressed: () {
                      Navigator.of(context).pop(); // Đóng ảnh phóng to
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
