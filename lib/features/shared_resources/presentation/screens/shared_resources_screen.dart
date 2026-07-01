import 'package:flutter/material.dart';
import 'package:flutter_application_kltn/features/shared_resources/domain/entities/shared_resource.dart';
import 'package:flutter_application_kltn/features/shared_resources/presentation/bloc/shared_resource_bloc.dart';
import 'package:flutter_application_kltn/features/shared_resources/presentation/bloc/shared_resource_event.dart';
import 'package:flutter_application_kltn/features/shared_resources/presentation/bloc/shared_resource_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

class SharedResourcesScreen extends StatefulWidget {
  final String roomId;
  const SharedResourcesScreen({super.key, required this.roomId});

  @override
  State<SharedResourcesScreen> createState() => _SharedResourcesScreenState();
}

class _SharedResourcesScreenState extends State<SharedResourcesScreen> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    context.read<SharedResourceBloc>().add(FetchSharedResources(widget.roomId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tài nguyên chung'),
        backgroundColor: Colors.blue,
      ),
      body: BlocConsumer<SharedResourceBloc, SharedResourceState>(
        listener: (context, state) {
          if (state is BookingCreated) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is BookingStatusUpdated) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is SharedResourceFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error)));
          }
        },
        builder: (context, state) {
          if (state is SharedResourceLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is SharedResourceLoaded) {
            if (state.resources.isEmpty) {
              return const Center(child: Text('Không có tài nguyên nào'));
            }
            return Column(
              children: [
                _buildCalendar(state.resources),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.resources.length,
                    itemBuilder: (context, index) {
                      final resource = state.resources[index];
                      return _buildResourceCard(resource);
                    },
                  ),
                ),
              ],
            );
          } else if (state is SharedResourceFailure) {
            return Center(child: Text('Đã xảy ra lỗi: ${state.error}'));
          }
          return const Center(child: Text('Không có dữ liệu'));
        },
      ),
    );
  }

  Widget _buildCalendar(List<SharedResourceEntity> resources) {
    final bookings = <DateTime>[];
    for (final resource in resources) {
      for (final booking in resource.resourceBookings) {
        if (booking.status == 'APPROVED') {
          bookings.add(booking.startTime);
        }
      }
    }

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        calendarFormat: _calendarFormat,
        eventLoader: (day) {
          return bookings.where((date) => isSameDay(date, day)).toList();
        },
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        },
        onFormatChanged: (format) {
          setState(() {
            _calendarFormat = format;
          });
        },
        onPageChanged: (focusedDay) {
          setState(() {
            _focusedDay = focusedDay;
          });
        },
        calendarStyle: const CalendarStyle(
          markerDecoration: BoxDecoration(
            color: Colors.blue,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildResourceCard(SharedResourceEntity resource) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildResourceIcon(resource.type),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        resource.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        resource.description,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(resource.status),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Tối đa ${resource.maxDurationMinutes} phút',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(width: 16),
                if (resource.requiresApproval)
                  Icon(
                    Icons.verified_user,
                    size: 16,
                    color: Colors.orange[700],
                  ),
                if (resource.requiresApproval) ...[
                  const SizedBox(width: 4),
                  Text(
                    'Cần duyệt',
                    style: TextStyle(fontSize: 12, color: Colors.orange[700]),
                  ),
                ],
              ],
            ),
            if (resource.resourceBookings.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              const Text(
                'Lịch đặt:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 8),
              ...resource.resourceBookings.map(
                (booking) => _buildBookingItem(booking),
              ),
            ],
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _showBookingDialog(resource),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Đặt lịch sử dụng'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                minimumSize: const Size(double.infinity, 40),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResourceIcon(String type) {
    IconData icon;
    Color color;

    switch (type.toUpperCase()) {
      case 'EQUIPMENT':
        icon = Icons.devices;
        color = Colors.blue;
        break;
      case 'SPACE':
        icon = Icons.meeting_room;
        color = Colors.green;
        break;
      default:
        icon = Icons.category;
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 28),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;

    switch (status.toUpperCase()) {
      case 'ACTIVE':
        color = Colors.green;
        label = 'Hoạt động';
        break;
      case 'BUSY':
        color = Colors.orange;
        label = 'Bận';
        break;
      case 'INACTIVE':
        color = Colors.grey;
        label = 'Không hoạt động';
        break;
      default:
        color = Colors.grey;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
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

  Widget _buildBookingItem(ResourceBookingEntity booking) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                booking.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              _buildBookingStatusChip(booking.status),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                DateFormat('dd/MM/yyyy HH:mm').format(booking.startTime),
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward, size: 14, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                DateFormat('HH:mm').format(booking.endTime),
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
          if (booking.status == 'PENDING') ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<SharedResourceBloc>().add(
                        UpdateBookingStatus(
                          bookingId: booking.id,
                          status: 'APPROVED',
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text('Duyệt', style: TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<SharedResourceBloc>().add(
                        UpdateBookingStatus(
                          bookingId: booking.id,
                          status: 'CANCELLED',
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text('Hủy', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBookingStatusChip(String status) {
    Color color;
    String label;

    switch (status.toUpperCase()) {
      case 'APPROVED':
        color = Colors.green;
        label = 'Đã duyệt';
        break;
      case 'PENDING':
        color = Colors.orange;
        label = 'Chờ duyệt';
        break;
      case 'CANCELLED':
        color = Colors.red;
        label = 'Đã hủy';
        break;
      default:
        color = Colors.grey;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showBookingDialog(SharedResourceEntity resource) {
    final titleController = TextEditingController();
    DateTime? startTime;
    DateTime? endTime;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Đặt lịch sử dụng'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resource.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Tiêu đề',
                    hintText: 'Ví dụ: Giặt quần áo',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: Text(
                    startTime != null
                        ? DateFormat('dd/MM/yyyy HH:mm').format(startTime!)
                        : 'Chọn thời gian bắt đầu',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (picked != null) {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (time != null) {
                        setState(() {
                          startTime = DateTime(
                            picked.year,
                            picked.month,
                            picked.day,
                            time.hour,
                            time.minute,
                          );
                        });
                      }
                    }
                  },
                ),
                const SizedBox(height: 8),
                ListTile(
                  title: Text(
                    endTime != null
                        ? DateFormat('dd/MM/yyyy HH:mm').format(endTime!)
                        : 'Chọn thời gian kết thúc',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    if (startTime == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Vui lòng chọn thời gian bắt đầu trước',
                          ),
                        ),
                      );
                      return;
                    }
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: startTime!,
                      firstDate: startTime!,
                      lastDate: startTime!.add(const Duration(days: 1)),
                    );
                    if (picked != null) {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(
                          startTime!.add(const Duration(minutes: 30)),
                        ),
                      );
                      if (time != null) {
                        setState(() {
                          endTime = DateTime(
                            picked.year,
                            picked.month,
                            picked.day,
                            time.hour,
                            time.minute,
                          );
                        });
                      }
                    }
                  },
                ),
                if (startTime != null && endTime != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Thời lượng: ${endTime!.difference(startTime!).inMinutes} phút',
                    style: TextStyle(
                      color:
                          endTime!.difference(startTime!).inMinutes >
                              resource.maxDurationMinutes
                          ? Colors.red
                          : Colors.green,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isEmpty ||
                    startTime == null ||
                    endTime == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Vui lòng điền đầy đủ thông tin'),
                    ),
                  );
                  return;
                }
                if (endTime!.isBefore(startTime!)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Thời gian kết thúc phải sau thời gian bắt đầu',
                      ),
                    ),
                  );
                  return;
                }
                if (endTime!.difference(startTime!).inMinutes >
                    resource.maxDurationMinutes) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Thời lượng tối đa là ${resource.maxDurationMinutes} phút',
                      ),
                    ),
                  );
                  return;
                }
                context.read<SharedResourceBloc>().add(
                  CreateBooking(
                    resourceId: resource.id,
                    title: titleController.text,
                    startTime: startTime!,
                    endTime: endTime!,
                  ),
                );
                Navigator.pop(context);
              },
              child: const Text('Đặt lịch'),
            ),
          ],
        ),
      ),
    );
  }
}
