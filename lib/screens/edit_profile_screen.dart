import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // Dùng để format ngày tháng

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final Color katinatDark = const Color(0xFF1A3C40);
  final Color katinatGold = const Color(0xFFB09777);
  final Color bgGrey = const Color(0xFFF7F7F9); // Màu nền sang trọng hơn

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _occupationController = TextEditingController();

  String? _selectedGender;
  String? _selectedCity;
  bool _isLoading = false;

  final List<String> _genders = ['Nam', 'Nữ', 'Khác'];
  final List<String> _cities = [
    'Hồ Chí Minh',
    'Hà Nội',
    'Đà Nẵng',
    'Cần Thơ',
    'Hải Phòng',
    'Đồng Nai',
    'Bình Dương',
    'Khác'
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentData();
  }

  // --- LẤY DỮ LIỆU TỪ FIREBASE ---
  Future<void> _loadCurrentData() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _nameController.text = user.displayName ?? '';

      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        setState(() {
          _phoneController.text = data['phone'] ?? '';
          _dobController.text = data['dob'] ?? '';
          _occupationController.text = data['occupation'] ?? '';
          
          if (_genders.contains(data['gender'])) {
            _selectedGender = data['gender'];
          }
          if (_cities.contains(data['city'])) {
            _selectedCity = data['city'];
          }
        });
      }
    }
  }

  // --- LƯU DỮ LIỆU LÊN FIREBASE ---
  Future<void> _updateProfile() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập họ và tên!')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Cập nhật Firebase Auth
        await user.updateDisplayName(_nameController.text.trim());
        await user.reload();

        // Cập nhật Firestore
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'gender': _selectedGender,
          'dob': _dobController.text.trim(),
          'city': _selectedCity,
          'occupation': _occupationController.text.trim(),
        }, SetOptions(merge: true));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Cập nhật thông tin thành công!'),
                backgroundColor: Colors.green),
          );
          Navigator.pop(context, true); // Đóng trang và báo reload
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- BỘ CHỌN NGÀY SINH (SANG TRỌNG) ---
  Future<void> _selectDate(BuildContext context) async {
    DateTime initialDate = DateTime(2000, 1, 1);
    if (_dobController.text.isNotEmpty) {
      try {
        initialDate = DateFormat('dd/MM/yyyy').parse(_dobController.text);
      } catch (e) {
        // Nếu parse lỗi thì dùng ngày mặc định
      }
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: katinatDark, // Màu header của Calendar
              onPrimary: Colors.white, // Chữ trên header
              onSurface: Colors.black, // Chữ ngày tháng
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: katinatDark), // Màu nút OK/Cancel
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGrey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: katinatDark, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Hồ sơ cá nhân",
          style: TextStyle(
              color: katinatDark, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- AVATAR GIẢ LẬP ---
                  Center(
                    child: Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: katinatGold, width: 2),
                          ),
                          child: const CircleAvatar(
                            radius: 45,
                            backgroundColor: Colors.white,
                            backgroundImage: NetworkImage(
                                "https://cdn-icons-png.flaticon.com/512/1077/1077114.png"),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: katinatDark,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                          ),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // --- FORM NHẬP LIỆU ---
                  _buildSectionTitle("Thông tin cơ bản"),
                  _buildPremiumTextField(
                    label: "Họ và Tên",
                    hint: "Ví dụ: Nguyễn Văn A",
                    icon: Icons.person_outline,
                    controller: _nameController,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildPremiumDropdown(
                          label: "Giới tính",
                          hint: "Chọn",
                          icon: Icons.wc_outlined,
                          value: _selectedGender,
                          items: _genders,
                          onChanged: (val) => setState(() => _selectedGender = val),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildPremiumTextField(
                          label: "Ngày sinh",
                          hint: "DD/MM/YYYY",
                          icon: Icons.calendar_today_outlined,
                          controller: _dobController,
                          readOnly: true, // Chặn gõ phím
                          onTap: () => _selectDate(context), // Mở lịch
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildPremiumTextField(
                    label: "Số điện thoại",
                    hint: "Nhập số điện thoại liên hệ",
                    icon: Icons.phone_iphone_outlined,
                    controller: _phoneController,
                    isNumber: true,
                  ),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle("Thông tin bổ sung"),
                  _buildPremiumDropdown(
                    label: "Tỉnh/Thành phố",
                    hint: "Chọn khu vực sinh sống",
                    icon: Icons.location_city_outlined,
                    value: _selectedCity,
                    items: _cities,
                    onChanged: (val) => setState(() => _selectedCity = val),
                  ),
                  const SizedBox(height: 16),
                  _buildPremiumTextField(
                    label: "Nghề nghiệp",
                    hint: "Ví dụ: Sinh viên, Nhân viên văn phòng...",
                    icon: Icons.work_outline,
                    controller: _occupationController,
                  ),
                ],
              ),
            ),
          ),

          // --- NÚT CẬP NHẬT (STICKY BOTTOM) ---
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                )
              ]
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: katinatDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 5,
                    shadowColor: katinatDark.withOpacity(0.5),
                  ),
                  onPressed: _isLoading ? null : _updateProfile,
                  child: _isLoading
                      ? const SizedBox(
                          height: 24, width: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text(
                          "LƯU THÔNG TIN",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: Colors.grey[500],
            letterSpacing: 1.2),
      ),
    );
  }

  // --- THIẾT KẾ TEXTFIELD SANG TRỌNG ---
  Widget _buildPremiumTextField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    bool isNumber = false,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: TextField(
            controller: controller,
            keyboardType: isNumber ? TextInputType.phone : TextInputType.text,
            readOnly: readOnly,
            onTap: onTap,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: katinatGold, size: 22),
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14, fontWeight: FontWeight.normal),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 18),
            ),
          ),
        ),
      ],
    );
  }

  // --- THIẾT KẾ DROPDOWN SANG TRỌNG ---
  Widget _buildPremiumDropdown({
    required String label,
    required String hint,
    required IconData icon,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: DropdownButtonFormField<String>(
            value: value,
            icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[400]),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: katinatGold, size: 22),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            ),
            hint: Text(hint, style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
            items: items.map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(item, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}