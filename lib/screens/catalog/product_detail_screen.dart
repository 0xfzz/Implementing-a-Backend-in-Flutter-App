import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  final String productName;
  final String price;
  final String imageUrl;
  final String category;

  const ProductDetailScreen({
    Key? key,
    required this.productId,
    required this.productName,
    required this.price,
    required this.imageUrl,
    this.category = 'FRUITS',
  }) : super(key: key);

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int quantity = 4;
  int selectedTab = 0; // 0: Description, 1: Review, 2: Discussion
  late final PageController _pageController;
  late final List<String> _galleryImages;
  int _currentPage = 0;
  static const String _loremParagraph =
      'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.';
  static const List<String> _discussionParagraphs = [
    'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Vivamus sed nisl ac enim porta consectetur. Suspendisse potenti. Proin non augue id ipsum molestie ornare. Integer viverra, urna vel posuere lacinia, tellus mi fermentum massa, a gravida leo lorem vitae nisl.',
    'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Integer dapibus porta risus, sit amet dignissim odio accumsan eget. Sed euismod, urna ut placerat varius, turpis tellus posuere lorem, non auctor justo ante et dui.',
    'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Praesent suscipit, dui eu maximus suscipit, risus libero tincidunt massa, et convallis mauris velit sit amet risus. Nulla facilisi. Maecenas sed dui vel orci bibendum gravida.',
  ];
  final List<Map<String, dynamic>> _reviews = const [
    {
      'name': 'James Logan',
      'date': '27 August 2020',
      'rating': 4.0,
      'review':
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nulla sagittis tellus ut turpis commodo.',
      'avatar': 'https://i.pravatar.cc/150?img=12',
    },
    {
      'name': 'Leo Tucker',
      'date': '15 June 2020',
      'rating': 4.0,
      'review':
          'Phasellus vel felis tellus. Mauris rutrum ligula nec dapibus feugiat. In vel dui ultricies, pulvinar nisl vitae, fringilla justo.',
      'avatar': 'https://i.pravatar.cc/150?img=16',
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _galleryImages = [
      widget.imageUrl,
      'https://images.unsplash.com/photo-1588167056543-39e4aa7af3bd?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1502741338009-cac2772e18bc?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=800&q=80',
    ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalPrice =
        (double.parse(widget.price.substring(1)) * quantity).toStringAsFixed(1);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Image Gallery Section
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.45,
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _pageController,
                        physics: const BouncingScrollPhysics(),
                        itemCount: _galleryImages.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentPage = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          final imageUrl = _galleryImages[index];
                          return Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) {
                                return child;
                              }
                              return Container(
                                color: Colors.grey[200],
                                alignment: Alignment.center,
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes !=
                                          null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                  color: const Color(0xFF6BBE3D),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[300],
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.image,
                                  size: 80,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          );
                        },
                      ),
                      // Top Buttons
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildCircleButton(
                                icon: Icons.arrow_back,
                                onTap: () => Navigator.pop(context),
                              ),
                              Row(
                                children: [
                                  Consumer<WishlistProvider>(
                                    builder: (context, wishlistProvider, child) {
                                      final authProvider = Provider.of<AuthProvider>(context, listen: false);
                                      final isInWishlist = wishlistProvider.isInWishlist(widget.productId);
                                      return _buildCircleButton(
                                        icon: isInWishlist ? Icons.favorite : Icons.favorite_border,
                                        iconColor: isInWishlist ? Colors.red : Colors.black,
                                        onTap: () async {
                                          if (authProvider.currentUser == null) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text('Please login to add to wishlist')),
                                            );
                                            return;
                                          }
                                          await wishlistProvider.toggleWishlist(
                                            userId: authProvider.currentUser!.$id,
                                            productId: widget.productId,
                                          );
                                          if (wishlistProvider.errorMessage != null) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text(wishlistProvider.errorMessage!)),
                                            );
                                          }
                                        },
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  _buildCircleButton(
                                    icon: Icons.share_outlined,
                                    onTap: () {
                                      // Share functionality placeholder
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Page Indicator
                      Positioned(
                        bottom: 28,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children:
                              List.generate(_galleryImages.length, (index) {
                            final isActive = index == _currentPage;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: isActive ? 32 : 20,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white
                                    .withOpacity(isActive ? 1 : 0.4),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                // Product Details Card
                Transform.translate(
                  offset: const Offset(0, -24),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, 0.08),
                          blurRadius: 20,
                          offset: Offset(0, -8),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 160),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.category,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF757575),
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.productName,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2C3E50),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                widget.price,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF6BBE3D),
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F5F5),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.remove,
                                        color: Color(0xFF2C3E50),
                                      ),
                                      onPressed: () {
                                        if (quantity > 1) {
                                          setState(() {
                                            quantity--;
                                          });
                                        }
                                      },
                                    ),
                                    Text(
                                      '$quantity',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2C3E50),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.add,
                                        color: Color(0xFF2C3E50),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          quantity++;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Color(0xFFFFA726),
                                size: 24,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                '4.5',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2C3E50),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                '(128 reviews)',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF9E9E9E),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  _buildAvatar(
                                      'https://i.pravatar.cc/150?img=1'),
                                  Positioned(
                                    left: 20,
                                    child: _buildAvatar(
                                        'https://i.pravatar.cc/150?img=2'),
                                  ),
                                  Positioned(
                                    left: 40,
                                    child: _buildAvatar(
                                        'https://i.pravatar.cc/150?img=3'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              _buildTab('Description', 0),
                              const SizedBox(width: 24),
                              _buildTab('Review', 1),
                              const SizedBox(width: 24),
                              _buildTab('Disscussion', 2),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildTabContent(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Bottom Buttons
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    // Favorite Button
                    Consumer<WishlistProvider>(
                      builder: (context, wishlistProvider, child) {
                        final authProvider = Provider.of<AuthProvider>(context, listen: false);
                        final isInWishlist = wishlistProvider.isInWishlist(widget.productId);
                        return Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: isInWishlist ? const Color(0xFFFF1744) : const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: isInWishlist ? [
                              BoxShadow(
                                color: const Color(0xFFFF1744).withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ] : null,
                          ),
                          child: IconButton(
                            icon: Icon(
                              isInWishlist ? Icons.favorite : Icons.favorite_border,
                              color: isInWishlist ? Colors.white : const Color(0xFF2C3E50),
                              size: 28,
                            ),
                            onPressed: () async {
                              if (authProvider.currentUser == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Please login to add to wishlist')),
                                );
                                return;
                              }
                              await wishlistProvider.toggleWishlist(
                                userId: authProvider.currentUser!.$id,
                                productId: widget.productId,
                              );
                              if (wishlistProvider.errorMessage != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(wishlistProvider.errorMessage!)),
                                );
                              }
                            },
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 16),
                    // Add to Cart Button
                    Expanded(
                      child: Consumer2<AuthProvider, CartProvider>(
                        builder: (context, auth, cart, child) {
                          return Container(
                            height: 64,
                            decoration: BoxDecoration(
                              color: const Color(0xFF6BBE3D),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF6BBE3D).withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () async {
                                  if (!auth.isAuthenticated) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Please login to add items to cart'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                    return;
                                  }

                                  if (cart.isLoading) return;

                                  final success = await cart.addToCart(
                                    userId: auth.currentUser!.$id,
                                    productId: widget.productId,
                                    price: double.parse(widget.price.substring(1)),
                                    quantity: quantity,
                                  );

                                  if (success && mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Added to cart successfully!'),
                                        backgroundColor: Color(0xFF6BBE3D),
                                      ),
                                    );
                                    Navigator.pushNamed(context, '/cart');
                                  } else if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(cart.errorMessage ?? 'Failed to add to cart'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                                borderRadius: BorderRadius.circular(16),
                                child: Center(
                                  child: cart.isLoading
                                      ? const CircularProgressIndicator(color: Colors.white)
                                      : Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Text(
                                              'ADD TO CART',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '\$$totalPrice',
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    switch (selectedTab) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < 4; i++)
              Padding(
                padding: EdgeInsets.only(bottom: i == 3 ? 0 : 18),
                child: Text(
                  _loremParagraph,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF757575),
                    height: 1.6,
                  ),
                ),
              ),
            const SizedBox(height: 100),
          ],
        );
      case 1:
        return Column(
          children: [
            for (final review in _reviews) ...[
              _buildReviewItem(review),
              if (review != _reviews.last)
                const Divider(
                  height: 28,
                  thickness: 1,
                  color: Color(0xFFEAEAEA),
                ),
            ],
            const SizedBox(height: 100),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final paragraph in _discussionParagraphs) ...[
              Text(
                paragraph,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF757575),
                  height: 1.6,
                ),
              ),
              if (paragraph != _discussionParagraphs.last)
                const SizedBox(height: 18),
            ],
            const SizedBox(height: 100),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildReviewItem(Map<String, dynamic> review) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Image.network(
              review['avatar'] as String,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 52,
                  height: 52,
                  color: Colors.grey.shade200,
                  alignment: Alignment.center,
                  child: const Icon(Icons.person, color: Color(0xFF9E9E9E)),
                );
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review['name'] as String,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                    ),
                    _buildRatingStars(review['rating'] as double),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  review['date'] as String,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9E9E9E),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  review['review'] as String,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF757575),
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingStars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        IconData icon;
        if (rating >= starValue) {
          icon = Icons.star;
        } else if (rating > starValue - 1 && rating < starValue) {
          icon = Icons.star_half;
        } else {
          icon = Icons.star_border;
        }
        return Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Icon(
            icon,
            size: 18,
            color: const Color(0xFFFFA726),
          ),
        );
      }),
    );
  }

  Widget _buildCircleButton(
      {required IconData icon, required VoidCallback onTap, Color? iconColor}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: iconColor ?? const Color(0xFF2C3E50)),
        onPressed: onTap,
      ),
    );
  }

  Widget _buildAvatar(String url) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        image: DecorationImage(
          image: NetworkImage(url),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = index;
        });
      },
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected
                  ? const Color(0xFF2C3E50)
                  : const Color(0xFF9E9E9E),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 3,
            width: title.length * 8.0,
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF6BBE3D) : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
