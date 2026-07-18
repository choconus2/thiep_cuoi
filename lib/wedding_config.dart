// wedding_config.dart
import 'package:flutter/material.dart';

class WeddingConfig {
  // BẢNG MÀU TỪ THIỆP HTML
  static const Color colorCream = Color(0xFFFCFBF9);
  static const Color colorGold = Color(0xFFC5A880);
  static const Color colorGoldLight = Color(0xFFE8DFD4);
  static const Color colorDark = Color(0xFF2A2421);
  static const Color colorCardBg = Color(0xFFFAF8F5);

  // THÔNG TIN CHÚ RỂ
  // THÔNG TIN CHÚ RỂ
  static const Map<String, dynamic> groom = {
    "name": "Lê Hồng Phúc",
    "shortName": "Hồng Phúc",
    "avatar": "assets/images/a_2.jpg", // <--- Bỏ dấu gạch chéo bình luận và thay bằng tên ảnh thật
    // ...
  };

  // THÔNG TIN CÔ DÂU
  static const Map<String, dynamic> bride = {
    "name": "Nguyễn Thị Như Quỳnh",
    "shortName": "Như Quỳnh",
    "avatar": "assets/images/a_3.jpg", // <--- Bỏ dấu gạch chéo bình luận và thay bằng tên ảnh thật
    // ...
  };

  // NGÀY CƯỚI (Định dạng: Năm, Tháng, Ngày, Giờ, Phút)
  static final DateTime weddingDate = DateTime(2026, 7, 30, 10, 30);

  // CẤU HÌNH LỊCH (Tháng 7/2026)
  static const int calendarYear = 2026;
  static const int calendarMonth = 7;
  static const int weddingDay = 30;

  // LỄ THÀNH HÔN (NHÀ TRAI)
  static const Map<String, String> ceremony = {
    "title": "LỄ THÀNH HÔN",
    "time": "10:30 - Thứ Năm, 30/07/2026",
    "location": "Tư gia Nhà Trai",
    "address": "Thôn Đức Sơn 4, Xã Anh Sơn, Nghệ An",
    "mapLink": "https://www.google.com/maps/place/C%E1%BB%ADa+h%C3%A0ng+Hi%E1%BB%81n+Ch%C3%ADnh/@18.9711099,105.0695543,19.55z/"
  };

  // LỄ VU QUY (NHÀ GÁI)
  static const Map<String, String> vuquy = {
    "title": "LỄ VU QUY",
    "time": "10:30 - Thứ Tư, 29/07/2026",
    "location": "Sân Bóng chuyền, UBND Xã Thạch Sơn cũ",
    "address": "Thôn Thạch Sơn 3, Xã Anh Sơn, Nghệ An",
    "mapLink": "https://www.google.com/maps/@18.9387474,105.0907404,3a,75y,7.64h,90t/"
  };

  // LINK HÌNH ẢNH (Thay bằng đường dẫn assets thật của bạn)
  static const String heroImage = "assets/images/anh_bia.jpg";
  static const List<String> gallery = [
    "assets/images/a_4.jpg",
    "assets/images/a_5.jpg",
    "assets/images/a_6.jpg",
    "assets/images/a_7.jpg",
    "assets/images/a_9.jpg",
    "assets/images/a_10.jpg"
  ];
}