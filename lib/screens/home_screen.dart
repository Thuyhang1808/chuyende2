import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/intl.dart';
import 'dart:convert';
import 'dart:io' show File;
import '../models/diary_entry.dart';
import '../services/database_service.dart';
import 'add_edit_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseService();
  List<DiaryEntry> _entries = [];
  List<DiaryEntry> _filtered = [];
  final _searchCtrl = TextEditingController();
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await _db.getAllEntries();
    setState(() {
      _entries = data;
      _filtered = data;
    });
  }

  void _search(String q) async {
    if (q.isEmpty) {
      setState(() => _filtered = _entries);
      return;
    }
    final result = await _db.searchEntries(q);
    setState(() => _filtered = result);
  }

  Future<void> _delete(DiaryEntry entry) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xoá nhật ký'),
        content: Text('Bạn có chắc muốn xoá "${entry.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Huỷ')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Xoá', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true && entry.id != null) {
      await _db.deleteEntry(entry.id!);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F0EB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6B4C3B),
        foregroundColor: Colors.white,
        title: _searching
            ? TextField(
                controller: _searchCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Tìm kiếm...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                autofocus: true,
                onChanged: _search,
              )
            : const Text('📔 Nhật Ký Của Tôi',
                style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _searching = !_searching;
                if (!_searching) {
                  _searchCtrl.clear();
                  _filtered = _entries;
                }
              });
            },
          ),
        ],
      ),
      body: _filtered.isEmpty
          ? _buildEmpty()
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _filtered.length,
              itemBuilder: (ctx, i) => _buildCard(_filtered[i]),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6B4C3B),
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditScreen()),
          );
          _load();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📖', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            _searching ? 'Không tìm thấy kết quả' : 'Chưa có nhật ký nào',
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
          if (!_searching) ...[
            const SizedBox(height: 8),
            const Text('Nhấn + để thêm kỷ niệm đầu tiên!',
                style: TextStyle(color: Colors.grey)),
          ]
        ],
      ),
    );
  }

  Widget _buildCard(DiaryEntry entry) {
    final dateStr = DateFormat('dd/MM/yyyy').format(entry.date);
    return Dismissible(
      key: Key(entry.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        await _delete(entry);
        return false;
      },
      child: GestureDetector(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DetailScreen(entry: entry)),
          );
          _load();
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2))
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16)),
                child: entry.imagePath != null
                    ? (kIsWeb
                        ? Image.memory(base64Decode(entry.imagePath!),
                            width: 90, height: 90, fit: BoxFit.cover)
                        : File(entry.imagePath!).existsSync()
                            ? Image.file(File(entry.imagePath!),
                                width: 90, height: 90, fit: BoxFit.cover)
                            : _buildPlaceholder())
                    : _buildPlaceholder(),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(entry.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 15),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ),
                          if (entry.reminder)
                            const Icon(Icons.notifications_active,
                                size: 14, color: Color(0xFF6B4C3B)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(dateStr,
                          style: const TextStyle(
                              color: Color(0xFF6B4C3B), fontSize: 12)),
                      if (entry.content != null &&
                          entry.content!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(entry.content!,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 13),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 12),
                child: Icon(Icons.chevron_right, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 90,
      height: 90,
      color: const Color(0xFFF0E6DE),
      child: const Center(
        child: Text('📔', style: TextStyle(fontSize: 32)),
      ),
    );
  }
}
