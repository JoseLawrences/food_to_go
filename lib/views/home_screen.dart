
import 'package:flutter/material.dart';

import '../models/food_item.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../viewmodels/food_to_go_viewmodel.dart';
import '../widgets/low_fi_card.dart';
import '../views/manage_outlets_screen.dart';

import 'account_screen.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import 'menu_screen.dart';
import 'tickets_screen.dart';

class HomeScreen extends StatefulWidget {
  final FoodToGoViewModel viewModel;
  final UserProfile profile;

  const HomeScreen({
    super.key,
    required this.viewModel,
    required this.profile,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CartScreen(
          viewModel: widget.viewModel,
        ),
      ),
    );
  }

  void _openMenu(String outlet) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MenuScreen(
          viewModel: widget.viewModel,
          outlet: outlet,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildDashboard(),
      FavoritesScreen(viewModel: widget.viewModel),
      TicketsScreen(viewModel: widget.viewModel),
      AccountScreen(viewModel: widget.viewModel),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'My Tickets',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle_outlined),
            activeIcon: Icon(Icons.account_circle),
            label: 'My Account',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FOOD TO GO',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          AnimatedBuilder(
            animation: widget.viewModel,
            builder: (context, child) {
              return TextButton.icon(
                onPressed: _openCart,
                icon: const Icon(Icons.shopping_cart_outlined),
                label: Text(
                  'Cart (${widget.viewModel.cartCount})',
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().logout();
            },
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: widget.viewModel,
        builder: (context, child) {
          final profile =
              widget.viewModel.profile ?? widget.profile;

          final bestSellers =
              widget.viewModel.bestSellerFoods;

          final favorites =
              widget.viewModel.favoriteFoods.take(3).toList();

          final outlets = widget.viewModel.outlets;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // USER PROFILE GREETING

                Row(
                  children: [
                    CircleAvatar(
                      radius: 25,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      backgroundImage: profile.photoUrl.isNotEmpty
                          ? NetworkImage(profile.photoUrl)
                          : null,
                      child: profile.photoUrl.isEmpty
                          ? const Icon(
                              Icons.person,
                              size: 28,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, ${profile.displayName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Choose your food and order ahead.',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // STAFF MANAGEMENT

                if (profile.isStaff) ...[
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.store),
                      label: const Text('Manage Outlets'),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ManageOutletsScreen(
                              viewModel: widget.viewModel,
                              profile: profile,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // BEST SELLERS

                _sectionTitle('BEST SELLERS'),

                const SizedBox(height: 4),

                Text(
                  'Top 3 popular food based on recorded orders.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),

                const SizedBox(height: 10),

                if (bestSellers.isEmpty)
                  const _EmptySectionText(
                    text:
                        'Popular foods will appear after orders are placed.',
                  )
                else
                  _FoodMiniList(
                    foods: bestSellers,
                    onTap: (food) => _openMenu(food.outlet),
                    showPopularity: true,
                  ),

                const SizedBox(height: 22),

                // FIRST THREE FAVORITES

                _sectionTitle('YOUR FIRST 3 FAVORITES'),

                const SizedBox(height: 10),

                if (favorites.isEmpty)
                  const _EmptySectionText(
                    text:
                        'Add foods to Favorites to see them here.',
                  )
                else
                  _FoodMiniList(
                    foods: favorites,
                    onTap: (food) => _openMenu(food.outlet),
                  ),

                const SizedBox(height: 22),

                // AVAILABLE OUTLETS

                _sectionTitle('AVAILABLE OUTLETS'),

                const SizedBox(height: 10),

                if (outlets.isEmpty)
                  const _EmptySectionText(
                    text: 'No outlets available yet.',
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns =
                          constraints.maxWidth >= 600 ? 3 : 2;

                      return GridView.builder(
                        shrinkWrap: true,
                        physics:
                            const NeverScrollableScrollPhysics(),
                        itemCount: outlets.length,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 1.42,
                        ),
                        itemBuilder: (context, index) {
                          final outlet = outlets[index];

                          return LowFiCard(
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.storefront_outlined,
                                      size: 19,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        outlet,
                                        maxLines: 1,
                                        overflow:
                                            TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  '${widget.viewModel.foodsForOutlet(outlet).length} menu items',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall,
                                ),

                                const SizedBox(height: 7),

                                SizedBox(
                                  height: 32,
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    onPressed: () =>
                                        _openMenu(outlet),
                                    style:
                                        OutlinedButton.styleFrom(
                                      padding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      visualDensity:
                                          VisualDensity.compact,
                                    ),
                                    child: const Text(
                                      'View Menu',
                                      style: TextStyle(
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.3,
      ),
    );
  }
}

// EMPTY SECTION

class _EmptySectionText extends StatelessWidget {
  final String text;

  const _EmptySectionText({
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        text,
        style: TextStyle(
          color: Theme.of(context)
              .colorScheme
              .onSurfaceVariant,
        ),
      ),
    );
  }
}

// BEST SELLER AND FAVORITE FOOD CARDS

class _FoodMiniList extends StatelessWidget {
  final List<FoodItem> foods;
  final ValueChanged<FoodItem> onTap;
  final bool showPopularity;

  const _FoodMiniList({
    required this.foods,
    required this.onTap,
    this.showPopularity = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: foods.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final food = foods[index];

          return SizedBox(
            width: 190,
            child: InkWell(
              onTap: () => onTap(food),
              child: LowFiCard(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      food.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      food.outlet,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      showPopularity
                          ? '${food.orderCount} orders  •  PHP ${food.price.toStringAsFixed(2)}'
                          : 'PHP ${food.price.toStringAsFixed(2)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
