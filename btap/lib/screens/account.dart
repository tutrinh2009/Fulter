import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_notifier.dart';
import '../services/api.dart';
import 'login.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  static const Color _headerPlum = Color.fromARGB(255, 155, 61, 87);
  static const Color _iconPlum = Color.fromARGB(255, 138, 30, 68);

  @override
  void initState() {
    super.initState();
    // Khởi tạo trang: Gửi Token -> Gọi API lấy thông tin hồ sơ & đơn hàng (2, 1, 3)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthNotifier>().initializeAccountDashboard();
      }
    });
  }

  // Chọn ảnh -> Upload lên server -> Cập nhật Avatar mới
  void _showAvatarPicker(BuildContext context, AuthNotifier auth) {
    const sampleAvatars = [
      'https://scontent.fdad3-8.fna.fbcdn.net/v/t39.30808-6/840206587_1804328320578734_3490062392824018630_n.jpg?stp=dst-jpg_tt6&cstp=mx960x957&ctp=s960x957&_nc_cat=109&_nc_map=urlgen_bucketless&ccb=1-7&_nc_sid=6ee11a&_nc_ohc=K7lm7RkA_3UQ7kNvwGMUPzF&_nc_oc=AdqNaZzMKbUuwkMGLHP2j6x6a9yUnHsdi2HOifoA3zn1ujn5MCXU8Y7FpHAbR2d0DV8&_nc_zt=23&_nc_ht=scontent.fdad3-8.fna&_nc_gid=q1FcOtZqvLoUSpovN0zHAg&_nc_ss=7b3a8&oh=00_AQUY2U7jd64ILVdNEQXYGe8Yw2KXL2K6RAoKJizZa8ha3w&oe=6B120FA4',
      'https://dummyjson.com/icon/emilys/128',
      'https://dummyjson.com/icon/sophiab/128',
      'https://dummyjson.com/icon/oliviaw/128',
    ];
    final urlController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cập nhật ảnh đại diện',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: sampleAvatars.map((url) {
                return GestureDetector(
                  onTap: () async {
                    Navigator.pop(ctx);
                    await auth.updateAvatar(url);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Đã upload và cập nhật ảnh đại diện mới!'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: CircleAvatar(
                    radius: 28,
                    backgroundImage: NetworkImage(url),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: urlController,
                    decoration: const InputDecoration(
                      labelText: 'Dán link ảnh mới',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _headerPlum),
                  onPressed: () async {
                    final url = urlController.text.trim();
                    if (url.isEmpty) return;
                    Navigator.pop(ctx);
                    await auth.updateAvatar(url);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Đã upload ảnh đại diện lên server!'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: const Text('Upload'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Dialog xác nhận đăng xuất -> Hủy Token -> Xóa phiên -> Về LoginScreen
  void _showLogoutDialog(BuildContext context, AuthNotifier auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Đăng xuất'),
        content: const Text(
          'Bạn có chắc chắn muốn đăng xuất khỏi tài khoản này?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Hủy',
              style: TextStyle(color: Color.fromARGB(255, 158, 158, 158)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await auth.logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  // 1. HEADER USER PROFILE
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                    decoration: const BoxDecoration(
                      color: _headerPlum,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(28),
                      ),
                    ),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: CircleAvatar(
                                radius: 42,
                                backgroundImage: NetworkImage(auth.customAvatar),
                                onBackgroundImageError: (_, _) {},
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: InkWell(
                                onTap: () => _showAvatarPicker(context, auth),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Colors.amber,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    size: 14,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          auth.customDisplayName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          auth.customEmail,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.2),
                            border: Border.all(color: Colors.amber, width: 1.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.workspace_premium,
                                color: Colors.amber,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                auth.memberTier,
                                style: const TextStyle(
                                  color: Color.fromARGB(255, 255, 218, 7),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 2. KHỐI ĐƠN HÀNG CỦA TÔI (2, 1, 3, Đánh giá)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  auth.tr('my_orders'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                InkWell(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const OrderHistoryScreen(
                                        initialStatus: 'all',
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    auth.tr('view_history'),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: _iconPlum,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildOrderBadge(
                                  context,
                                  Icons.payment_outlined,
                                  auth.tr('order_pending'),
                                  '${auth.orderCounts['pending'] ?? 2}',
                                  'pending',
                                ),
                                _buildOrderBadge(
                                  context,
                                  Icons.inventory_2_outlined,
                                  auth.tr('order_pickup'),
                                  '${auth.orderCounts['pickup'] ?? 1}',
                                  'pickup',
                                ),
                                _buildOrderBadge(
                                  context,
                                  Icons.local_shipping_outlined,
                                  auth.tr('order_shipping'),
                                  '${auth.orderCounts['shipping'] ?? 3}',
                                  'shipping',
                                ),
                                _buildOrderBadge(
                                  context,
                                  Icons.star_outline,
                                  auth.tr('order_review'),
                                  '',
                                  'delivered',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 3. DANH MỤC TÀI KHOẢN & CÀI ĐẶT
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 4, bottom: 8),
                          child: Text(
                            auth.tr('account_security'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                        Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                leading: const Icon(
                                  Icons.person_outline,
                                  color: Color.fromARGB(255, 138, 30, 64),
                                ),
                                title: Text(auth.tr('personal_info')),
                                trailing:
                                    const Icon(Icons.chevron_right, size: 20),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const AccountDetailManagementScreen(
                                      initialTab: 0,
                                    ),
                                  ),
                                ),
                              ),
                              const Divider(height: 1, indent: 50),
                              ListTile(
                                leading: const Icon(
                                  Icons.location_on_outlined,
                                  color: Color.fromARGB(255, 138, 30, 73),
                                ),
                                title: Text(auth.tr('address_book')),
                                trailing:
                                    const Icon(Icons.chevron_right, size: 20),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const AccountDetailManagementScreen(
                                      initialTab: 1,
                                    ),
                                  ),
                                ),
                              ),
                              const Divider(height: 1, indent: 50),
                              ListTile(
                                leading: const Icon(
                                  Icons.credit_card_outlined,
                                  color: Color.fromARGB(255, 138, 30, 79),
                                ),
                                title: Text(auth.tr('bank_wallet')),
                                trailing:
                                    const Icon(Icons.chevron_right, size: 20),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const AccountDetailManagementScreen(
                                      initialTab: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        Padding(
                          padding: const EdgeInsets.only(left: 4, bottom: 8),
                          child: Text(
                            auth.tr('settings'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                        Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              SwitchListTile(
                                title: Text(auth.tr('dark_mode')),
                                secondary: const Icon(
                                  Icons.dark_mode_outlined,
                                  color: Color.fromARGB(255, 138, 30, 93),
                                ),
                                value: auth.isDarkMode,
                                onChanged: (val) => auth.toggleDarkMode(val),
                              ),
                              const Divider(height: 1, indent: 50),
                              ListTile(
                                leading: const Icon(
                                  Icons.language_outlined,
                                  color: Color.fromARGB(255, 138, 30, 82),
                                ),
                                title: Text(auth.tr('language')),
                                trailing: DropdownButton<String>(
                                  value: auth.languageCode,
                                  underline: const SizedBox(),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'vi',
                                      child: Text('Tiếng Việt'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'en',
                                      child: Text('English'),
                                    ),
                                  ],
                                  onChanged: (val) {
                                    if (val != null) auth.setLanguage(val);
                                  },
                                ),
                              ),
                              const Divider(height: 1, indent: 50),
                              SwitchListTile(
                                title: Text(auth.tr('app_notif')),
                                secondary: const Icon(
                                  Icons.notifications_none_outlined,
                                  color: Color.fromARGB(255, 138, 30, 86),
                                ),
                                value: auth.isNotificationEnabled,
                                onChanged: (val) async {
                                  await auth.togglePushNotification(val);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).clearSnackBars();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        val
                                            ? 'Đã bật Push Token & lưu lên server'
                                            : 'Đã tắt Push Token trên server',
                                      ),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // 4. NÚT ĐĂNG XUẤT
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Colors.redAccent,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(
                              Icons.logout,
                              color: Colors.redAccent,
                            ),
                            label: Text(
                              auth.tr('logout'),
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            onPressed: () => _showLogoutDialog(context, auth),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderBadge(
    BuildContext context,
    IconData icon,
    String label,
    String badgeCount,
    String statusKey,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OrderHistoryScreen(initialStatus: statusKey),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          children: [
            Badge(
              label: badgeCount.isNotEmpty ? Text(badgeCount) : null,
              isLabelVisible: badgeCount.isNotEmpty,
              child: Icon(
                icon,
                size: 26,
                color: const Color.fromARGB(255, 138, 30, 59),
              ),
            ),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// TRANG LỌC LỊCH SỬ ĐƠN HÀNG THEO TRẠNG THÁI
// ============================================================================
class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key, required this.initialStatus});
  final String initialStatus;

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  late String _selectedStatus;
  bool _isLoading = true;
  List _orders = [];

  static const Color _headerPlum = Color.fromARGB(255, 155, 61, 87);

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() => _isLoading = true);
    final userId = context.read<AuthNotifier>().user?.id ?? 1;
    final filterKey =
        _selectedStatus == 'pickup' ? 'pending' : _selectedStatus;
    final data = await ApiService.getOrdersByStatus(userId, filterKey);
    if (!mounted) return;
    setState(() {
      _orders = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const tabs = [
      {'key': 'all', 'label': 'Tất cả'},
      {'key': 'pending', 'label': 'Chờ xác nhận'},
      {'key': 'pickup', 'label': 'Chờ lấy hàng'},
      {'key': 'shipping', 'label': 'Đang giao'},
      {'key': 'delivered', 'label': 'Đánh giá / Đã giao'},
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _headerPlum,
        foregroundColor: Colors.white,
        title: const Text('Đơn hàng của tôi'),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: tabs.map((t) {
                final isSelected = _selectedStatus == t['key'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(t['label']!),
                    selected: isSelected,
                    selectedColor: _headerPlum,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : null,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) {
                      _selectedStatus = t['key']!;
                      _fetchOrders();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: _headerPlum),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _orders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final order = _orders[i] as Map;
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Mã đơn: ${order['id']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8EEF2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${order['statusLabel']}',
                                      style: const TextStyle(
                                        color: _headerPlum,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${order['title']}',
                                style: const TextStyle(fontSize: 15),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Ngày đặt: ${order['date']} • ${order['itemsCount']} SP',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  Text(
                                    '\$${(order['total'] as num).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: Color(0xFFE53935),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// TRANG CHI TIẾT: THÊM / SỬA / XÓA THÔNG TIN, ĐỊA CHỈ & NGÂN HÀNG
// ============================================================================
class AccountDetailManagementScreen extends StatefulWidget {
  const AccountDetailManagementScreen({super.key, required this.initialTab});
  final int initialTab;

  @override
  State<AccountDetailManagementScreen> createState() =>
      _AccountDetailManagementScreenState();
}

class _AccountDetailManagementScreenState
    extends State<AccountDetailManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  static const Color _headerPlum = Color.fromARGB(255, 155, 61, 87);

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: 3, vsync: this, initialIndex: widget.initialTab);
    final auth = context.read<AuthNotifier>();
    _nameCtrl.text = auth.customDisplayName;
    _emailCtrl.text = auth.customEmail;
    _phoneCtrl.text = auth.phone;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _openAddressDialog(AuthNotifier auth, [Map<String, String>? existing]) {
    final labelCtrl = TextEditingController(text: existing?['label'] ?? '');
    final detailCtrl = TextEditingController(text: existing?['detail'] ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Thêm địa chỉ mới' : 'Sửa địa chỉ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: labelCtrl,
              decoration:
                  const InputDecoration(labelText: 'Nhãn (Nhà riêng / Trường)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: detailCtrl,
              decoration: const InputDecoration(labelText: 'Địa chỉ chi tiết'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _headerPlum),
            onPressed: () async {
              if (detailCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              await auth.saveAddress({
                'id': existing?['id'] ??
                    'addr_${DateTime.now().millisecondsSinceEpoch}',
                'label': labelCtrl.text.trim().isEmpty
                    ? 'Địa chỉ'
                    : labelCtrl.text.trim(),
                'detail': detailCtrl.text.trim(),
              });
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã lưu địa chỉ lên Database')),
              );
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  void _openBankDialog(AuthNotifier auth, [Map<String, String>? existing]) {
    final bankCtrl = TextEditingController(text: existing?['bankName'] ?? '');
    final numCtrl =
        TextEditingController(text: existing?['accountNumber'] ?? '');
    final holderCtrl = TextEditingController(text: existing?['holder'] ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          existing == null ? 'Thêm tài khoản ngân hàng' : 'Sửa ngân hàng',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: bankCtrl,
              decoration: const InputDecoration(labelText: 'Tên ngân hàng'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: numCtrl,
              decoration: const InputDecoration(labelText: 'Số tài khoản / Thẻ'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: holderCtrl,
              decoration: const InputDecoration(labelText: 'Tên chủ tài khoản'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _headerPlum),
            onPressed: () async {
              if (bankCtrl.text.trim().isEmpty || numCtrl.text.trim().isEmpty) {
                return;
              }
              Navigator.pop(ctx);
              await auth.saveBankAccount({
                'id': existing?['id'] ??
                    'bank_${DateTime.now().millisecondsSinceEpoch}',
                'bankName': bankCtrl.text.trim(),
                'accountNumber': numCtrl.text.trim(),
                'holder': holderCtrl.text.trim().toUpperCase(),
              });
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã lưu tài khoản ngân hàng lên Database'),
                ),
              );
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _headerPlum,
        foregroundColor: Colors.white,
        title: const Text('Quản lý hồ sơ'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Thông tin'),
            Tab(text: 'Địa chỉ'),
            Tab(text: 'Ngân hàng'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Thông tin cá nhân
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Họ và tên',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _phoneCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Số điện thoại',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: _headerPlum),
                    onPressed: () async {
                      await auth.updateProfileInfo(
                        fullName: _nameCtrl.text.trim(),
                        email: _emailCtrl.text.trim(),
                        newPhone: _phoneCtrl.text.trim(),
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã lưu thông tin lên Database'),
                        ),
                      );
                    },
                    child: const Text('Lưu thay đổi lên Database'),
                  ),
                ),
              ],
            ),
          ),

          // Tab 2: Sổ địa chỉ
          Scaffold(
            body: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: auth.addresses.length,
              itemBuilder: (_, i) {
                final item = auth.addresses[i];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.location_on, color: _headerPlum),
                    title: Text(item['label'] ?? ''),
                    subtitle: Text(item['detail'] ?? ''),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _openAddressDialog(auth, item),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () => auth.deleteAddress(item['id']!),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            floatingActionButton: FloatingActionButton.extended(
              backgroundColor: _headerPlum,
              foregroundColor: Colors.white,
              onPressed: () => _openAddressDialog(auth),
              icon: const Icon(Icons.add),
              label: const Text('Thêm địa chỉ'),
            ),
          ),

          // Tab 3: Ngân hàng / Ví
          Scaffold(
            body: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: auth.bankAccounts.length,
              itemBuilder: (_, i) {
                final item = auth.bankAccounts[i];
                return Card(
                  child: ListTile(
                    leading:
                        const Icon(Icons.account_balance, color: _headerPlum),
                    title: Text(item['bankName'] ?? ''),
                    subtitle:
                        Text('${item['accountNumber']} • ${item['holder']}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _openBankDialog(auth, item),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () => auth.deleteBankAccount(item['id']!),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            floatingActionButton: FloatingActionButton.extended(
              backgroundColor: _headerPlum,
              foregroundColor: Colors.white,
              onPressed: () => _openBankDialog(auth),
              icon: const Icon(Icons.add),
              label: const Text('Thêm ngân hàng'),
            ),
          ),
        ],
      ),
    );
  }
}