import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:lottie/lottie.dart'; 

import 'login_screen.dart';
import 'profile_screen.dart';
import 'katinat_order_screen.dart'; 
import 'product_detail_screen.dart'; 
import 'qr_screen.dart'; 
import 'store_list_screen.dart'; 

class KatinatHomeScreen extends StatefulWidget {
  const KatinatHomeScreen({super.key});

  @override
  State<KatinatHomeScreen> createState() => _KatinatHomeScreenState();
}

class _KatinatHomeScreenState extends State<KatinatHomeScreen> {
  final Color katinatDark = const Color(0xFF1A3C40); 
  final Color katinatGold = const Color(0xFFB09777); 

  // --- DATA ---
  final List<String> _bannerImages = [
    "assets/images/uudai1.jpg", "assets/images/uudai2.jpg", "assets/images/uudai3.jpg", "assets/images/uudai4.jpg", "assets/images/uudai5.jpg"
  ];
  final List<String> _dealImages = [
    "assets/images/uudai1.jpg", "assets/images/uudai2.jpg", "assets/images/uudai3.jpg", "assets/images/uudai4.jpg", "assets/images/uudai5.jpg"
  ];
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

  // --- LOGIC ĐIỀU HƯỚNG ---
  void _handleMenuPress(String label) {
    if (label == 'Trang chủ') {
      // Đang ở trang chủ thì không làm gì hoặc reset về gốc
      Navigator.popUntil(context, (route) => route.isFirst); 
    } 
    else if (label == 'Cửa hàng') {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const StoreListScreen()));
    }
    else if (label == 'QR Code') {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const QRScreen()));
    } 
    else if (label == 'Đặt nước') {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const KatinatOrderScreen()));
    } 
    else if (label == 'Tài khoản') {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
      } else {
        _showLoginDialog();
      }
    } 
    else {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Tính năng $label đang cập nhật"), duration: const Duration(milliseconds: 800)));
    }
  }

  void _showLoginDialog() {
    showDialog(context: context, builder: (context) => AlertDialog(
      title: Text("ĐĂNG NHẬP", style: TextStyle(fontWeight: FontWeight.bold, color: katinatDark)),
      content: const Text("Bạn cần đăng nhập để thực hiện chức năng này"),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("HỦY")),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: katinatDark), onPressed: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen())); }, child: const Text("ĐĂNG NHẬP", style: TextStyle(color: Colors.white))),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, 
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 120),
              child: Column(
                children: [
                  _HeaderSection(katinatDark: katinatDark, katinatGold: katinatGold, banners: _bannerImages),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), child: _DeliveryOptions(katinatDark: katinatDark)), 
                  Text("Khung giờ áp dụng đặt hàng từ 7:00 - 21:30", style: TextStyle(color: katinatGold, fontWeight: FontWeight.bold, fontSize: 13)),
                  _BodyContent(katinatDark: katinatDark, dealImages: _dealImages),
                ],
              ),
            ),
          ),
          _BottomMenuSheet(katinatDark: katinatDark, katinatGold: katinatGold, menuItems: _menuItems, onMenuPress: _handleMenuPress),
        ],
      ),
    );
  }
}

// ================= CÁC WIDGET CON =================

class _HeaderSection extends StatelessWidget {
  final Color katinatDark, katinatGold;
  final List<String> banners;
  const _HeaderSection({required this.katinatDark, required this.katinatGold, required this.banners});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      ClipPath(clipper: KatinatArchClipper(), child: Container(height: 160, width: double.infinity, color: katinatDark, child: const SafeArea(bottom: false, child: Column(mainAxisAlignment: MainAxisAlignment.start, children: [SizedBox(height: 10), Text("KITANAT", style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 3)), Text("COFFEE & TEA HOUSE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white70, letterSpacing: 2))])))),
      Padding(padding: const EdgeInsets.fromLTRB(16, 5, 16, 16), child: Row(children: [
        const CircleAvatar(radius: 28, backgroundColor: Colors.grey, backgroundImage: NetworkImage("https://cdn-icons-png.flaticon.com/512/1077/1077114.png")),
        const SizedBox(width: 12),
        
        // --- CHỖ ĐÃ SỬA: LẮNG NGHE SỰ THAY ĐỔI TÊN MỌI LÚC MỌI NƠI ---
        Expanded(
          child: StreamBuilder<User?>(
            // QUAN TRỌNG: Dùng userChanges() thay vì authStateChanges()
            stream: FirebaseAuth.instance.userChanges(), 
            builder: (context, authSnapshot) {
              if (!authSnapshot.hasData || authSnapshot.data == null) {
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text("CHÀO BUỔI CHIỀU, BẠN MỚI!", style: TextStyle(fontSize: 13, color: katinatGold, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text("Khách", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: katinatDark)),
                ]);
              }

              User currentUser = authSnapshot.data!;

              // Kết hợp đọc trực tiếp từ Firestore để đảm bảo đồng bộ 100%
              return StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance.collection('users').doc(currentUser.uid).snapshots(),
                builder: (context, firestoreSnapshot) {
                  // Mặc định lấy tên từ Auth
                  String fullName = currentUser.displayName ?? "Khách";

                  // Nếu có dữ liệu mới trên Firestore thì ghi đè
                  if (firestoreSnapshot.hasData && firestoreSnapshot.data!.exists) {
                    var data = firestoreSnapshot.data!.data() as Map<String, dynamic>;
                    if (data['name'] != null && data['name'].toString().trim().isNotEmpty) {
                      fullName = data['name'];
                    }
                  }

                  // Tách lấy chữ cuối làm tên gọi (VD: Nguyễn Văn Hải -> HẢI)
                  List<String> nameParts = fullName.trim().split(' ');
                  String shortName = nameParts.isNotEmpty ? nameParts.last.toUpperCase() : "BẠN";

                  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text("CHÀO BUỔI CHIỀU, $shortName!", style: TextStyle(fontSize: 13, color: katinatGold, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(fullName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: katinatDark, overflow: TextOverflow.ellipsis)),
                  ]);
                }
              );
            }
          ),
        ),
        
        Row(children: [Icon(Icons.confirmation_number_outlined, size: 28, color: katinatDark), const SizedBox(width: 16), Icon(Icons.notifications_none, size: 30, color: katinatDark)])
      ])),
      
      StreamBuilder<User?>(stream: FirebaseAuth.instance.userChanges(), builder: (context, snapshot) {
        if (snapshot.hasData) return const SizedBox.shrink();
        return Padding(padding: const EdgeInsets.all(16), child: SizedBox(width: double.infinity, height: 45, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: katinatDark, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen())), child: const Text("ĐĂNG KÝ / ĐĂNG NHẬP", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)))));
      }),
      
      CarouselSlider(options: CarouselOptions(height: 180.0, autoPlay: true, enlargeCenterPage: true, viewportFraction: 1.0), items: banners.map((i) => SizedBox(width: MediaQuery.of(context).size.width, child: Image.asset(i, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Center(child: Icon(Icons.image, color: Colors.grey))))).toList()),
    ]);
  }
}

class _DeliveryOptions extends StatelessWidget {
  final Color katinatDark;
  const _DeliveryOptions({required this.katinatDark});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: _buildCard("Giao hàng", Lottie.network('https://assets2.lottiefiles.com/packages/lf20_6sxyjyjj.json', height: 80, errorBuilder: (_,__,___)=> Icon(Icons.delivery_dining, size: 50, color: Colors.orange)), () => Navigator.push(context, MaterialPageRoute(builder: (context) => const KatinatOrderScreen())))),
      const SizedBox(width: 16),
      Expanded(child: _buildCard("Lấy tận nơi", Image.network("https://cdn-icons-png.flaticon.com/512/609/609803.png", width: 50, height: 50), () => Navigator.push(context, MaterialPageRoute(builder: (context) => const StoreListScreen())))), // Link tới Store luôn
    ]);
  }
  Widget _buildCard(String title, Widget icon, VoidCallback onTap) {
    return GestureDetector(onTap: onTap, child: Container(height: 140, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))]), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [SizedBox(height: 80, child: Center(child: icon)), const SizedBox(height: 8), Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: katinatDark))])));
  }
}

class _BodyContent extends StatelessWidget {
  final Color katinatDark;
  final List<String> dealImages;
  const _BodyContent({required this.katinatDark, required this.dealImages});
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Column(children: [
      _header("ƯU ĐÃI CHO BẠN"), const SizedBox(height: 12),
      SizedBox(height: 160, child: ListView.separated(padding: const EdgeInsets.symmetric(horizontal: 16), scrollDirection: Axis.horizontal, itemCount: dealImages.length, separatorBuilder: (_,__) => const SizedBox(width: 12), itemBuilder: (ctx, idx) => ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(dealImages[idx], width: 280, fit: BoxFit.cover)))),
      const SizedBox(height: 30), _header("Món mới"), const SizedBox(height: 20), _ProductCarouselFirebase(katinatDark: katinatDark, categoryId: 'new'),
      const SizedBox(height: 30), _header("Best Seller ★"), const SizedBox(height: 20), _ProductCarouselFirebase(katinatDark: katinatDark, categoryId: 'bestseller'), const SizedBox(height: 50),
    ]));
  }
  Widget _header(String title) => Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: katinatDark)), const Text("Xem tất cả", style: TextStyle(fontSize: 12, color: Colors.grey))]));
}

class _ProductCarouselFirebase extends StatelessWidget {
  final Color katinatDark;
  final String categoryId;
  const _ProductCarouselFirebase({required this.katinatDark, required this.categoryId});
  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat("#,###", "vi_VN");
    return StreamBuilder<QuerySnapshot>(stream: FirebaseFirestore.instance.collection('products').where('categoryId', isEqualTo: categoryId).snapshots(), builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        var data = snapshot.data!.docs;
        if (data.isEmpty) return const SizedBox();
        return CarouselSlider.builder(itemCount: data.length, options: CarouselOptions(height: 420, viewportFraction: 0.7, enlargeCenterPage: true), itemBuilder: (ctx, idx, _) {
          var item = data[idx].data() as Map<String, dynamic>;
          String imgUrl = item['img'] ?? '';
          bool isNetwork = imgUrl.contains('http');
          return GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: item))), child: Container(margin: const EdgeInsets.all(5), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]), child: ClipRRect(borderRadius: BorderRadius.circular(24), child: Column(children: [Expanded(flex: 65, child: isNetwork ? CachedNetworkImage(imageUrl: imgUrl, fit: BoxFit.cover, errorWidget: (_,__,___)=>const Icon(Icons.broken_image)) : Image.asset(imgUrl, fit: BoxFit.cover, errorBuilder: (_,__,___)=>const Icon(Icons.image))), Expanded(flex: 35, child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(item['name']??"", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: katinatDark), maxLines: 2), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("${currency.format(item['price']??0)}đ", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: katinatDark)), Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: katinatDark, width: 2)), child: Icon(Icons.add, size: 20, color: katinatDark))])])))]))));
        });
    });
  }
}

class _BottomMenuSheet extends StatelessWidget {
  final Color katinatDark, katinatGold;
  final List<Map<String, dynamic>> menuItems;
  final Function(String) onMenuPress;
  const _BottomMenuSheet({required this.katinatDark, required this.katinatGold, required this.menuItems, required this.onMenuPress});
  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.12, minChildSize: 0.12, maxChildSize: 0.45,
      builder: (context, scrollController) {
        return Container(decoration: BoxDecoration(color: katinatDark, borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, -2))]), child: SingleChildScrollView(controller: scrollController, child: Column(children: [
            const SizedBox(height: 10), Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(10))), const SizedBox(height: 5), const Text("Vuốt lên để mở Menu", style: TextStyle(color: Colors.white70, fontSize: 10)), const SizedBox(height: 10),
            GridView.builder(padding: const EdgeInsets.symmetric(horizontal: 10), shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, childAspectRatio: 0.8, mainAxisSpacing: 10, crossAxisSpacing: 4), itemCount: menuItems.length, itemBuilder: (ctx, idx) {
              bool isHome = menuItems[idx]['label'] == 'Trang chủ';
              Color color = isHome ? katinatGold : Colors.white;
              return InkWell(onTap: () => onMenuPress(menuItems[idx]['label']), child: Column(children: [Icon(menuItems[idx]['icon'], color: color, size: 28), const SizedBox(height: 4), Text(menuItems[idx]['label'], textAlign: TextAlign.center, maxLines: 2, style: TextStyle(fontSize: 10, fontWeight: isHome ? FontWeight.bold : FontWeight.normal, color: color))]));
            }), const SizedBox(height: 20)
          ])));
      },
    );
  }
}

class KatinatArchClipper extends CustomClipper<Path> {
  @override Path getClip(Size size) { var path = Path(); path.lineTo(0, size.height - 25); path.quadraticBezierTo(size.width / 2, size.height + 25, size.width, size.height - 25); path.lineTo(size.width, 0); path.close(); return path; }
  @override bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}