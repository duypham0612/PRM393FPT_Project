import 'package:flutter/material.dart'; // ĐÂY LÀ DÒNG QUAN TRỌNG NHẤT ĐỂ XÓA HẾT LỖI ĐỎ
import '../dashboard/home_screen.dart'; // Import màn hình chính
import '../../core/database/database_helper.dart'; // 🟢 Import DatabaseHelper
import 'register_screen.dart'; // Import màn hình đăng ký

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  // 🟢 Đổi tên controller cho khớp với nghiệp vụ SQLite
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  // 🟢 Chuyển hàm thành async để xử lý Database
  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final username = _usernameController.text.trim();
      final password = _passwordController.text.trim();

      // 🟢 GỌI DATABASE THẬT ĐỂ XÁC THỰC
      final user = await DatabaseHelper.instance.loginUser(username, password);

      if (mounted) {
        setState(() => _isLoading = false);

        if (user != null) {
          // ✅ ĐĂNG NHẬP THÀNH CÔNG -> Chuyển màn hình và TRUYỀN USER_ID THẬT
          Navigator.pushReplacement(
            context,
            // 🔴 LƯU Ý: Bạn cần sửa HomeScreen để nhận tham số userId này
            MaterialPageRoute(builder: (_) => HomeScreen(userId: user['id'])),
          );
        } else {
          // ❌ ĐĂNG NHẬP THẤT BẠI -> Hiện thông báo lỗi
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tài khoản hoặc mật khẩu không chính xác!'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.orange[50], // Tạo lớp nền màu cam ấm áp cho toàn màn hình Web
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Container(
              // Giới hạn chiều ngang form tối đa 450px để giao diện không bị bè rộng thô cứng
              constraints: const BoxConstraints(maxWidth: 450),
              padding: const EdgeInsets.all(32.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(
                  24,
                ), // Bo tròn góc form cực kỳ hiện đại
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min, // Thu gọn form vừa vặn theo chiều dọc
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Thêm icon trang trí phía trên tiêu đề
                    const Center(
                      child: Icon(Icons.layers, size: 55, color: Colors.orange),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const Text(
                      'Sign in to continue your journey',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 35),

                    // 🟢 Ô NHẬP TÀI KHOẢN (ĐÃ DỌN SẠCH ĐOẠN DÁN THỪA)
                    TextFormField(
                      controller: _usernameController,
                      decoration: const InputDecoration(
                        labelText: 'Username (Tên đăng nhập)',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Vui lòng nhập tên đăng nhập';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Ô nhập mật khẩu
                    TextFormField(
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng nhập mật khẩu';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 30),

                    // Nút Đăng nhập chính
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Sign In'),
                    ),
                    const SizedBox(height: 12),

                    // Nút Vào xem thử dành cho thầy giáo phản biện
                    OutlinedButton(
                      onPressed: () {
                        // 🟢 TRUYỀN ID KHÁCH ĐỂ ĐẢM BẢO KHÔNG BỊ CRASH DO THIẾU THAM SỐ USERID
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const HomeScreen(userId: 'guest_user'),
                          ),
                        );
                      },
                      child: const Text('Continue as Guest'),
                    ),
                    const SizedBox(height: 24),

                    // Nút đăng ký tài khoản
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account? "),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Sign Up',
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
