import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_notifier.dart';
import '../providers/product_notifier.dart';
import '../widgets/cart.dart';
import 'account.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  int _selectedIndex = 0;
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  static const Color _headerPlum = Color(0xFF8B1E41);
  static const Color _selectedPurple = Color(0xFF7B1FA2);

 static const _categories = [
    {'label': 'Tất cả', 'icon': Icons.apps_rounded},
    {'label': 'Điện thoại', 'icon': Icons.smartphone_rounded},
    {'label': 'Laptop', 'icon': Icons.laptop_mac_rounded},
    {'label': 'Phụ kiện', 'icon': Icons.headphones_rounded},
    {'label': 'Đồng hồ', 'icon': Icons.watch_rounded},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthNotifier>().user;
    final productNotifier = context.watch<ProductNotifier>();

    if (_selectedIndex == 2) {
      return Scaffold(
        body: const AccountScreen(),
        bottomNavigationBar: _buildBottomNav(productNotifier),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFCF7F9),
      appBar: AppBar(
        backgroundColor: _headerPlum,
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: const Row(
          children: [
            Icon(Icons.shopping_bag_rounded, size: 22),
            SizedBox(width: 8),
            Text(
              'ShopEasy',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            tooltip: 'Tìm kiếm',
            onPressed: () => _searchFocusNode.requestFocus(),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                tooltip: 'Giỏ hàng',
                onPressed: () {
                  ScaffoldMessenger.of(context).clearSnackBars();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      content: Text(
                        'Giỏ hàng hiện có ${productNotifier.cartItems.length} sản phẩm',
                      ),
                      backgroundColor: _headerPlum,
                    ),
                  );
                },
              ),
              if (productNotifier.cartItems.isNotEmpty)
                Positioned(
                  top: 7,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFCA28),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${productNotifier.cartItems.length}',
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16, left: 4),
            child: GestureDetector(
              onTap: () => setState(() => _selectedIndex = 2),
              child: Container(
                padding: const EdgeInsets.all(1.5),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  radius: 15,
                  backgroundColor: const Color(0xFFF3ECEF),
                  backgroundImage: (user != null && user.image.isNotEmpty)
                      ? NetworkImage(user.image)
                      : null,
                  child: (user == null || user.image.isEmpty)
                      ? const Icon(
                          Icons.person,
                          color: _headerPlum,
                          size: 18,
                        )
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            children: [
              // Thanh tìm kiếm bo tròn thanh thoát
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (text) =>
                      context.read<ProductNotifier>().search(text),
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm điện thoại, laptop, phụ kiện...',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 14.5,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: _headerPlum,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              context.read<ProductNotifier>().search('');
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(color: Color(0xFFE8DCE1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(
                        color: _headerPlum,
                        width: 1.5,
                      ),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),

              // Dãy danh mục căn giữa & cuộn ngang mượt
              SizedBox(
                height: 46,
                child: Center(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: _categories.map((item) {
                        final label = item['label'] as String;
                        final icon = item['icon'] as IconData;
                        final isSelected =
                            productNotifier.selectedCategory == label;

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            avatar: isSelected
                                ? null
                                : Icon(
                                    icon,
                                    size: 16,
                                    color: _headerPlum,
                                  ),
                            label: Text(label),
                            selected: isSelected,
                            showCheckmark: true,
                            checkmarkColor: Colors.white,
                            selectedColor: _selectedPurple,
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            labelStyle: TextStyle(
                              color:
                                  isSelected ? Colors.white : Colors.black87,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              fontSize: 13.5,
                            ),
                            side: BorderSide(
                              color: isSelected
                                  ? _selectedPurple
                                  : const Color(0xFFDCD0D5),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            onSelected: (_) {
                              context
                                  .read<ProductNotifier>()
                                  .selectCategory(label);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Lưới sản phẩm Responsive
              Expanded(child: _buildBody(context, productNotifier)),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(productNotifier),
    );
  }

  Widget _buildBottomNav(ProductNotifier notifier) {
    final favCount = notifier.favoriteIds.length;

    return NavigationBar(
      selectedIndex: _selectedIndex,
      height: 68,
      backgroundColor: Colors.white,
      elevation: 3,
      indicatorColor: const Color(0xFFF1E4EE),
      onDestinationSelected: (index) {
        setState(() => _selectedIndex = index);
      },
      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded, color: _headerPlum),
          label: 'Trang chủ',
        ),
        NavigationDestination(
          icon: Badge(
            isLabelVisible: favCount > 0,
            label: Text('$favCount'),
            backgroundColor: _headerPlum,
            child: const Icon(Icons.favorite_border_rounded),
          ),
          selectedIcon: Badge(
            isLabelVisible: favCount > 0,
            label: Text('$favCount'),
            backgroundColor: _headerPlum,
            child: const Icon(Icons.favorite_rounded, color: _headerPlum),
          ),
          label: 'Yêu thích',
        ),
        const NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded, color: _headerPlum),
          label: 'Tài khoản',
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, ProductNotifier notifier) {
    if (notifier.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _headerPlum),
      );
    }

    if (notifier.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 10),
            Text(notifier.error!),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _headerPlum),
              onPressed: () => context.read<ProductNotifier>().loadProducts(),
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    final displayList = _selectedIndex == 1
        ? notifier.products
            .where((p) => notifier.favoriteIds.contains(p.id))
            .toList()
        : notifier.products;

    if (displayList.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _selectedIndex == 1
                  ? Icons.favorite_border_rounded
                  : Icons.search_off_rounded,
              size: 52,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 10),
            Text(
              _selectedIndex == 1
                  ? 'Chưa có sản phẩm yêu thích nào'
                  : 'Không tìm thấy sản phẩm phù hợp',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: _headerPlum,
      onRefresh: () => context.read<ProductNotifier>().loadProducts(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Tự động tính số cột đẹp theo độ rộng màn hình
          int crossAxisCount = 2;
          if (constraints.maxWidth >= 900) {
            crossAxisCount = 4;
          } else if (constraints.maxWidth >= 600) {
            crossAxisCount = 3;
          }

          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisExtent: 255, // Chiều cao cố định giúp card luôn cân đối
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: displayList.length,
            itemBuilder: (context, i) => ProductCard(product: displayList[i]),
          );
        },
      ),
    );
  }
}