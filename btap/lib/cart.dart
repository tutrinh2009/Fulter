import 'package:flutter/material.dart';

class CartItem {
  final String id;
  final String title;
  final String imageUrl;
  final int unitPrice; // Đơn giá dạng số nguyên (VNĐ) để tính toán chính xác
  int quantity;

  CartItem({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.unitPrice,
    this.quantity = 1,
  });
}

class CartScreen extends StatefulWidget {
  final List<CartItem> cartItems;
  final VoidCallback? onCartUpdated;

  const CartScreen({
    super.key,
    required this.cartItems,
    this.onCartUpdated,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // Định dạng số tiền sang chuẩn VNĐ (VD: 21990000 -> 21.990.000 ₫)
  String _formatCurrency(int amount) {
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

  // Tổng số lượng sản phẩm trong giỏ
  int get _totalItems =>
      widget.cartItems.fold(0, (sum, item) => sum + item.quantity);

  // Tạm tính
  int get _subtotal => widget.cartItems
      .fold(0, (sum, item) => sum + (item.unitPrice * item.quantity));

  // Phí vận chuyển: Đơn từ 500.000 đ thì miễn phí, dưới 500.000 đ phí 30.000 đ
  int get _shippingFee => (_subtotal == 0 || _subtotal >= 500000) ? 0 : 30000;

  // Tổng cộng
  int get _totalAmount => _subtotal + _shippingFee;

  // Xóa sản phẩm kèm SnackBar hoàn tác (Undo)
  void _removeItemWithUndo(int index) {
    final removedItem = widget.cartItems[index];
    setState(() {
      widget.cartItems.removeAt(index);
    });
    widget.onCartUpdated?.call();

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa "${removedItem.title}" khỏi giỏ hàng'),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Hoàn tác',
          textColor: Colors.amber,
          onPressed: () {
            setState(() {
              final insertIndex = index.clamp(0, widget.cartItems.length);
              widget.cartItems.insert(insertIndex, removedItem);
            });
            widget.onCartUpdated?.call();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3460),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Giỏ hàng ($_totalItems)',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),

      // 5. Giỏ rỗng thì hiện màn hình trống có nút "Tiếp tục mua sắm"
      body: widget.cartItems.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 80,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Giỏ hàng của bạn đang trống',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Hãy thêm sản phẩm vào giỏ để tiến hành mua sắm nhé!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1D62E0),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Tiếp tục mua sắm',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                // Danh sách sản phẩm trong giỏ dùng ListView.builder + Dismissible
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: widget.cartItems.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: Colors.grey.shade200,
                    ),
                    itemBuilder: (context, index) {
                      final item = widget.cartItems[index];
                      // 3. Vuốt sang trái để xóa nhanh, kèm nền đỏ và icon thùng rác
                      return Dismissible(
                        key: ValueKey(item.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red.shade600,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        onDismissed: (_) => _removeItemWithUndo(index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          // 1. Mỗi dòng gồm ảnh nhỏ, tên sản phẩm 2 dòng, đơn giá và bộ chọn số lượng
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Ảnh nhỏ
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  width: 68,
                                  height: 68,
                                  color: const Color(0xFFD8DEE9),
                                  child: Image.network(
                                    item.imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.image,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Tên sản phẩm 2 dòng & đơn giá + bộ chọn số lượng
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        height: 1.3,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Text(
                                          _formatCurrency(item.unitPrice),
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                        const Spacer(),

                                        // 2. Bộ chọn số lượng tăng giảm được, về 0 thì xóa sản phẩm khỏi giỏ
                                        Container(
                                          height: 30,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF4F6FA),
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            border: Border.all(
                                                color: Colors.grey.shade300),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              SizedBox(
                                                width: 30,
                                                height: 30,
                                                child: IconButton(
                                                  padding: EdgeInsets.zero,
                                                  iconSize: 16,
                                                  icon: const Icon(
                                                      Icons.remove),
                                                  onPressed: () {
                                                    if (item.quantity > 1) {
                                                      setState(() {
                                                        item.quantity--;
                                                      });
                                                      widget.onCartUpdated
                                                          ?.call();
                                                    } else {
                                                      _removeItemWithUndo(
                                                          index);
                                                    }
                                                  },
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8),
                                                child: Text(
                                                  '${item.quantity}',
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 30,
                                                height: 30,
                                                child: IconButton(
                                                  padding: EdgeInsets.zero,
                                                  iconSize: 16,
                                                  icon: const Icon(Icons.add),
                                                  onPressed: () {
                                                    setState(() {
                                                      item.quantity++;
                                                    });
                                                    widget.onCartUpdated
                                                        ?.call();
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // 4. Bảng tính tiền tự cập nhật & nút Thanh toán
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F4F9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Tạm tính',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade600),
                                  ),
                                  const Spacer(),
                                  Text(
                                    _formatCurrency(_subtotal),
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade700),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Text(
                                    'Phí vận chuyển',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade600),
                                  ),
                                  const Spacer(),
                                  Text(
                                    _shippingFee == 0
                                        ? 'Miễn phí'
                                        : _formatCurrency(_shippingFee),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: _shippingFee == 0
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      color: _shippingFee == 0
                                          ? Colors.green.shade700
                                          : Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                child: Divider(height: 1),
                              ),
                              Row(
                                children: [
                                  const Text(
                                    'Tổng cộng',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    _formatCurrency(_totalAmount),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: FilledButton(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Đặt hàng thành công'),
                                  content: Text(
                                      'Tổng thanh toán: ${_formatCurrency(_totalAmount)}'),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        setState(() {
                                          widget.cartItems.clear();
                                        });
                                        widget.onCartUpdated?.call();
                                      },
                                      child: const Text('Xong'),
                                    ),
                                  ],
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF1D62E0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Thanh toán',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}