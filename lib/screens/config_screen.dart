import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConfigScreen extends StatefulWidget {
  const ConfigScreen({super.key});

  @override
  State<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends State<ConfigScreen> {
  // Các giá trị cấu hình
  bool _amThanh = false;
  int _diemCaoNhat = 3500;
  bool _tuDongLuu = false;
  double _volume = 0.3;

  bool _loading = true;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  // Đọc cấu hình đã lưu
  Future<void> _loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _amThanh = prefs.getBool('am_thanh') ?? false;
      _diemCaoNhat = prefs.getInt('diem_cao_nhat') ?? 3500;
      _tuDongLuu = prefs.getBool('tu_dong_luu') ?? false;
      _volume = prefs.getDouble('volume') ?? 0.3;
      _loading = false;
    });
  }

  // Lưu cấu hình
  Future<void> _saveConfig() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('am_thanh', _amThanh);
    await prefs.setInt('diem_cao_nhat', _diemCaoNhat);
    await prefs.setBool('tu_dong_luu', _tuDongLuu);
    await prefs.setDouble('volume', _volume)r

    setState(() => _saved = true);

    // Hiện thông báo lưu thành công
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Đã lưu cấu hình thành công!'),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // Đặt lại mặc định
  Future<void> _resetDefault() async {
    setState(() {
      _amThanh = false;
      _diemCaoNhat = 3500;
      _tuDongLuu = false;
      _volume = 0.3;
      _saved = false;
    });
    await _saveConfig();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF5B8DEF),
        foregroundColor: Colors.white,
        title: const Text(
          'Cấu hình game đố vui',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Đặt lại mặc định',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Đặt lại mặc định'),
                  content: const Text(
                      'Bạn có muốn đặt lại tất cả cấu hình về mặc định không?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Huỷ')),
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Đặt lại')),
                  ],
                ),
              );
              if (confirm == true) _resetDefault();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF5B8DEF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: const Color(0xFF5B8DEF).withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.gamepad, color: Color(0xFF5B8DEF), size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Tuỳ chỉnh trải nghiệm chơi game của bạn',
                    style: TextStyle(
                        color: Color(0xFF5B8DEF), fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Âm thanh
          _buildCard(
            child: SwitchListTile(
              secondary: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _amThanh
                      ? const Color(0xFF5B8DEF).withOpacity(0.15)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _amThanh ? Icons.volume_up : Icons.volume_off,
                  color: _amThanh
                      ? const Color(0xFF5B8DEF)
                      : Colors.grey,
                  size: 22,
                ),
              ),
              title: const Text('Âm thanh',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                _amThanh ? 'Đang bật' : 'Đang tắt',
                style: TextStyle(
                    color: _amThanh ? Colors.green : Colors.grey,
                    fontSize: 12),
              ),
              value: _amThanh,
              activeColor: const Color(0xFF5B8DEF),
              onChanged: (v) => setState(() {
                _amThanh = v;
                _saved = false;
              }),
            ),
          ),
          const SizedBox(height: 12),

          // Điểm cao nhất
          _buildCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.emoji_events,
                        color: Colors.amber, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Điểm cao nhất',
                            style:
                            TextStyle(fontWeight: FontWeight.w600)),
                        Text('Kỷ lục hiện tại của bạn',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.amber.withOpacity(0.5)),
                    ),
                    child: Text(
                      '$_diemCaoNhat',
                      style: const TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Tự động lưu game
          _buildCard(
            child: SwitchListTile(
              secondary: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _tuDongLuu
                      ? Colors.green.withOpacity(0.15)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _tuDongLuu ? Icons.save : Icons.save_outlined,
                  color:
                  _tuDongLuu ? Colors.green : Colors.grey,
                  size: 22,
                ),
              ),
              title: const Text('Tự động lưu game',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                _tuDongLuu
                    ? 'Tự động lưu tiến trình'
                    : 'Không tự động lưu',
                style: TextStyle(
                    color: _tuDongLuu ? Colors.green : Colors.grey,
                    fontSize: 12),
              ),
              value: _tuDongLuu,
              activeColor: Colors.green,
              onChanged: (v) => setState(() {
                _tuDongLuu = v;
                _saved = false;
              }),
            ),
          ),
          const SizedBox(height: 12),

          // Volume (chỉ hiện khi bật âm thanh) - Đã chuyển xuống dưới Tự động lưu
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 300),
            crossFadeState: _amThanh
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Column(
              children: [
                _buildCard(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF5B8DEF)
                                    .withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.tune,
                                  color: Color(0xFF5B8DEF), size: 22),
                            ),
                            const SizedBox(width: 12),
                            const Text('Volume',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600)),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF5B8DEF)
                                    .withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${(_volume * 100).round()}%',
                                style: const TextStyle(
                                    color: Color(0xFF5B8DEF),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _volume,
                          min: 0,
                          max: 1,
                          divisions: 10,
                          activeColor: const Color(0xFF5B8DEF),
                          inactiveColor:
                          const Color(0xFF5B8DEF).withOpacity(0.2),
                          onChanged: (v) => setState(() {
                            _volume = v;
                            _saved = false;
                          }),
                        ),
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('0%',
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey)),
                            const Text('50%',
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey)),
                            const Text('100%',
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
            secondChild: const SizedBox.shrink(),
          ),
          const SizedBox(height: 32),

          // Nút lưu
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _saveConfig,
              style: ElevatedButton.styleFrom(
                backgroundColor: _saved
                    ? Colors.green
                    : const Color(0xFF5B8DEF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              icon: Icon(_saved ? Icons.check : Icons.save),
              label: Text(
                _saved ? 'Đã lưu' : 'Lưu cấu hình',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Thông tin lưu trữ
          Center(
            child: Text(
              'Cấu hình được lưu tự động trên thiết bị',
              style: TextStyle(
                  fontSize: 12, color: Colors.grey.shade500),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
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
}
