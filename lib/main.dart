// main.dart
import 'dart:async';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
// Đảm bảo bạn đã tạo file wedding_config.dart cùng thư mục
import 'wedding_config.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const WeddingApp());
}

class WeddingApp extends StatelessWidget {
  const WeddingApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wedding Invitation - Hồng Phúc & Như Quỳnh',
      theme: ThemeData(
        scaffoldBackgroundColor: WeddingConfig.colorCream,
        primaryColor: WeddingConfig.colorGold,
        fontFamily: 'serif', // Sử dụng font serif mặc định thanh lịch
      ),
      home: const WeddingScreenManager(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// QUẢN LÝ CHUYỂN CẢNH (MỞ THIỆP)
class WeddingScreenManager extends StatefulWidget {
  const WeddingScreenManager({Key? key}) : super(key: key);

  @override
  State<WeddingScreenManager> createState() => _WeddingScreenManagerState();
}

class _WeddingScreenManagerState extends State<WeddingScreenManager>
    with SingleTickerProviderStateMixin {
  bool _showMainScreen = false;
  late AnimationController _gatePageController;
  late Animation<double> _gateFadeAnimation;
  late Animation<double> _gateScaleAnimation;

  @override
  void initState() {
    super.initState();
    // Controller cho hiệu ứng biến mất của màn hình chào
    _gatePageController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _gateFadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _gatePageController, curve: Curves.easeIn),
    );

    _gateScaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _gatePageController, curve: Curves.easeInOutBack),
    );
  }

  void _openInvitation() {
    // Chạy animation biến mất
    _gatePageController.forward().then((_) {
      setState(() {
        _showMainScreen = true;
      });
    });
  }

  @override
  void dispose() {
    _gatePageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Màn hình chính (Nằm dưới)
          if (_showMainScreen) const WeddingMainScreen(),

          // Màn hình chào (Nằm trên, có animation biến mất)
          if (!_showMainScreen)
            FadeTransition(
              opacity: _gateFadeAnimation,
              child: ScaleTransition(
                scale: _gateScaleAnimation,
                child: WeddingGateScreen(onOpen: _openInvitation),
              ),
            ),
        ],
      ),
    );
  }
}

// =============================================================================
// 1. MÀN HÌNH CHÀO MỞ THIỆP (GATE SCREEN) + Heart Beat Animation
// =============================================================================
class WeddingGateScreen extends StatefulWidget {
  final VoidCallback onOpen;
  const WeddingGateScreen({Key? key, required this.onOpen}) : super(key: key);

  @override
  State<WeddingGateScreen> createState() => _WeddingGateScreenState();
}

class _WeddingGateScreenState extends State<WeddingGateScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _heartBeatController;
  late Animation<double> _heartScaleAnimation;

  @override
  void initState() {
    super.initState();
    // Hiệu ứng đập tim liên tục
    _heartBeatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true); // Lặp lại liên tục

    _heartScaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _heartBeatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _heartBeatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final goldColor = WeddingConfig.colorGold;
    return Container(
      color: WeddingConfig.colorCream,
      child: Stack(
        children: [
          // Background chấm nhạt mờ ảo
          Positioned.fill(
            child: Opacity(
              opacity: 0.05,
              child: GridPaper(
                color: goldColor,
                interval: 20,
                subdivisions: 1,
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Biểu tượng phong thư
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: goldColor.withOpacity(0.2)),
                      color: Colors.white,
                    ),
                    child: Icon(Icons.mail_outline, color: goldColor, size: 28),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    "WEDDING INVITATION",
                    style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 5,
                        color: WeddingConfig.colorGold,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "${WeddingConfig.groom['shortName']}\n&\n${WeddingConfig.bride['shortName']}",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 36,
                        height: 1.2,
                        color: WeddingConfig.colorDark,
                        fontWeight: FontWeight.w300,
                        fontFamily: 'serif'),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 24),
                    width: 50,
                    height: 1,
                    color: WeddingConfig.colorGoldLight,
                  ),
                  const Text(
                    "Trân trọng kính mời quý khách mở thiệp cưới",
                    style: TextStyle(
                        fontStyle: FontStyle.italic,
                        fontSize: 14,
                        color: Colors.black54),
                  ),
                  const SizedBox(height: 50),
                  // Nút bấm kích hoạt nhạc và mở thiệp có hiệu ứng đập tim
                  GestureDetector(
                    onTap: widget.onOpen,
                    child: ScaleTransition(
                      scale: _heartScaleAnimation,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(color: goldColor.withOpacity(0.4)),
                          boxShadow: [
                            BoxShadow(
                                color: goldColor.withOpacity(0.15),
                                blurRadius: 15,
                                offset: const Offset(0, 5))
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.favorite,
                                color: goldColor,
                                size:
                                    32), // Giống fa-envelope-open-text nhưng dùng tim cho đẹp
                            const SizedBox(height: 8),
                            Text("MỞ THIỆP",
                                style: TextStyle(
                                    fontSize: 10,
                                    letterSpacing: 2,
                                    color: goldColor,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// 2. MÀN HÌNH CHÍNH (MAIN INVITATION SCREEN)
// =============================================================================
class WeddingMainScreen extends StatefulWidget {
  const WeddingMainScreen({Key? key}) : super(key: key);

  @override
  State<WeddingMainScreen> createState() => _WeddingMainScreenState();
}

class _WeddingMainScreenState extends State<WeddingMainScreen>
    with TickerProviderStateMixin {
  // Timer & Lời chúc
  late Duration _durationLeft;
  Timer? _timer;
  final List<Map<String, String>> _wishes = [];
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  // Animation cho ảnh bìa
  late AnimationController _heroTextController;
  late Animation<double> _heroFadeAnimation;

  @override
  void initState() {
    super.initState();
    // Khởi tạo bộ đếm ngược
    _updateCountdown();
    _timer =
        Timer.periodic(const Duration(seconds: 1), (_) => _updateCountdown());

    // Animation cho chữ trên ảnh bìa hiện lên
    _heroTextController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _heroFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _heroTextController, curve: Curves.easeOut),
    );

    // Bắt đầu chạy animation ảnh bìa ngay khi load
    _heroTextController.forward();
  }

  void _updateCountdown() {
    final now = DateTime.now();
    if (WeddingConfig.weddingDate.isAfter(now)) {
      setState(() {
        _durationLeft = WeddingConfig.weddingDate.difference(now);
      });
    } else {
      setState(() {
        _durationLeft = Duration.zero;
      });
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _nameController.dispose();
    _contentController.dispose();
    _heroTextController.dispose();
    super.dispose();
  }

  Future<void> _openMap(String? urlStr) async {
    if (urlStr == null) return;
    final Uri url = Uri.parse(urlStr);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Không thể mở bản đồ')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final goldColor = WeddingConfig.colorGold;
    final darkColor = WeddingConfig.colorDark;

    Future<void> _sendWish() async {
      if (_nameController.text.trim().isEmpty ||
          _contentController.text.trim().isEmpty) {
        return;
      }

      await FirebaseFirestore.instance.collection('wishes').add({
        'name': _nameController.text.trim(),
        'content': _contentController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      _nameController.clear();
      _contentController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cảm ơn bạn đã gửi lời chúc ❤️")),
      );
    }

    return Stack(
      children: [
        // Nội dung chính
        Scaffold(
          backgroundColor: Colors.transparent, // Để lộ lớp nền animation
          body: SingleChildScrollView(
            child: Column(
              children: [
                // --- HERO SECTION (Ảnh bìa) ---
                Stack(
                  children: [
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.9,
                      width: double.infinity,
                      child: Image.asset(WeddingConfig.heroImage,
                          fit: BoxFit.cover),
                    ),
                    Positioned.fill(
                      bottom: 80,
                      left: 24,
                      right: 24,
                      child: FadeTransition(
                        opacity: _heroFadeAnimation,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text("SAVE OUR DATE",
                                style: TextStyle(
                                    fontSize: 14,
                                    letterSpacing: 4,
                                    color: WeddingConfig.colorGoldLight,
                                    fontWeight: FontWeight.w300)),
                            const SizedBox(height: 16),
                            Text(WeddingConfig.groom['shortName'],
                                style: const TextStyle(
                                    fontSize: 56,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w200,
                                    fontFamily: 'serif',
                                    height: 1)),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12.0),
                              child: Text("&",
                                  style: TextStyle(
                                      fontSize: 32,
                                      fontStyle: FontStyle.italic,
                                      color: WeddingConfig.colorGoldLight,
                                      fontFamily: 'serif')),
                            ),
                            Text(WeddingConfig.bride['shortName'],
                                style: const TextStyle(
                                    fontSize: 56,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w200,
                                    fontFamily: 'serif',
                                    height: 1)),
                            const SizedBox(height: 40),
                            const Text("30 . 07 . 2026",
                                style: TextStyle(
                                    fontSize: 20,
                                    letterSpacing: 3,
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w300)),
                          ],
                        ),
                      ),
                    )
                  ],
                ),

                // --- LỜI TRÍCH DẪN & PROFILES (Có Scroll Reveal) ---
                ScrollReveal(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 80, horizontal: 24),
                    child: Column(
                      children: [
                        Icon(Icons.format_quote_rounded,
                            color: goldColor.withOpacity(0.5), size: 50),
                        const SizedBox(height: 16),
                        Text(
                          "\"Tình yêu không phải là tìm kiếm một người hoàn hảo để yêu, mà là học cách để nhìn nhận một người không hoàn hảo một cách tuyệt vời nhất.\"",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: 17,
                              fontStyle: FontStyle.italic,
                              color: darkColor.withOpacity(0.8),
                              height: 1.6),
                        ),
                        const SizedBox(height: 60),
                        _buildProfileCard(context, true), // Groom
                        const SizedBox(height: 40),
                        _buildProfileCard(context, false), // Bride
                      ],
                    ),
                  ),
                ),

                // --- BỘ ĐẾM NGƯỢC THỜI GIAN (Có Scroll Reveal) ---
                ScrollReveal(
                  child: Container(
                    color: WeddingConfig.colorCardBg,
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 60, horizontal: 24),
                    child: Column(
                      children: [
                        Text("SAVE THE DATE",
                            style: TextStyle(
                                fontSize: 12,
                                letterSpacing: 4,
                                color: goldColor,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 12),
                        Text("Ngày Vui Trọn Vẹn",
                            style: TextStyle(
                                fontFamily: 'serif',
                                fontSize: 28,
                                color: darkColor,
                                fontWeight: FontWeight.w300)),
                        const SizedBox(height: 32),
                        // Ô lịch tháng 7/2026 tự chế
                        _buildCalendar(),
                        const SizedBox(height: 48),
                        Text("CHÚNG TA BẮT ĐẦU HÀNH TRÌNH MỚI SAU",
                            style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 1.5,
                                color: darkColor.withOpacity(0.7))),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildCountdownUnit(
                                _durationLeft.inDays.toString().padLeft(2, '0'),
                                "Ngày"),
                            _buildCountdownSpacer(),
                            _buildCountdownUnit(
                                (_durationLeft.inHours % 24)
                                    .toString()
                                    .padLeft(2, '0'),
                                "Giờ"),
                            _buildCountdownSpacer(),
                            _buildCountdownUnit(
                                (_durationLeft.inMinutes % 60)
                                    .toString()
                                    .padLeft(2, '0'),
                                "Phút"),
                            _buildCountdownSpacer(),
                            _buildCountdownUnit(
                                (_durationLeft.inSeconds % 60)
                                    .toString()
                                    .padLeft(2, '0'),
                                "Giây"),
                          ],
                        )
                      ],
                    ),
                  ),
                ),

                // --- THÔNG TIN ĐỊA ĐIỂM (Có Scroll Reveal) ---
                ScrollReveal(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 80, horizontal: 24),
                    child: Column(
                      children: [
                        Text("THE WEDDING DETAILS",
                            style: TextStyle(
                                fontSize: 12,
                                letterSpacing: 4,
                                color: goldColor,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 12),
                        Text("Thời Gian & Địa Điểm",
                            style: TextStyle(
                                fontFamily: 'serif',
                                fontSize: 28,
                                color: darkColor,
                                fontWeight: FontWeight.w300)),
                        const SizedBox(height: 48),
                        _buildEventCard(
                            WeddingConfig.ceremony,
                            Icons.favorite_border_rounded,
                            goldColor,
                            darkColor),
                        const SizedBox(height: 32),
                        _buildEventCard(WeddingConfig.vuquy,
                            Icons.celebration_outlined, goldColor, darkColor),
                      ],
                    ),
                  ),
                ),

                // --- FORM GỬI LỜI CHÚC ---
                ScrollReveal(
                  child: Container(
                    color: WeddingConfig.colorCardBg,
                    padding: const EdgeInsets.symmetric(
                        vertical: 60, horizontal: 24),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Center(
                              child: Text("R.S.V.P & Wishes",
                                  style: TextStyle(
                                      fontSize: 12,
                                      letterSpacing: 4,
                                      color: WeddingConfig.colorGold,
                                      fontWeight: FontWeight.w600))),
                          const SizedBox(height: 12),
                          Center(
                              child: Text("Gửi Lời Chúc Mừng",
                                  style: TextStyle(
                                      fontFamily: 'serif',
                                      fontSize: 28,
                                      color: darkColor,
                                      fontWeight: FontWeight.w300))),
                          const SizedBox(height: 40),
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.black.withOpacity(0.03),
                                      blurRadius: 20)
                                ]),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Xác nhận & Lời chúc",
                                    style: TextStyle(
                                        fontFamily: 'serif', fontSize: 18)),
                                const SizedBox(height: 20),
                                _buildTextField(
                                    controller: _nameController,
                                    label: "Họ & Tên của bạn"),
                                const SizedBox(height: 16),
                                _buildTextField(
                                    controller: _contentController,
                                    label: "Lời chúc phúc yêu thương...",
                                    maxLines: 4),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: goldColor,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12))),
                                    onPressed: _sendWish,
                                    // onPressed: () {
                                    //   if (_nameController.text.isNotEmpty &&
                                    //       _contentController.text.isNotEmpty) {
                                    //     setState(() {
                                    //       _wishes.insert(0, {
                                    //         "name": _nameController.text,
                                    //         "content": _contentController.text
                                    //       });
                                    //       _nameController.clear();
                                    //       _contentController.clear();
                                    //     });
                                    //     ScaffoldMessenger.of(context)
                                    //         .showSnackBar(const SnackBar(
                                    //       content: Text(
                                    //           'Cảm ơn bạn đã gửi lời chúc mừng!'),
                                    //       backgroundColor:
                                    //           WeddingConfig.colorDark,
                                    //     ));
                                    //   }
                                    // },
                                    child: const Text("GỬI LỜI CHÚC",
                                        style: TextStyle(
                                            color: Colors.white,
                                            letterSpacing: 2,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),
                          // Danh sách lời chúc

                          Text("Lời chúc từ khách mời (${_wishes.length})",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontFamily: 'serif',
                                  color: darkColor)),
                          const SizedBox(height: 16),
                          StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection("wishes")
                                .orderBy("createdAt", descending: true)
                                .snapshots(),
                            builder: (context, snapshot) {
                              // if (snapshot.connectionState ==
                              //     ConnectionState.waiting) {
                              //   return const Center(
                              //       child: CircularProgressIndicator());
                              // }

                              if (!snapshot.hasData ||
                                  snapshot.data!.docs.isEmpty) {
                                return const Text("Chưa có lời chúc nào.");
                              }

                              return ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: snapshot.data!.docs.length,
                                itemBuilder: (_, index) {
                                  final data = snapshot.data!.docs[index].data()
                                      as Map<String, dynamic>;

                                  return Card(
                                    child: ListTile(
                                      title: Text(data["name"] ?? ""),
                                      subtitle: Text(data["content"] ?? ""),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ]),
                  ),
                ),

                // --- FOOTER ---
                Container(
                  color: darkColor,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Column(
                    children: [
                      Text("Cảm ơn",
                          style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: 22,
                              color: WeddingConfig.colorGoldLight,
                              letterSpacing: 2,
                              fontStyle: FontStyle.italic)),
                      const SizedBox(height: 16),
                      Text(
                          "${WeddingConfig.groom['shortName']} & ${WeddingConfig.bride['shortName']}",
                          style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: 28,
                              color: WeddingConfig.colorGoldLight,
                              fontWeight: FontWeight.w200)),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
        // Lớp nền chứa hiệu ứng mưa trái tim
        const Positioned.fill(child: HeartFallAnimation()),
      ],
    );
  }

  // Widget xây dựng thẻ Profile
  // Thay thế hàm _buildProfileCard cũ bằng code an toàn này:
  Widget _buildProfileCard(BuildContext context, bool isGroom) {
    final data = isGroom ? WeddingConfig.groom : WeddingConfig.bride;
    final goldColor = WeddingConfig.colorGold;

    // ÉP KIỂU HOẶC THAY THẾ CHỐNG NULL AN TOÀN TẠI ĐÂY
    final Map<String, dynamic> parents =
        data['parents'] as Map<String, dynamic>? ??
            {
              "father": "Chưa cập nhật",
              "mother": "Chưa cập nhật",
              "address": "Chưa cập nhật"
            };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: goldColor.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15)
          ]),
      child: Column(
        children: [
          // Ảnh đại diện
          Container(
            width: 150,
            height: 200,
            decoration: BoxDecoration(
              color: WeddingConfig.colorCardBg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(75)),
              border: Border.all(color: WeddingConfig.colorCardBg, width: 4),
            ),
            child: Icon(
                isGroom
                    ? Icons.face_retouching_natural_rounded
                    : Icons.face_3_rounded,
                size: 80,
                color: goldColor.withOpacity(0.3)),
          ),
          const SizedBox(height: 20),
          Text(isGroom ? "The Groom" : "The Bride",
              style: TextStyle(
                  color: goldColor,
                  fontSize: 11,
                  letterSpacing: 3,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(data['name'] ?? '',
              style: const TextStyle(
                  fontFamily: 'serif',
                  fontSize: 26,
                  fontWeight: FontWeight.w400)),
          const SizedBox(height: 16),
          // Thông tin bố mẹ
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: WeddingConfig.colorCream,
                borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                Text(isGroom ? "Họ Nhà Trai" : "Họ Nhà Gái",
                    style: TextStyle(
                        fontSize: 13,
                        color: goldColor,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1)),
                const SizedBox(height: 12),
                // Dùng biến `parents` đã được kiểm tra an toàn ở trên
                _buildParentInfo("Ông", parents['father'] ?? 'Chưa cập nhật'),
                const SizedBox(height: 4),
                _buildParentInfo("Bà", parents['mother'] ?? 'Chưa cập nhật'),
                const Divider(
                  height: 20,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.home_outlined,
                        size: 14, color: goldColor.withOpacity(0.7)),
                    const SizedBox(width: 4),
                    Expanded(
                        child: Text(parents['address'] ?? 'Chưa cập nhật',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                                height: 1.4))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParentInfo(String label, String name) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("$label: ",
            style: const TextStyle(fontSize: 13, color: Colors.black54)),
        Text(name,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: WeddingConfig.colorDark)),
      ],
    );
  }

  // Widget xây dựng ô lịch tự chế
  Widget _buildCalendar() {
    final gold = WeddingConfig.colorGold;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: gold.withOpacity(0.1))),
      child: Column(
        children: [
          Text(
              "Tháng ${WeddingConfig.calendarMonth} / ${WeddingConfig.calendarYear}",
              style: TextStyle(
                  fontSize: 16,
                  color: gold,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2)),
          const SizedBox(height: 16),
          // Hàng thứ
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ["CN", "T2", "T3", "T4", "T5", "T6", "T7"]
                .map((t) => Text(t,
                    style:
                        const TextStyle(fontSize: 10, color: Colors.black38)))
                .toList(),
          ),
          const SizedBox(height: 12),
          // Các ngày (Tháng 7/2026 bắt đầu từ Thứ 4)
          _buildCalendarDays(),
        ],
      ),
    );
  }

  Widget _buildCalendarDays() {
    // Logic đơn giản cho tháng 7/2026: 31 ngày, bắt đầu từ Thứ 4 (index 3, nếu CN là 0)
    List<Widget> dayWidgets = [];
    // Ô trống đầu tháng
    for (int i = 0; i < 3; i++) {
      dayWidgets.add(const SizedBox(width: 35, height: 35));
    }
    // Các ngày
    for (int day = 1; day <= 31; day++) {
      bool isWeddingDay = (day == WeddingConfig.weddingDay);
      dayWidgets.add(Container(
        width: 35,
        height: 35,
        alignment: Alignment.center,
        decoration: isWeddingDay
            ? const BoxDecoration(
                color: WeddingConfig.colorGold, shape: BoxShape.circle)
            : null,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(day.toString(),
                style: TextStyle(
                    fontSize: 14,
                    color:
                        isWeddingDay ? Colors.white : WeddingConfig.colorDark,
                    fontWeight:
                        isWeddingDay ? FontWeight.bold : FontWeight.normal)),
            if (isWeddingDay)
              const Positioned(
                  bottom: 2,
                  child: Icon(
                    Icons.favorite,
                    size: 6,
                    color: Colors.white,
                  ))
          ],
        ),
      ));
    }

    // Chia hàng
    List<Widget> rows = [];
    for (int i = 0; i < dayWidgets.length; i += 7) {
      int end = i + 7;
      if (end > dayWidgets.length) end = dayWidgets.length;
      rows.add(Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: dayWidgets.sublist(i, end)));
      rows.add(const SizedBox(height: 5));
    }

    return Column(children: rows);
  }

  // Widget xây dựng bộ đếm ngược
  Widget _buildCountdownUnit(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontFamily: 'serif',
                fontSize: 36,
                color: WeddingConfig.colorGold,
                fontWeight: FontWeight.w100)),
        Text(label,
            style: const TextStyle(
                fontSize: 10, color: Colors.black45, letterSpacing: 1)),
      ],
    );
  }

  Widget _buildCountdownSpacer() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 20),
      child: Text(":",
          style: TextStyle(fontSize: 24, color: WeddingConfig.colorGoldLight)),
    );
  }

  // Widget xây dựng thẻ sự kiện
  Widget _buildEventCard(
      Map<String, String> event, IconData icon, Color gold, Color dark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: WeddingConfig.colorCardBg,
        borderRadius: BorderRadius.circular(24),
        border:
            Border.all(color: WeddingConfig.colorGoldLight.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: gold, size: 32),
          const SizedBox(height: 16),
          Text(event['title'] ?? '',
              style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 22,
                  color: dark,
                  fontWeight: FontWeight.w400)),
          const SizedBox(height: 16),
          _buildEventDetail(
              Icons.access_time_rounded, "Thời gian", event['time']),
          const SizedBox(height: 12),
          _buildEventDetail(
              Icons.location_on_outlined, "Địa điểm", event['location'],
              isBold: true),
          Padding(
            padding: const EdgeInsets.only(left: 28.0, top: 2),
            child: Text(event['address'] ?? '',
                style: const TextStyle(
                    fontSize: 12, color: Colors.black54, height: 1.4)),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 45,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                  side: BorderSide(color: gold),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10))),
              onPressed: () => _openMap(event['mapLink']),
              icon: Icon(Icons.map_outlined, color: gold, size: 16),
              label: Text("XEM BẢN ĐỒ",
                  style: TextStyle(
                      color: gold,
                      fontSize: 12,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildEventDetail(IconData icon, String label, String? value,
      {bool isBold = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: WeddingConfig.colorGold,
        ).paddingOnly(top: 2),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 12, color: Colors.black45)),
              Text(value ?? '',
                  style: TextStyle(
                      fontSize: 14,
                      color: WeddingConfig.colorDark,
                      fontWeight:
                          isBold ? FontWeight.bold : FontWeight.normal)),
            ],
          ),
        ),
      ],
    );
  }

  // Widget xây dựng TextField chung
  Widget _buildTextField(
      {required TextEditingController controller,
      required String label,
      int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 13, color: Colors.black45),
        floatingLabelStyle: const TextStyle(color: WeddingConfig.colorGold),
        filled: true,
        fillColor: WeddingConfig.colorCream,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: WeddingConfig.colorGold, width: 1)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}

// =============================================================================
// HELPER ANIMATION COMPONENTS
// =============================================================================

// 1. SCROLL REVEAL ANIMATION (Hiệu ứng lộ diện khi cuộn)
class ScrollReveal extends StatefulWidget {
  final Widget child;
  const ScrollReveal({Key? key, required this.child}) : super(key: key);

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;
  bool _hasAppeared = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.0, 0.6, curve: Curves.easeOut)),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Sử dụng VisibilityDetector để phát hiện khi widget hiện lên màn hình
    // Cần thêm package: visibility_detector: ^0.3.3 vào pubspec.yaml
    // Dưới đây là cách thủ công đơn giản hơn bằng cách dùng Lazy Load của ListView
    // hoặc Widget Inspector nhưng để code này chạy được luôn mà ko add thêm lib,
    // tôi sẽ cho nó chạy luôn sau một khoảng delay nhỏ.

    // CÁCH ĐÚNG NHẤT: Thêm lib `visibility_detector` và wrap VisibilityDetector quanh ô này.

    // CÁCH TẠM THỜI (chạy luôn khi build):
    if (!_hasAppeared) {
      _hasAppeared = true;
      _controller.forward();
    }

    return FadeTransition(
      opacity: _opacityAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: widget.child,
      ),
    );
  }
}

// 2. HEART FALL ANIMATION (Hiệu ứng mưa trái tim rơi)
class HeartFallAnimation extends StatefulWidget {
  const HeartFallAnimation({Key? key}) : super(key: key);

  @override
  State<HeartFallAnimation> createState() => _HeartFallAnimationState();
}

class _HeartFallAnimationState extends State<HeartFallAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<HeartParticle> _hearts = [];
  final int _numberOfHearts = 25; // Số lượng trái tim rơi cùng lúc

  @override
  void initState() {
    super.initState();
    // Khởi tạo controller chạy liên tục
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Khởi tạo trái tim khi có kích thước màn hình
    if (_hearts.isEmpty) {
      final size = MediaQuery.of(context).size;
      for (int i = 0; i < _numberOfHearts; i++) {
        _hearts.add(HeartParticle(screenSize: size));
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          // Chỉ cập nhật tọa độ hạt và vẽ lại Canvas tại đây, hoàn toàn không re-build UI chính
          for (var heart in _hearts) {
            heart.update(size);
          }
          return CustomPaint(
            painter: HeartPainter(hearts: _hearts),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

// Lớp định nghĩa một hạt trái tim
class HeartParticle {
  late double x;
  late double y;
  late double size;
  late double speed;
  late double opacity;
  final math.Random _random = math.Random();

  HeartParticle({required Size screenSize}) {
    _reset(screenSize, isInitial: true);
  }

  void _reset(Size screenSize, {bool isInitial = false}) {
    x = _random.nextDouble() * screenSize.width;
    // Nếu khởi tạo ban đầu thì rải rác khắp màn hình, nếu reset khi rơi hết thì đặt lên đỉnh
    y = isInitial ? _random.nextDouble() * screenSize.height : -50;
    size = _random.nextDouble() * 8 + 4; // Kích thước từ 4 - 12
    speed = _random.nextDouble() * 1.0 + 0.5; // Tốc độ rơi
    opacity = _random.nextDouble() * 0.3 + 0.1; // Độ mờ nhạt (sang trọng)
  }

  void update(Size screenSize) {
    y += speed;
    // Thêm chút dao động ngang cho tự nhiên
    x += math.sin(y / 30) * 0.2;

    // Reset khi rơi quá đáy màn hình
    if (y > screenSize.height + 20) {
      _reset(screenSize);
    }
  }
}

// Lớp vẽ trái tim lên Canvas
class HeartPainter extends CustomPainter {
  final List<HeartParticle> hearts;
  HeartPainter({required this.hearts});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = WeddingConfig.colorGold;

    for (var heart in hearts) {
      paint.color = WeddingConfig.colorGold.withOpacity(heart.opacity);
      _drawHeart(canvas, heart.x, heart.y, heart.size, paint);
    }
  }

  // Hàm vẽ hình trái tim bằng Path
  void _drawHeart(Canvas canvas, double x, double y, double size, Paint paint) {
    final path = Path();
    // Bắt đầu từ đỉnh giữa dưới
    path.moveTo(x, y + size * 0.35);
    // Vẽ đường cong bên trái
    path.cubicTo(x - size * 0.5, y - size * 0.1, x - size * 1.1, y + size * 0.4,
        x, y + size);
    // Vẽ đường cong bên phải
    path.cubicTo(x + size * 1.1, y + size * 0.4, x + size * 0.5, y - size * 0.1,
        x, y + size * 0.35);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Extension helper để code gọn hơn
extension WidgetPadding on Widget {
  Widget paddingOnly(
      {double top = 0, double bottom = 0, double left = 0, double right = 0}) {
    return Padding(
        padding:
            EdgeInsets.only(top: top, bottom: bottom, left: left, right: right),
        child: this);
  }
}
