import 'package:flutter/material.dart';

// --- CẤU HÌNH MÀU SẮC CHUẨN KATINAT ---
const Color katinatDark = Color(0xFF1A3C40);   // Xanh đậm
const Color katinatBeige = Color(0xFFB09777);  // Nâu be (Nút bấm)
const Color katinatTextGray = Color(0xFF666666);

// --- 1. MÀN HÌNH NHẬP SĐT / EMAIL ---
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _inputController = TextEditingController();
  // True = Nhập SĐT, False = Nhập Email
  bool _isPhoneMode = true;

  // Hàm hiện Dialog chọn phương thức (Giống hình Zalo)
  void _showMethodSelectionDialog() {
    String input = _inputController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Vui lòng nhập thông tin trước")));
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder( // Dùng StatefulBuilder để cập nhật UI trong Dialog
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header Dialog: Icon Zalo/Mail to đẹp
                    Container(
                      height: 80, width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Image.network(
                          _isPhoneMode 
                            ? "https://upload.wikimedia.org/wikipedia/commons/thumb/9/91/Icon_of_Zalo.svg/1200px-Icon_of_Zalo.svg.png" 
                            : "https://cdn-icons-png.flaticon.com/512/732/732200.png",
                          height: 50,
                          width: 50,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    const Text("Phương thức nhận mã xác thực", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: katinatDark)),
                    const SizedBox(height: 10),
                    
                    Text(
                      "Mã xác thực (OTP) sẽ được gửi qua ${_isPhoneMode ? 'tin nhắn Zalo' : 'Email'} của ${_isPhoneMode ? 'số điện thoại' : 'địa chỉ'}:",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(input, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: katinatDark)),
                    const SizedBox(height: 24),

                    // Nút 1: Xác nhận
                    SizedBox(
                      width: double.infinity, height: 45,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: katinatBeige, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                        onPressed: () {
                          Navigator.pop(context); // Đóng Dialog
                          // Chuyển sang màn OTP
                          Navigator.push(context, MaterialPageRoute(builder: (context) => OtpScreen(destination: input, isPhone: _isPhoneMode)));
                        },
                        child: const Text("Xác nhận", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Nút 2: Chọn phương thức khác (Đổi SĐT <-> Email)
                    SizedBox(
                      width: double.infinity, height: 45,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: katinatBeige.withOpacity(0.8), // Màu nhạt hơn chút
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () {
                          // Logic: Đóng dialog -> Đổi chế độ nhập liệu ở màn hình chính
                          Navigator.pop(context); 
                          setState(() {
                            _isPhoneMode = !_isPhoneMode;
                            _inputController.clear();
                          });
                        },
                        child: const Text("Chọn phương thức khác", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Ảnh nền (Chiếm 65% trên)
          Positioned(
            top: 0, left: 0, right: 0,
            height: MediaQuery.of(context).size.height * 0.65,
            child: Image.network(
              "https://static.vinwonders.com/production/katinat-saigon-kafe-1.jpg", 
              fit: BoxFit.cover,
            ),
          ),

          // 2. HEADER CUSTOM (Back + Chuông)
          Positioned(
            top: 50, left: 16, right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Nút Back (Mũi tên trắng)
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
                // Nút Chuông (Có chấm đỏ thông báo)
                Stack(
                  children: [
                    const Icon(Icons.notifications_outlined, color: Colors.white, size: 28),
                    Positioned(
                      right: 2, top: 2,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                        constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                        child: const Text('0', style: TextStyle(color: Colors.white, fontSize: 8), textAlign: TextAlign.center),
                      ),
                    )
                  ],
                )
              ],
            ),
          ),

          // 3. Khung nhập liệu (Chiếm 45% dưới - Màu xanh đậm)
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.45,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
              decoration: const BoxDecoration(
                color: katinatDark,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(child: Text("QUÊN MẬT KHẨU?", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))),
                  const SizedBox(height: 12),
                  
                  // Text mô tả
                  Text(
                    _isPhoneMode 
                      ? "Nhập số điện thoại bạn đã đăng ký tài khoản của Katinat.\nChúng tôi sẽ gửi tin nhắn mã xác thực để bạn đặt lại mật khẩu"
                      : "Nhập Email bạn đã đăng ký tài khoản.\nChúng tôi sẽ gửi mã xác thực qua Email để bạn đặt lại mật khẩu",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
                  ),
                  const SizedBox(height: 30),

                  Text(_isPhoneMode ? "Số điện thoại" : "Địa chỉ Email", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),

                  // Ô nhập liệu
                  TextField(
                    controller: _inputController,
                    keyboardType: _isPhoneMode ? TextInputType.phone : TextInputType.emailAddress,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: _isPhoneMode ? "" : "example@email.com",
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),

                  const Spacer(),

                  // Nút Gửi mã
                  SizedBox(
                    width: double.infinity, height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.2), // Màu trong suốt giống hình
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: _showMethodSelectionDialog,
                      child: const Text("Gửi mã xác nhận", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

// --- 2. MÀN HÌNH NHẬP OTP (Hình 4) ---
class OtpScreen extends StatefulWidget {
  final String destination;
  final bool isPhone;
  const OtpScreen({super.key, required this.destination, required this.isPhone});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _otpControllers = List.generate(6, (_) => TextEditingController());

  @override
  void initState() {
    super.initState();
    // Tự động hiện Popup "THÔNG BÁO" khi vừa vào màn hình (Giống hình 4)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showSuccessDialog();
    });
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // Bắt buộc bấm nút Đóng mới tắt
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(alignment: Alignment.topRight, child: GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.close, color: katinatDark))),
              const Text("THÔNG BÁO", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: katinatDark)),
              const SizedBox(height: 12),
              Text(
                "Mã OTP đã được gửi tới ${widget.isPhone ? 'số điện thoại' : 'Email'} của bạn\nVui lòng kiểm tra tin nhắn",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity, height: 45,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: katinatBeige, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("ĐÓNG", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: katinatDark),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Chuông thông báo (Màu đen vì nền trắng)
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.notifications_outlined, color: katinatDark, size: 28),
                Positioned(
                  right: 2, top: 12,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                    child: const Text('0', style: TextStyle(color: Colors.white, fontSize: 8), textAlign: TextAlign.center),
                  ),
                )
              ],
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 40),
            const Text("VUI LÒNG NHẬP MÃ XÁC THỰC", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: katinatDark)),
            const SizedBox(height: 8),
            Text(
              "Mã xác thực đã được gửi qua ${widget.isPhone ? 'SMS' : 'Email'}\n${widget.destination}",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, height: 1.5),
            ),
            const SizedBox(height: 40),

            // 6 ô nhập mã OTP
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (index) {
                return SizedBox(
                  width: 45, height: 50,
                  child: TextField(
                    controller: _otpControllers[index],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: katinatDark, width: 2)),
                    ),
                    onChanged: (value) {
                      if (value.isNotEmpty && index < 5) FocusScope.of(context).nextFocus();
                      if (value.isEmpty && index > 0) FocusScope.of(context).previousFocus();
                    },
                  ),
                );
              }),
            ),
            
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: katinatBeige, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                onPressed: () {
                  // Xử lý xác nhận OTP ở đây
                },
                child: const Text("Xác nhận", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}