import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Đảm bảo đã add thư viện này vào pubspec.yaml
import 'ai_suggestion_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({Key? key}) : super(key: key);

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _isFlashOn = false;
  final ImagePicker _picker = ImagePicker();

  // Hàm xử lý chọn ảnh từ thư viện an toàn trên Web và Mobile
  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (image != null && mounted) {
        // Chuyển sang màn hình AI và truyền kèm theo tên file ảnh chọn được
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AiSuggestionScreen(imageName: image.name),
          ),
        );
      }
    } catch (e) {
      debugPrint("Lỗi chọn ảnh: \$e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('AI Scan / Upload', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(_isFlashOn ? Icons.flash_on : Icons.flash_off, color: Colors.white),
            onPressed: () {
              setState(() {
                _isFlashOn = !_isFlashOn;
              });
            },
          )
        ],
      ),
      body: Column(
        children: [
          // 1. Camera Viewfinder Area
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(color: Colors.grey[900]),
                Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.orange, width: 3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      'Place Origami Object inside',
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Action Tray Controls Bar
          Container(
            color: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Nút chọn ảnh từ Thư viện máy (ĐÃ ĐƯỢC SỬA)
                IconButton(
                  icon: const Icon(Icons.photo_library, color: Colors.white, size: 28),
                  onPressed: _pickImageFromGallery,
                ),

                // Nút Chụp giả lập (Truyền một tên file ngẫu nhiên để test nhanh)
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AiSuggestionScreen(imageName: 'captured_shuriken.png'),
                      ),
                    );
                  },
                  child: Container(
                    height: 72,
                    width: 72,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Container(
                        height: 60,
                        width: 60,
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),

                IconButton(
                  icon: const Icon(Icons.info_outline, color: Colors.white, size: 28),
                  onPressed: () {},
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}