import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/intl.dart';
import 'dart:convert';
import 'dart:io' show File;
import '../models/diary_entry.dart';
import '../services/database_service.dart';
import 'add_edit_screen.dart';

class DetailScreen extends StatelessWidget {
  final DiaryEntry entry;
  const DetailScreen({super.key, required this.entry});

  String _intervalLabel(String? interval) {
    switch (interval) {
      case '3_months':
        return '3 tháng';
      case '1_year':
        return '1 năm';
      case '10_years':
        return '10 năm';
      default:
        return '';
    }
  }

  String _typeLabel(String? type) {
    switch (type) {
      case 'bell':
        return 'Chuông điện thoại';
      case 'email':
        return 'Email';
      case 'notification':
        return 'Thông báo';
      default:
        return '';
    }
  }

  IconData _typeIcon(String? type) {
    switch (type) {
      case 'bell':
        return Icons.notifications_active;
      case 'email':
        return Icons.email;
      default:
        return Icons.message;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd/MM/yyyy').format(entry.date);
    final createdStr =
        DateFormat('dd/MM/yyyy HH:mm').format(entry.createdAt);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F0EB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6B4C3B),
        foregroundColor: Colors.white,
        title: const Text('Chi tiết nhật ký'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => AddEditScreen(entry: entry)),
              );
              if (context.mounted) Navigator.pop(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Xoá nhật ký'),
                  content: Text('Xoá "${entry.title}"?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Huỷ')),
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Xoá',
                            style: TextStyle(color: Colors.red))),
                  ],
                ),
              );
              if (confirm == true && entry.id != null) {
                await DatabaseService().deleteEntry(entry.id!);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Image
          if (entry.imagePath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: kIsWeb
                  ? Image.memory(base64Decode(entry.imagePath!),
                      height: 220, width: double.infinity, fit: BoxFit.cover)
                  : File(entry.imagePath!).existsSync()
                      ? Image.file(File(entry.imagePath!),
                          height: 220,
                          width: double.infinity,
                          fit: BoxFit.cover)
                      : const SizedBox(),
            ),

          const SizedBox(height: 16),

          // Title card
          _card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.title,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          size: 14, color: Color(0xFF6B4C3B)),
                      const SizedBox(width: 6),
                      Text(dateStr,
                          style: const TextStyle(
                              color: Color(0xFF6B4C3B),
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Content
          if (entry.content != null && entry.content!.isNotEmpty)
            _card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.edit_note, color: Color(0xFF6B4C3B)),
                        SizedBox(width: 8),
                        Text('Nội dung',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(entry.content!,
                        style: const TextStyle(
                            fontSize: 15, height: 1.6, color: Colors.black87)),
                  ],
                ),
              ),
            ),

          if (entry.content != null && entry.content!.isNotEmpty)
            const SizedBox(height: 12),

          // Reminder info
          if (entry.reminder)
            _card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.notifications_active,
                            color: Color(0xFF6B4C3B)),
                        SizedBox(width: 8),
                        Text('Nhắc nhở',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _infoRow(
                        Icons.timer,
                        'Nhắc sau',
                        _intervalLabel(entry.reminderInterval)),
                    const SizedBox(height: 8),
                    _infoRow(_typeIcon(entry.reminderType), 'Hình thức',
                        _typeLabel(entry.reminderType)),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 12),

          // Meta
          _card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _infoRow(
                  Icons.access_time, 'Đã ghi lúc', createdStr),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: child,
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF6B4C3B)),
        const SizedBox(width: 8),
        Text('$label: ',
            style: const TextStyle(color: Colors.grey, fontSize: 13)),
        Expanded(
          child: Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w500, fontSize: 13)),
        ),
      ],
    );
  }
}
