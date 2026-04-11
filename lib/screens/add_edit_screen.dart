import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'dart:io' show File;
import '../models/diary_entry.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class AddEditScreen extends StatefulWidget {
  final DiaryEntry? entry;
  const AddEditScreen({super.key, this.entry});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String? _imageData;
  bool _reminder = false;
  String _reminderType = 'notification';
  String _reminderInterval = '1_year';
  final _db = DatabaseService();
  final _notif = NotificationService();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.entry != null) {
      final e = widget.entry!;
      _titleCtrl.text = e.title;
      _contentCtrl.text = e.content ?? '';
      _selectedDate = e.date;
      _imageData = e.imagePath;
      _reminder = e.reminder;
      _reminderType = e.reminderType ?? 'notification';
      _reminderInterval = e.reminderInterval ?? '1_year';
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF6B4C3B)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Chụp ảnh'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Chọn từ thư viện'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    
    // Nén ảnh nhỏ hơn (quality: 25) để load Web nhanh hơn
    final img = await picker.pickImage(
      source: source, 
      maxWidth: 800, 
      maxHeight: 800, 
      imageQuality: 25
    );
    
    if (img != null) {
      if (kIsWeb) {
        final bytes = await img.readAsBytes();
        setState(() => _imageData = base64Encode(bytes));
      } else {
        setState(() => _imageData = img.path);
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _loading = true);

    try {
      final entry = DiaryEntry(
        id: widget.entry?.id,
        title: _titleCtrl.text.trim(),
        date: _selectedDate,
        imagePath: _imageData,
        content: _contentCtrl.text.trim(),
        reminder: _reminder,
        reminderType: _reminder ? _reminderType : null,
        reminderInterval: _reminder ? _reminderInterval : null,
        createdAt: widget.entry?.createdAt,
      );

      if (widget.entry == null) {
        final id = await _db.insertEntry(entry);
        if (_reminder) {
          await _notif.scheduleReminder(entry.copyWith(id: id));
        }
      } else {
        await _db.updateEntry(entry);
        if (_reminder) {
          await _notif.scheduleReminder(entry);
        } else if (entry.id != null) {
          await _notif.cancelReminder(entry.id!);
        }
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      // Nếu có lỗi, hiện thông báo và dừng xoay
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.entry != null;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F0EB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6B4C3B),
        foregroundColor: Colors.white,
        title: Text(isEdit ? 'Chỉnh sửa nhật ký' : 'Thêm nhật ký mới'),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildCard(
                    child: TextFormField(
                      controller: _titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Tiêu đề *',
                        prefixIcon: Icon(Icons.title, color: Color(0xFF6B4C3B)),
                        border: InputBorder.none,
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Vui lòng nhập tiêu đề'
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: ListTile(
                      leading: const Icon(Icons.calendar_today,
                          color: Color(0xFF6B4C3B)),
                      title: const Text('Thời gian'),
                      subtitle: Text(
                        DateFormat('dd/MM/yyyy').format(_selectedDate),
                        style: const TextStyle(
                            color: Color(0xFF6B4C3B),
                            fontWeight: FontWeight.bold),
                      ),
                      onTap: _pickDate,
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          leading:
                              const Icon(Icons.image, color: Color(0xFF6B4C3B)),
                          title: const Text('Hình ảnh'),
                          subtitle: Text(_imageData != null
                              ? 'Đã chọn ảnh'
                              : 'Chưa có ảnh'),
                          onTap: _pickImage,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_imageData != null)
                                IconButton(
                                  icon:
                                      const Icon(Icons.close, color: Colors.red),
                                  onPressed: () =>
                                      setState(() => _imageData = null),
                                ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                        if (_imageData != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: kIsWeb
                                  ? Image.memory(base64Decode(_imageData!),
                                      height: 180,
                                      width: double.infinity,
                                      fit: BoxFit.cover)
                                  : File(_imageData!).existsSync()
                                      ? Image.file(File(_imageData!),
                                          height: 180,
                                          width: double.infinity,
                                          fit: BoxFit.cover)
                                      : const SizedBox(),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: TextFormField(
                      controller: _contentCtrl,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Ghi lại kỷ niệm...',
                        prefixIcon:
                            Icon(Icons.edit_note, color: Color(0xFF6B4C3B)),
                        border: InputBorder.none,
                        alignLabelWithHint: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: const Icon(Icons.notifications,
                              color: Color(0xFF6B4C3B)),
                          title: const Text('Nhắc lại sau này'),
                          value: _reminder,
                          activeColor: const Color(0xFF6B4C3B),
                          onChanged: (v) => setState(() => _reminder = v),
                        ),
                        if (_reminder) ...[
                          const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Nhắc sau bao lâu:',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 13)),
                                const SizedBox(height: 8),
                                _buildIntervalSelector(),
                                const SizedBox(height: 16),
                                const Text('Cách nhắc:',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 13)),
                                const SizedBox(height: 8),
                                _buildTypeSelector(),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _loading ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B4C3B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Ghi lại nhật ký',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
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

  Widget _buildIntervalSelector() {
    final options = [
      ('3_months', '3 tháng sau'),
      ('1_year', '1 năm sau'),
      ('10_years', '10 năm'),
    ];
    return Wrap(
      spacing: 8,
      children: options.map((opt) {
        final selected = _reminderInterval == opt.$1;
        return ChoiceChip(
          label: Text(opt.$2),
          selected: selected,
          selectedColor: const Color(0xFF6B4C3B),
          labelStyle: TextStyle(
              color: selected ? Colors.white : Colors.black87, fontSize: 12),
          onSelected: (_) => setState(() => _reminderInterval = opt.$1),
        );
      }).toList(),
    );
  }

  Widget _buildTypeSelector() {
    final options = [
      ('bell', Icons.notifications_active, 'Chuông'),
      ('email', Icons.email, 'Email'),
      ('notification', Icons.message, 'Thông báo'),
    ];
    return Row(
      children: options.map((opt) {
        final selected = _reminderType == opt.$1;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _reminderType = opt.$1),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF6B4C3B)
                    : const Color(0xFFF5F0EB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: selected
                        ? const Color(0xFF6B4C3B)
                        : Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  Icon(opt.$2,
                      color: selected ? Colors.white : Colors.grey, size: 20),
                  const SizedBox(height: 4),
                  Text(opt.$3,
                      style: TextStyle(
                          color: selected ? Colors.white : Colors.grey,
                          fontSize: 11)),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
