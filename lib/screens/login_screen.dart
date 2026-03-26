import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'forgot_password_screen.dart'; 
import 'katinat_home_screen.dart'; // <--- ĐÃ THÊM IMPORT TRANG CHỦ
import 'katinat_order_screen.dart'; // <--- THÊM IMPORT TRANG ĐẶT NƯỚC
import 'qr_screen.dart'; // <--- THÊM IMPORT TRANG QR
import 'store_list_screen.dart'; // <--- THÊM IMPORT TRANG CỬA HÀNG

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // --- 1. KHAI BÁO BIẾN ---
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController(); 
  final _phoneController = TextEditingController(); 

  bool _isLoading = false;
  bool _isRegisterMode = false; 
  bool _obscurePassword = true; 

  final Color katinatDark = const Color(0xFF1A3C40);
  final Color katinatBeige = const Color(0xFFE0CDB6);
  final Color katinatTextGray = const Color(0xFF666666);

  final List<Map<String, dynamic>> _menuItems = [
    {'icon': Icons.home, 'label': 'Trang chủ'},
    {'icon': Icons.local_drink, 'label': 'Đặt nước'},
    {'icon': Icons.qr_code_scanner, 'label': 'QR Code'},
    {'icon': Icons.store, 'label': 'Cửa hàng'},
    {'icon': Icons.person, 'label': 'Tài khoản'},
    {'icon': Icons.help_outline, 'label': 'Hỗ trợ'},
    {'icon': Icons.confirmation_number_outlined, 'label': 'Ưu đãi'},
    {'icon': Icons.star_border, 'label': 'Membership'},
    {'icon': Icons.share, 'label': 'Giới thiệu'},
    {'icon': Icons.settings_outlined, 'label': 'Cài đặt'},
  ];

  // --- LOGIC ĐIỀU HƯỚNG MENU ---
  void _handleMenuPress(String label) {
    if (label == 'Trang chủ') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const KatinatHomeScreen()),
        (Route<dynamic> route) => false,
      );
      return;
    }

    if (label == 'Đặt nước') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const KatinatOrderScreen()),
      );
      return;
    }

    if (label == 'QR Code') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const QRScreen()),
      );
      return;
    }

    if (label == 'Cửa hàng') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const StoreListScreen()),
      );
      return;
    }

    if (label == 'Tài khoản') {
      // Already on login screen, do nothing
      return;
    }

    // Default: Show placeholder for other menu items
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Màn hình $label đang được phát triển")),
    );
  }

  // --- 2. LOGIC XỬ LÝ AUTH ---
  Future<void> _handleAuth() async {
    FocusScope.of(context).unfocus(); 

    // Validate cơ bản
    if (_emailController.text.trim().isEmpty || _passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Vui lòng điền email và mật khẩu")));
      return;
    }

    if (_isRegisterMode) {
      if (_nameController.text.trim().isEmpty || _phoneController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Vui lòng điền Họ tên và Số điện thoại")));
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      if (_isRegisterMode) {
        // --- XỬ LÝ ĐĂNG KÝ ---
        // 1. Tạo tài khoản Authentication
        UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        // 2. Cập nhật tên hiển thị
        await userCredential.user?.updateDisplayName(_nameController.text.trim());

        // 3. LƯU SỐ ĐIỆN THOẠI VÀO FIRESTORE 
        await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _phoneController.text.trim(), 
          'points': 0, 
          'created_at': FieldValue.serverTimestamp(),
        });
        
        // 4. Đăng ký xong thì Đăng xuất ngay để người dùng tự đăng nhập lại
        await FirebaseAuth.instance.signOut();

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Đăng ký thành công! Vui lòng đăng nhập."), backgroundColor: Colors.green)
        );

        // Chuyển về chế độ đăng nhập và xóa form mật khẩu
        setState(() {
          _isRegisterMode = false;
          _passwordController.clear();
        });
        
      } else {
        // --- XỬ LÝ ĐĂNG NHẬP ---
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        
        if (!mounted) return;
        
        // --- ĐÃ SỬA: Đẩy thẳng về Trang Chủ và xóa lịch sử để tránh màn hình đen ---
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const KatinatHomeScreen()),
          (Route<dynamic> route) => false,
        );
      }

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String message = "Lỗi xác thực";
      // Xử lý các lỗi thường gặp
      if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
        message = "Sai email hoặc mật khẩu";
      } else if (e.code == 'email-already-in-use') {
        message = "Email này đã được đăng ký rồi";
      } else if (e.code == 'invalid-email') {
        message = "Email không đúng định dạng";
      } else if (e.code == 'weak-password') {
        message = "Mật khẩu quá yếu (cần 6 ký tự trở lên)";
      }
      
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: ${e.toString()}")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- 3. UI GIAO DIỆN ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    // Header
                    Row(
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(20)),
                          alignment: Alignment.center,
                          child: const Text("KA", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 12),
                        Text("Hello Katies", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: katinatDark)),
                      ],
                    ),
                    const SizedBox(height: 30),

                    Center(
                      child: Text(
                        _isRegisterMode ? "Đăng ký" : "Đăng nhập",
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: katinatDark),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // --- FORM NHẬP LIỆU ---
                    
                    // 1. HỌ TÊN (Chỉ hiện khi Đăng ký)
                    if (_isRegisterMode) ...[
                      Text("Họ và tên", style: TextStyle(color: katinatTextGray, fontSize: 14)),
                      const SizedBox(height: 8),
                      _buildTextField(controller: _nameController, hint: "Nhập họ tên của bạn"),
                      const SizedBox(height: 16),
                      
                      // 2. SỐ ĐIỆN THOẠI (Chỉ hiện khi Đăng ký)
                      Text("Số điện thoại", style: TextStyle(color: katinatTextGray, fontSize: 14)),
                      const SizedBox(height: 8),
                      _buildTextField(controller: _phoneController, hint: "Nhập số điện thoại", inputType: TextInputType.phone),
                      const SizedBox(height: 16),
                    ],

                    // 3. EMAIL
                    Text("Email", style: TextStyle(color: katinatTextGray, fontSize: 14)),
                    const SizedBox(height: 8),
                    _buildTextField(controller: _emailController, hint: "Nhập địa chỉ email", isEmail: true),
                    const SizedBox(height: 16),

                    // 4. MẬT KHẨU
                    Text("Mật khẩu", style: TextStyle(color: katinatTextGray, fontSize: 14)),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _passwordController, 
                      hint: "Nhập mật khẩu", 
                      isPassword: true,
                      isObscure: _obscurePassword,
                      onTogglePass: () => setState(() => _obscurePassword = !_obscurePassword)
                    ),

                    // Quên mật khẩu
                    if (!_isRegisterMode)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ForgotPasswordScreen())),
                          child: const Text("Quên mật khẩu?", style: TextStyle(color: Color(0xFFC5A880))),
                        ),
                      ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity, height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: katinatBeige, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
                        onPressed: _isLoading ? null : _handleAuth,
                        child: _isLoading 
                          ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: katinatDark))
                          : Text(_isRegisterMode ? "Đăng ký" : "Đăng nhập", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Chuyển đổi tab
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_isRegisterMode ? "Bạn đã có tài khoản? " : "Bạn chưa có tài khoản? ", style: TextStyle(color: katinatTextGray)),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isRegisterMode = !_isRegisterMode;
                              // Xóa form để nhập mới
                              _emailController.clear();
                              _passwordController.clear();
                              _nameController.clear();
                              _phoneController.clear();
                            });
                          },
                          child: Text(
                            _isRegisterMode ? "Đăng nhập" : "Đăng ký",
                            style: TextStyle(color: katinatDark, fontWeight: FontWeight.bold),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 100), // Extra space for the menu sheet
                  ],
                ),
              ),
            ),
          ),

          // --- MENU SHEET (Synchronized with other screens) ---
          DraggableScrollableSheet(
            initialChildSize: 0.13, minChildSize: 0.13, maxChildSize: 0.45,
            builder: (BuildContext context, ScrollController scrollController) {
              return Container(
                decoration: BoxDecoration(color: katinatDark, borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10, offset: const Offset(0, -2))]),
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white54, borderRadius: BorderRadius.circular(10))),
                      const SizedBox(height: 5),
                      const Text("MENU", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                      const SizedBox(height: 15),
                      GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16), shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, childAspectRatio: 0.85, mainAxisSpacing: 15, crossAxisSpacing: 10),
                        itemCount: _menuItems.length,
                        itemBuilder: (context, index) {
                          bool isActive = _menuItems[index]['label'] == 'Tài khoản';
                          Color itemColor = isActive ? katinatBeige : Colors.white; 
                          
                          return InkWell(
                            onTap: () => _handleMenuPress(_menuItems[index]['label']),
                            child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(_menuItems[index]['icon'], color: itemColor, size: 26), const SizedBox(height: 6), Text(_menuItems[index]['label'], textAlign: TextAlign.center, maxLines: 2, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: itemColor))]),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller, 
    required String hint, 
    bool isPassword = false, 
    bool isEmail = false,
    bool isObscure = false,
    TextInputType? inputType,
    VoidCallback? onTogglePass
  }) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      keyboardType: inputType ?? (isEmail ? TextInputType.emailAddress : TextInputType.text),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.grey)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF1A3C40), width: 1.5)),
        suffixIcon: isPassword 
          ? IconButton(icon: Icon(isObscure ? Icons.visibility_off : Icons.visibility, color: Colors.grey), onPressed: onTogglePass)
          : null,
      ),
    );
  }
}