import 'package:flutter/material.dart';
import 'ai_suggestion_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({Key? key}) : super(key: key);

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _isFlashOn = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Nền đen giả lập camera viewport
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
          // 1. Camera Viewfinder Area + Alignment Mask
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Khung mô phỏng kính ngắm phần cứng
                Container(color: Colors.grey[900]),

                // Khung căn chỉnh vật thể (Frame Alignment Mask)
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
                // Nút chọn ảnh từ Thư viện máy (Pick Gallery Button)
                IconButton(
                  icon: const Icon(Icons.photo_library, color: Colors.white, size: 28),
                  onPressed: () {
                    // Chuyển tiếp payload sang màn gợi ý AI
                    Navigator.push(context, MaterialPageRoute(builder: (_) => AiSuggestionScreen()));
                  },
                ),

                // Nút Chụp chính (Capture Shutter Action Button)
                GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => AiSuggestionScreen()));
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

                // Nút trợ giúp/Thông tin thêm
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