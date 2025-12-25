import 'package:flutter/material.dart';
import 'package:uts_kelompok1/screens/account/user_screen.dart';
import 'package:uts_kelompok1/screens/cart/cart_screen.dart';
import 'package:uts_kelompok1/screens/catalog/categories_screen.dart';
import 'package:uts_kelompok1/screens/home/home_screen.dart';
import 'package:uts_kelompok1/screens/wishlist/wishlist_screen.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  static const Color _activeColor = Color(0xFF39B54A);
  static const Color _inactiveColor = Color(0xFFBDBDBD);
  static const String _profileImageUrl = 'https://i.pravatar.cc/150?img=1';

  const BottomNavBar({
    Key? key,
    required this.currentIndex,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                context,
                0,
              ),
              _buildNavItem(
                context,
                1,
              ),
              _buildNavItem(
                context,
                2,
              ),
              _buildNavItem(
                context,
                3,
              ),
              _buildNavItem(
                context,
                4,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
  ) {
    final isActive = currentIndex == index;
    final Color iconColor = isActive ? _activeColor : _inactiveColor;

    Widget iconWidget;

    switch (index) {
      case 0:
        iconWidget = Icon(
          isActive ? Icons.home : Icons.home_outlined,
          color: iconColor,
          size: 28,
        );
        break;
      case 1:
        iconWidget = Icon(
          Icons.compare_arrows,
          color: iconColor,
          size: 28,
        );
        break;
      case 2:
        iconWidget = Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              color: iconColor,
              size: 26,
            ),
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: _activeColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        );
        break;
      case 3:
        iconWidget = Icon(
          isActive ? Icons.favorite : Icons.favorite_border,
          color: iconColor,
          size: 26,
        );
        break;
      case 4:
        iconWidget = Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: iconColor, width: 2),
          ),
          child: ClipOval(
            child: Image.network(
              _profileImageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade200,
                  child: Icon(
                    Icons.person,
                    color: iconColor,
                    size: 20,
                  ),
                );
              },
            ),
          ),
        );
        break;
      default:
        iconWidget = Icon(Icons.circle, color: iconColor);
    }

    return GestureDetector(
      onTap: () => _handleNavigation(context, index),
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(child: iconWidget),
      ),
    );
  }

  void _handleNavigation(BuildContext context, int index) {
    // If already on the selected page, do nothing
    if (currentIndex == index) {
      return;
    }

    switch (index) {
      case 0:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
        break;
      case 1:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const CategoriesScreen()),
        );
        break;
      case 2:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const CartScreen()),
        );
        break;
      case 3:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const WishlistScreen()),
        );
        break;
      case 4:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const UserScreen()),
        );
        break;
    }
  }
}
