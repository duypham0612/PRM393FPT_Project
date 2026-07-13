import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../../core/database/database_helper.dart';

class UserRecordSection extends StatefulWidget {
  final String userId;
  final String modelId;

  const UserRecordSection({
    super.key,
    required this.userId,
    required this.modelId,
  });

  @override
  State<UserRecordSection> createState() => _UserRecordSectionState();
}

class _UserRecordSectionState extends State<UserRecordSection> {
  List<Map<String, dynamic>> _savedRecords = [];
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // 🔴 IN LOG KIỂM TRA THAM SỐ TRUYỀN VÀO NGAY KHI KHỞI TẠO
    debugPrint("🚀 [UI CHUCK-LOG] Màn hình cha vừa truyền vào: userId = '${widget.userId}' | modelId = '${widget.modelId}'");
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      // Kiểm tra dữ liệu đầu vào chặn lỗi rỗng ẩn
      if (widget.userId.isEmpty || widget.modelId.isEmpty) {
        debugPrint("⚠️ [UI WARNING] Không thể load nhật ký vì userId hoặc modelId bị RỖNG!");
        if (mounted) {
          setState(() => _isLoading = false);
        }
        return;
      }

      final records = await DatabaseHelper.instance.getUserRecords(widget.userId, widget.modelId);

      debugPrint("📊 [UI SUCCESS] Lấy dữ liệu thành công từ DB! Số lượng ảnh: ${records.length}");

      if (mounted) {
        setState(() {
          _savedRecords = records;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("❌ [UI CRITICAL ERROR] Lỗi tại hàm _loadRecords: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _takeProgressPhoto(ImageSource source) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (photo != null) {
        final Directory appDir = await getApplicationDocumentsDirectory();
        final String fileName = p.basename(photo.path);
        final String permanentPath = p.join(appDir.path, '${DateTime.now().millisecondsSinceEpoch}_$fileName');

        final File savedFile = await File(photo.path).copy(permanentPath);

        await DatabaseHelper.instance.insertUserRecord(
          widget.userId,
          widget.modelId,
          savedFile.path,
        );

        _loadRecords();

        if (!mounted) return;
        _showSnackBar('Đã lưu ảnh thành công!', Colors.green);
      }
    } catch (e) {
      debugPrint("❌ Lỗi chụp ảnh: $e");
    }
  }

  Future<void> _deleteRecord(int id) async {
    try {
      await DatabaseHelper.instance.deleteUserRecord(id);
      _loadRecords();
      _showSnackBar('Đã xóa ảnh.', Colors.blueGrey);
    } catch (e) {
      debugPrint("❌ Lỗi xóa ảnh: $e");
    }
  }

  void _showSnackBar(String message, Color backgroundColor) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Nhật ký gấp của tôi:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.camera_alt, color: Colors.orange),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  builder: (context) => SafeArea(
                    child: Wrap(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.photo_camera),
                          title: const Text('Chụp ảnh mới'),
                          onTap: () {
                            Navigator.pop(context);
                            _takeProgressPhoto(ImageSource.camera);
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.photo_library),
                          title: const Text('Chọn từ bộ sưu tập'),
                          onTap: () {
                            Navigator.pop(context);
                            _takeProgressPhoto(ImageSource.gallery);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Khối render UI động chống đứng màn hình
        _isLoading
            ? const SizedBox(
          height: 100,
          child: Center(child: CircularProgressIndicator(color: Colors.orange)),
        )
            : _savedRecords.isEmpty
            ? Container(
          height: 100,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Text(
              'Chưa có ảnh quá trình nào được lưu.',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        )
            : Container(
          height: 115,
          width: double.infinity,
          alignment: Alignment.centerLeft,
          child: ListView.builder(
            shrinkWrap: true,
            scrollDirection: Axis.horizontal,
            itemCount: _savedRecords.length,
            itemBuilder: (context, index) {
              final record = _savedRecords[index];
              final String? imgPath = record['image_path'];
              final int? recordId = record['id'] is int
                  ? record['id']
                  : int.tryParse(record['id']?.toString() ?? '');

              final bool fileExists = imgPath != null && File(imgPath).existsSync();

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    margin: const EdgeInsets.only(right: 16, top: 8),
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: fileExists
                          ? Image.file(
                        File(imgPath!),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image, color: Colors.grey),
                      )
                          : const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 8,
                    child: GestureDetector(
                      onTap: () {
                        if (recordId != null) {
                          _deleteRecord(recordId);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.red,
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
              );
            },
          ),
        ),
      ],
    );
  }
}
