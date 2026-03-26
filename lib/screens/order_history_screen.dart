import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  final Color katinatDark = const Color(0xFF1A3C40);
  final Color katinatGold = const Color(0xFFB09777);
  final Color bgGrey = const Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final currencyFormat = NumberFormat("#,###", "vi_VN");

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Lịch sử đặt hàng")),
        body: const Center(child: Text("Vui lòng đăng nhập để xem lịch sử.")),
      );
    }

    return Scaffold(
      backgroundColor: bgGrey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: katinatDark, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Lịch sử đặt hàng",
          style: TextStyle(color: katinatDark, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Truy vấn collection 'orders' có chứa userId của người dùng hiện tại
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: katinatDark));
          }

          var docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text("Bạn chưa có đơn hàng nào", style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                ],
              ),
            );
          }

          // Sắp xếp đơn hàng mới nhất lên đầu (xử lý ở client để tránh lỗi Index Firebase)
          docs.sort((a, b) {
            Timestamp? timeA = (a.data() as Map<String, dynamic>)['timestamp'] as Timestamp?;
            Timestamp? timeB = (b.data() as Map<String, dynamic>)['timestamp'] as Timestamp?;
            if (timeA == null || timeB == null) return 0;
            return timeB.compareTo(timeA);
          });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              String orderId = docs[index].id.toUpperCase().substring(0, 8); // Lấy 8 ký tự đầu làm mã đơn
              double total = (data['totalPrice'] ?? 0).toDouble();
              String status = data['status'] ?? 'Thành công';
              
              // Xử lý thời gian
              Timestamp? ts = data['timestamp'] as Timestamp?;
              String dateStr = "Đang cập nhật";
              if (ts != null) {
                dateStr = DateFormat('HH:mm - dd/MM/yyyy').format(ts.toDate());
              }

              // Xử lý danh sách món (Giả sử bạn lưu mảng 'items' trong order)
              List<dynamic> items = data['items'] ?? [];
              String itemsPreview = items.map((item) {
                String name = item['name'] ?? 'Món';
                int qty = item['quantity'] ?? 1;
                return "$qty x $name";
              }).join(", ");
              
              if (itemsPreview.isEmpty) itemsPreview = "Chi tiết đơn hàng đang cập nhật...";

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Mã đơn + Trạng thái
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Đơn #$orderId", style: TextStyle(fontWeight: FontWeight.w900, color: katinatDark, fontSize: 15)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              status,
                              style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      // Body: Thời gian + Tóm tắt món
                      Row(
                        children: [
                          Icon(Icons.access_time_rounded, size: 16, color: Colors.grey[500]),
                          const SizedBox(width: 6),
                          Text(dateStr, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        itemsPreview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: katinatDark.withOpacity(0.8), fontSize: 14, height: 1.4),
                      ),
                      
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: Color(0xFFEEEEEE)),
                      ),
                      
                      // Footer: Tổng tiền + Nút xem chi tiết (nếu muốn làm thêm)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Tổng tiền:", style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                          Text(
                            "${currencyFormat.format(total)}đ",
                            style: TextStyle(fontWeight: FontWeight.bold, color: katinatGold, fontSize: 16),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}