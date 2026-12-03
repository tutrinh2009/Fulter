import 'package:flutter/material.dart';
import 'api.dart';
import 'product.dart';
import 'product_detail.dart';
import 'cart.dart';
import 'login.dart';
import 'password.dart';

class ProductItem {
  final String id;
  final String title;
  final String category;
  final List<String> imageUrls;
  final int discountPercent;
  final double rating;
  final String reviewCount;
  final int priceValue;
  final String currentPrice;
  final String originalPrice;
  final String description;

  const ProductItem({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrls,
    required this.discountPercent,
    required this.rating,
    required this.reviewCount,
    required this.priceValue,
    required this.currentPrice,
    required this.originalPrice,
    required this.description,
  });

  static String formatVnd(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return '${buffer.toString()} ₫';
  }

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    final double usdPrice = (json['price'] as num?)?.toDouble() ?? 10.0;
    final int vndPrice = ((usdPrice * 25000) / 1000).round() * 1000;

    final int discount =
        ((json['discountPercentage'] as num?)?.round() ?? 10).clamp(5, 70);
    final int originalVnd =
        ((vndPrice / (1 - discount / 100)) / 1000).round() * 1000;

    final List<String> images = (json['images'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    if (images.isEmpty && json['thumbnail'] != null) {
      images.add(json['thumbnail'].toString());
    }

    final rawCategory = (json['category'] ?? '').toString().toLowerCase();
    String mappedCategory = 'Khác';
    if (rawCategory.contains('smartphones')) {
      mappedCategory = 'Điện thoại';
    } else if (rawCategory.contains('laptops')) {
      mappedCategory = 'Laptop';
    } else if (rawCategory.contains('accessories') ||
        rawCategory.contains('fragrances') ||
        rawCategory.contains('beauty')) {
      mappedCategory = 'Phụ kiện';
    } else if (rawCategory.contains('watches')) {
      mappedCategory = 'Đồng hồ';
    }

    final reviews = (json['reviews'] as List<dynamic>?)?.length ?? 120;

    return ProductItem(
      id: json['id'].toString(),
      title: json['title'] ?? 'Sản phẩm',
      category: mappedCategory,
      imageUrls: images,
      discountPercent: discount,
      rating: ((json['rating'] as num?)?.toDouble() ?? 4.5),
      reviewCount: '$reviews',
      priceValue: vndPrice,
      currentPrice: formatVnd(vndPrice),
      originalPrice: formatVnd(originalVnd),
      description: json['description'] ?? 'Chưa có mô tả cho sản phẩm này.',
    );
  }
}

class ProductListScreen extends StatefulWidget {
  final String userName;
  final String userEmail;

  const ProductListScreen({
    super.key,
    this.userName = 'Khách hàng ShopEasy',
    this.userEmail = 'user@shopeasy.vn',
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  final List<String> _categories = [
    'Tất cả',
    'Điện thoại',
    'Laptop',
    'Phụ kiện',
    'Đồng hồ',
    'Khác',
  ];

  String _selectedCategory = 'Tất cả';
  String _searchQuery = '';
  int _currentNavIndex = 0;

  List<ProductItem> _allProducts = [];
  bool _isLoading = true;
  String? _errorMessage;

  final List<CartItem> _cartItems = [];

  @override
  void initState() {
    super.initState();
    _fetchProductsFromApi();
  }

  Future<void> _fetchProductsFromApi() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final productJson = await layMoSanPham();
      if (!mounted) return;
      setState(() {
        _allProducts = productJson
            .map((json) => ProductItem.fromJson(json))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Không thể tải danh sách sản phẩm. Vui lòng thử lại!';
        _isLoading = false;
      });
    }
  }

  int get _totalCartCount =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  void _addToCart(ProductItem product) {
    setState(() {
      final existingIndex =
          _cartItems.indexWhere((item) => item.id == product.id);
      if (existingIndex != -1) {
        _cartItems[existingIndex].quantity++;
      } else {
        _cartItems.add(
          CartItem(
            id: product.id,
            title: product.title,
            imageUrl: product.imageUrls.first,
            unitPrice: product.priceValue,
            quantity: 1,
          ),
        );
      }
    });
  }

  List<ProductItem> get _filteredProducts {
    return _allProducts.where((product) {
      final matchesCategory =
          _selectedCategory == 'Tất cả' || product.category == _selectedCategory;
      final matchesSearch = product.title
          .toLowerCase()
          .contains(_searchQuery.trim().toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _openCartScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartScreen(
          cartItems: _cartItems,
          onCartUpdated: () => setState(() {}),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3460),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _currentNavIndex == 0
              ? 'ShopEasy'
              : (_currentNavIndex == 1 ? 'Sản phẩm yêu thích' : 'Tài khoản'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
        actions: [
          if (_currentNavIndex == 0)
            IconButton(
              tooltip: 'Tìm kiếm',
              icon: const Icon(Icons.search),
              onPressed: () => _searchFocusNode.requestFocus(),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: IconButton(
              tooltip: 'Giỏ hàng',
              onPressed: _openCartScreen,
              icon: Badge(
                label: Text('$_totalCartCount'),
                isLabelVisible: _totalCartCount > 0,
                backgroundColor: const Color(0xFFE65100),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentNavIndex,
        children: [
          // Tab 0: Cửa hàng (GD 6)
          _buildStoreTab(),
          // Tab 1: Yêu thích
          const Center(
            child: Text(
              'Danh sách yêu thích đang trống',
              style: TextStyle(color: Colors.grey, fontSize: 15),
            ),
          ),
          // Tab 2: Tài khoản (Liên kết tới password.dart và login.dart)
          _buildAccountTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentNavIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFF1D62E0).withValues(alpha: 0.15),
        onDestinationSelected: (index) =>
            setState(() => _currentNavIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront, color: Color(0xFF1D62E0)),
            label: 'Cửa hàng',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite, color: Color(0xFF1D62E0)),
            label: 'Yêu thích',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: Color(0xFF1D62E0)),
            label: 'Tài khoản',
          ),
        ],
      ),
    );
  }

  Widget _buildStoreTab() {
    final filteredList = _filteredProducts;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final crossAxisCount = isLandscape ? 3 : 2;

    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Tìm sản phẩm...',
                  hintStyle:
                      TextStyle(color: Colors.grey.shade500, fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFFF1F3F6),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: const BorderSide(color: Color(0xFF1D62E0)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((category) {
                      final isSelected = _selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: FilterChip(
                          label: Text(category),
                          selected: isSelected,
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                          selectedColor: const Color(0xFF1D62E0),
                          backgroundColor: const Color(0xFFF1F3F6),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            fontSize: 13,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSelected
                                  ? const Color(0xFF1D62E0)
                                  : Colors.grey.shade300,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _buildGridContent(filteredList, crossAxisCount),
        ),
      ],
    );
  }

  Widget _buildGridContent(
      List<ProductItem> filteredList, int crossAxisCount) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Đang tải danh sách sản phẩm...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 56, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _fetchProductsFromApi,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    if (filteredList.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 8),
            Text(
              'Không tìm thấy sản phẩm phù hợp',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchProductsFromApi,
      child: GridView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: filteredList.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          mainAxisExtent: 290,
        ),
        itemBuilder: (context, index) {
          final item = filteredList[index];
          return ProductCard(
            title: item.title,
            imageUrl: item.imageUrls.first,
            discountPercent: item.discountPercent,
            rating: item.rating,
            reviewCount: item.reviewCount,
            currentPrice: item.currentPrice,
            originalPrice: item.originalPrice,
            onAddToCart: () => _addToCart(item),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailScreen(
                    title: item.title,
                    imageUrls: item.imageUrls,
                    rating: item.rating,
                    reviewCount: item.reviewCount,
                    currentPrice: item.currentPrice,
                    originalPrice: item.originalPrice,
                    discountPercent: item.discountPercent,
                    description: item.description,
                    onAddToCart: () => _addToCart(item),
                    onBuyNow: () {
                      _addToCart(item);
                      _openCartScreen();
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildAccountTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Colors.white,
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: const CircleAvatar(
              radius: 28,
              backgroundColor: Color(0xFF0F3460),
              child: Icon(Icons.person, color: Colors.white, size: 30),
            ),
            title: Text(
              widget.userName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            subtitle: Text(widget.userEmail),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: Colors.white,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.shopping_cart_outlined,
                    color: Color(0xFF1D62E0)),
                title: const Text('Giỏ hàng của tôi'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openCartScreen,
              ),
              const Divider(height: 1),
              ListTile(
                leading:
                    const Icon(Icons.lock_reset, color: Color(0xFF1D62E0)),
                title: const Text('Đổi mật khẩu'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const PasswordScreen(isChangePasswordMode: true),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('Đăng xuất',
                    style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const LoginScreen()),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}