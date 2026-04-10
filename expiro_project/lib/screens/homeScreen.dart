import 'dart:convert';
import 'package:expiro_project/screens/profileScreen.dart';
import 'package:expiro_project/screens/settingScreen.dart';
import 'package:expiro_project/screens/statsScreen.dart';
import 'package:expiro_project/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../service/notification_service.dart';

enum ItemStatus { expired, soon, fresh }

enum ProductType {
  food, dairy, meat, vegetables, medicine, cosmetics, household, other
}

extension ProductTypeExt on ProductType {
  String get label {
    switch (this) {
      case ProductType.food:        return 'Food';
      case ProductType.dairy:       return 'Dairy';
      case ProductType.meat:        return 'Meat';
      case ProductType.vegetables:  return 'Vegetables';
      case ProductType.medicine:    return 'Medicine';
      case ProductType.cosmetics:   return 'Cosmetics';
      case ProductType.household:   return 'Household';
      case ProductType.other:       return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case ProductType.food:        return Icons.apple_outlined;
      case ProductType.dairy:       return Icons.water_drop_outlined;
      case ProductType.meat:        return Icons.set_meal_outlined;
      case ProductType.vegetables:  return Icons.eco_outlined;
      case ProductType.medicine:    return Icons.medication_outlined;
      case ProductType.cosmetics:   return Icons.auto_awesome_outlined;
      case ProductType.household:   return Icons.home_outlined;
      case ProductType.other:       return Icons.inventory_2_outlined;
    }
  }
}

class Item {
  final int id;
  final String name;
  final ProductType type;
  final DateTime expiryDate;
  final int quantity;

  Item({
    required this.id,
    required this.name,
    required this.type,
    required this.expiryDate,
    this.quantity = 1,
  });

  int get daysLeft {
    final now = DateTime.now();
    return expiryDate.difference(DateTime(now.year, now.month, now.day)).inDays;
  }

  ItemStatus get status {
    if (daysLeft < 0) return ItemStatus.expired;
    if (daysLeft <= 3) return ItemStatus.soon;
    return ItemStatus.fresh;
  }

  Color get statusColor {
    switch (status) {
      case ItemStatus.expired: return const Color(0xFFE53935);
      case ItemStatus.soon:    return const Color(0xFFFF7043);
      case ItemStatus.fresh:   return const Color(0xFF43A047);
    }
  }

  String get statusLabel {
    switch (status) {
      case ItemStatus.expired: return 'Expired';
      case ItemStatus.soon:    return 'Soon';
      case ItemStatus.fresh:   return 'Fresh';
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'type': type.index,
    'expiryDate': expiryDate.toIso8601String(), 'quantity': quantity,
  };

  factory Item.fromJson(Map<String, dynamic> json) => Item(
    id:         json['id'] as int,
    name:       json['name'] as String,
    type:       ProductType.values[json['type'] as int],
    expiryDate: DateTime.parse(json['expiryDate'] as String),
    quantity:   json['quantity'] as int? ?? 1,
  );
}

// ═════════════════════════════════════════════════════════════════════════════
// HomeScreen
// ═════════════════════════════════════════════════════════════════════════════

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  List<Item> _items = [];
  int _idCounter = 0;
  String _filter = 'All';
  bool _isLoading = true;
  bool _searchVisible = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  // ── Animation controllers ─────────────────────────────────
  late AnimationController _appBarController;
  late AnimationController _cardsController;
  late AnimationController _filterController;
  late AnimationController _listController;
  late AnimationController _navBarController;
  late AnimationController _searchAnim;

  late Animation<double> _appBarFade;
  late Animation<Offset> _appBarSlide;
  late List<Animation<double>> _cardFades;
  late List<Animation<double>> _cardScales;
  late List<Animation<Offset>> _cardSlides;
  late Animation<double> _filterFade;
  late Animation<Offset> _filterSlide;
  late Animation<double> _listFade;
  late Animation<double> _navBarFade;
  late Animation<Offset> _navBarSlide;
  late Animation<double> _searchFade;
  late Animation<Offset> _searchSlide;
  late Animation<double> _searchHeight;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    NotificationService().init();
    _loadItems().catchError((_) => setState(() => _isLoading = false));
  }

  void _setupAnimations() {
    _appBarController = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _appBarFade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _appBarController, curve: Curves.easeOut));
    _appBarSlide = Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero).animate(CurvedAnimation(parent: _appBarController, curve: Curves.easeOutCubic));

    _cardsController = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
    _cardFades = []; _cardScales = []; _cardSlides = [];
    for (int i = 0; i < 3; i++) {
      final s = i * 0.22, e = (s + 0.55).clamp(0.0, 1.0);
      _cardFades.add(Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _cardsController, curve: Interval(s, e, curve: Curves.easeOut))));
      _cardScales.add(Tween<double>(begin: 0.82, end: 1.0).animate(CurvedAnimation(parent: _cardsController, curve: Interval(s, e, curve: Curves.easeOutBack))));
      _cardSlides.add(Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(CurvedAnimation(parent: _cardsController, curve: Interval(s, e, curve: Curves.easeOutCubic))));
    }

    _filterController = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _filterFade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _filterController, curve: Curves.easeOut));
    _filterSlide = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(CurvedAnimation(parent: _filterController, curve: Curves.easeOutCubic));

    _listController = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _listFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _listController, curve: Curves.easeOut));

    _navBarController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _navBarFade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _navBarController, curve: Curves.easeOut));
    _navBarSlide = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: _navBarController, curve: Curves.easeOutCubic));

    _searchAnim   = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _searchFade   = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _searchAnim, curve: Curves.easeOut));
    _searchSlide  = Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero).animate(CurvedAnimation(parent: _searchAnim, curve: Curves.easeOutCubic));
    _searchHeight = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _searchAnim, curve: Curves.easeOutCubic));
  }

  Future<void> _playEntryAnimation() async {
    _appBarController.reset(); _cardsController.reset();
    _filterController.reset(); _listController.reset(); _navBarController.reset();
    await _appBarController.forward();
    _cardsController.forward();
    await Future.delayed(const Duration(milliseconds: 320));
    _filterController.forward();
    await Future.delayed(const Duration(milliseconds: 180));
    _listController.forward();
    await Future.delayed(const Duration(milliseconds: 120));
    _navBarController.forward();
  }

  void _toggleSearch() {
    setState(() => _searchVisible = !_searchVisible);
    if (_searchVisible) {
      _searchAnim.forward();
      Future.delayed(const Duration(milliseconds: 150), () => _searchFocus.requestFocus());
    } else {
      _searchAnim.reverse();
      _searchFocus.unfocus();
      setState(() { _searchQuery = ''; _searchController.clear(); });
    }
  }

  @override
  void dispose() {
    _appBarController.dispose(); _cardsController.dispose();
    _filterController.dispose(); _listController.dispose();
    _navBarController.dispose(); _searchAnim.dispose();
    _searchController.dispose(); _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _loadItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final itemsJson = prefs.getString('items');
      final idCounter = prefs.getInt('idCounter');
      if (itemsJson != null) {
        final decoded = jsonDecode(itemsJson) as List<dynamic>;
        setState(() {
          _items = decoded.map((e) => Item.fromJson(e as Map<String, dynamic>)).toList();
          _idCounter = idCounter ?? _items.length;
        });
      }
    } catch (e) { debugPrint('Error: $e'); }
    finally {
      setState(() => _isLoading = false);
      _playEntryAnimation();
    }
  }

  Future<void> _saveItems() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('items', jsonEncode(_items.map((e) => e.toJson()).toList()));
    await prefs.setInt('idCounter', _idCounter);
  }

  List<Item> get _filteredItems => _items.where((item) {
    final matchFilter = _filter == 'All'
        || (_filter == 'Expired' && item.status == ItemStatus.expired)
        || (_filter == 'Soon'    && item.status == ItemStatus.soon)
        || (_filter == 'Fresh'   && item.status == ItemStatus.fresh);
    final matchSearch = _searchQuery.isEmpty
        || item.name.toLowerCase().contains(_searchQuery.toLowerCase());
    return matchFilter && matchSearch;
  }).toList();

  int get totalCount   => _items.length;
  int get expiredCount => _items.where((e) => e.status == ItemStatus.expired).length;
  int get soonCount    => _items.where((e) => e.status == ItemStatus.soon).length;

  Future<void> _addItem(String name, ProductType type, DateTime expiry, int qty) async {
    final item = Item(id: _idCounter++, name: name, type: type, expiryDate: expiry, quantity: qty);
    setState(() => _items.add(item));
    await NotificationService().scheduleItemNotification(item);
    await _saveItems();
  }

  Future<void> _deleteItem(int id) async {
    await NotificationService().cancelItemNotification(id);
    setState(() => _items.removeWhere((e) => e.id == id));
    await _saveItems();
  }

  void _openAddSheet() {
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => AddItemSheet(onAdd: (n, t, d, q) => _addItem(n, t, d, q)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: c.scaffold,
        body: Center(child: CircularProgressIndicator(color: AppColors.purple)),
      );
    }

    final pages = [
      _buildHome(c),
      StatsScreen(items: _items),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: c.scaffold,
      body: pages[_currentIndex],
      bottomNavigationBar: SlideTransition(
        position: _navBarSlide,
        child: FadeTransition(
          opacity: _navBarFade,
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            backgroundColor: c.navBg,
            selectedItemColor: c.navSelected,
            unselectedItemColor: c.navUnselected,
            showUnselectedLabels: true,
            elevation: 8,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home_outlined),    activeIcon: Icon(Icons.home),      label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.bar_chart_outlined),activeIcon: Icon(Icons.bar_chart), label: 'Stats'),
              BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings),  label: 'Settings'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHome(AppColors c) {
    final items = _filteredItems;
    return SafeArea(
      child: Column(
        children: [
          // AppBar
          FadeTransition(
            opacity: _appBarFade,
            child: SlideTransition(
              position: _appBarSlide,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Expiro', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: c.textPrimary)),
                          Text('Never let things go to waste', style: TextStyle(fontSize: 12, color: c.textSecondary)),
                        ],
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: IconButton(
                        key: ValueKey(_searchVisible),
                        icon: Icon(_searchVisible ? Icons.close : Icons.search, color: c.textPrimary),
                        onPressed: _toggleSearch,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.person_outline, color: c.textPrimary),
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => ProfilePage(items: _items))),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Search bar
          SizeTransition(
            sizeFactor: _searchHeight,
            axisAlignment: -1,
            child: FadeTransition(
              opacity: _searchFade,
              child: SlideTransition(
                position: _searchSlide,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: c.shadow, blurRadius: 10, offset: const Offset(0, 3))],
                    ),
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocus,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      style: TextStyle(fontSize: 14, color: c.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Search items...',
                        hintStyle: TextStyle(color: c.textHint, fontSize: 14),
                        prefixIcon: Icon(Icons.search, color: c.textHint, size: 20),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? GestureDetector(
                            onTap: () => setState(() { _searchQuery = ''; _searchController.clear(); }),
                            child: Icon(Icons.cancel, color: c.textHint, size: 18))
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Stat cards
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildStatCard(c, 0, totalCount,   'Total Items',  [AppColors.purple, const Color(0xFF9B94FF)]),
                const SizedBox(width: 10),
                _buildStatCard(c, 1, soonCount,    'Expire Soon',  [AppColors.orange, const Color(0xFFFF9A80)]),
                const SizedBox(width: 10),
                _buildStatCard(c, 2, expiredCount, 'Expired',      [AppColors.red,    const Color(0xFFEF6A68)]),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Filter tabs
          if (!_searchVisible)
            FadeTransition(
              opacity: _filterFade,
              child: SlideTransition(
                position: _filterSlide,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: c.filterBg, borderRadius: BorderRadius.circular(30)),
                    child: Row(
                      children: ['All', 'Expired', 'Soon', 'Fresh'].map((f) {
                        final active = _filter == f;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _filter = f),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: active ? c.filterActive : Colors.transparent,
                                borderRadius: BorderRadius.circular(26),
                                boxShadow: active ? [BoxShadow(color: c.shadow, blurRadius: 4)] : [],
                              ),
                              child: Center(
                                child: Text(f, style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                                  color: active ? c.textPrimary : c.textSecondary,
                                )),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),

          if (!_searchVisible) const SizedBox(height: 10),
          if (_searchVisible)  const SizedBox(height: 4),

          // List
          Expanded(
            child: FadeTransition(
              opacity: _listFade,
              child: items.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(_searchQuery.isNotEmpty ? Icons.search_off_rounded : Icons.filter_alt_outlined,
                        size: 60, color: c.textHint),
                    const SizedBox(height: 12),
                    Text(
                      _searchQuery.isNotEmpty ? 'No results for "$_searchQuery"' : 'No items yet. Add your first item!',
                      style: TextStyle(color: c.textSecondary, fontSize: 14),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.length,
                itemBuilder: (_, i) => _buildItemCard(c, items[i], i),
              ),
            ),
          ),

          // Add button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: GestureDetector(
              onTap: _openAddSheet,
              child: Container(
                width: double.infinity, height: 54,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.purple, AppColors.teal],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.purple.withOpacity(0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text('Add Item',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(AppColors c, int index, int value, String label, List<Color> gradient) {
    return Expanded(
      child: FadeTransition(
        opacity: _cardFades[index],
        child: SlideTransition(
          position: _cardSlides[index],
          child: ScaleTransition(
            scale: _cardScales[index],
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: gradient),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: gradient[0].withOpacity(0.35), blurRadius: 14, offset: const Offset(0, 5))],
              ),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _cardsController,
                    builder: (_, __) => Text(
                      '${(_cardFades[index].value * value).round()}',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.white70)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItemCard(AppColors c, Item item, int index) {
    final daysText = item.daysLeft < 0
        ? 'Expired ${-item.daysLeft} day(s) ago'
        : item.daysLeft == 0 ? 'Expires today' : 'Expires in ${item.daysLeft} day(s)';

    return TweenAnimationBuilder<double>(
      key: ValueKey(item.id),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 350 + (index * 50).clamp(0, 350)),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 28 * (1 - v)), child: child)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: c.shadow, blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: item.statusColor.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
              child: Icon(item.type.icon, color: item.statusColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHighlightedName(c, item.name),
                  const SizedBox(height: 2),
                  Text(item.type.label, style: TextStyle(color: c.textSecondary, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(daysText, style: TextStyle(color: item.statusColor, fontSize: 12, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Row(children: [
                    Icon(Icons.layers_outlined, size: 12, color: c.textSecondary),
                    const SizedBox(width: 3),
                    Text('Qty: ${item.quantity}', style: TextStyle(color: c.textSecondary, fontSize: 11)),
                  ]),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: item.statusColor.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
              child: Text(item.statusLabel, style: TextStyle(color: item.statusColor, fontSize: 11, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _deleteItem(item.id),
              child: Icon(Icons.delete_outline, color: c.textSecondary, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighlightedName(AppColors c, String name) {
    if (_searchQuery.isEmpty) {
      return Text(name, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: c.textPrimary));
    }
    final lowerName  = name.toLowerCase();
    final lowerQuery = _searchQuery.toLowerCase();
    final matchIdx   = lowerName.indexOf(lowerQuery);
    if (matchIdx == -1) {
      return Text(name, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: c.textPrimary));
    }
    return RichText(
      text: TextSpan(
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: c.textPrimary),
        children: [
          if (matchIdx > 0) TextSpan(text: name.substring(0, matchIdx)),
          TextSpan(
            text: name.substring(matchIdx, matchIdx + _searchQuery.length),
            style: const TextStyle(backgroundColor: Color(0x306C63FF), color: AppColors.purple, fontWeight: FontWeight.bold),
          ),
          if (matchIdx + _searchQuery.length < name.length)
            TextSpan(text: name.substring(matchIdx + _searchQuery.length)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Add Item Sheet
// ─────────────────────────────────────────────

class AddItemSheet extends StatefulWidget {
  final void Function(String, ProductType, DateTime, int) onAdd;
  const AddItemSheet({super.key, required this.onAdd});
  @override
  State<AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<AddItemSheet> with SingleTickerProviderStateMixin {
  ProductType _selectedType = ProductType.food;
  final _nameCtrl  = TextEditingController();
  DateTime? _selectedDate;
  int _quantity = 1;
  final _formKey = GlobalKey<FormState>();
  late AnimationController _sheetCtrl;
  late Animation<double> _sheetFade;
  late Animation<Offset>  _sheetSlide;

  @override
  void initState() {
    super.initState();
    _sheetCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _sheetFade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _sheetCtrl, curve: Curves.easeOut));
    _sheetSlide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(CurvedAnimation(parent: _sheetCtrl, curve: Curves.easeOutCubic));
    _sheetCtrl.forward();
  }

  @override
  void dispose() { _nameCtrl.dispose(); _sheetCtrl.dispose(); super.dispose(); }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime(2000), lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: ColorScheme.fromSeed(seedColor: AppColors.purple)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select an expiration date')));
      return;
    }
    widget.onAdd(_nameCtrl.text.trim(), _selectedType, _selectedDate!, _quantity);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return FadeTransition(
      opacity: _sheetFade,
      child: SlideTransition(
        position: _sheetSlide,
        child: Container(
          decoration: BoxDecoration(color: c.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
          padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: c.border, borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Add New Item', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: c.textPrimary)),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(width: 30, height: 30,
                          decoration: BoxDecoration(color: c.cardAlt, shape: BoxShape.circle),
                          child: Icon(Icons.close, size: 16, color: c.textSecondary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Product Type', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.textPrimary)),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.88,
                    children: ProductType.values.map((type) {
                      final selected = _selectedType == type;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedType = type),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          decoration: BoxDecoration(
                            color: selected ? c.cardAlt : c.card,
                            border: Border.all(color: selected ? c.textPrimary : c.border, width: selected ? 1.5 : 1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Stack(
                            children: [
                              if (selected)
                                Positioned(top: 5, right: 5, child: Icon(Icons.check, size: 11, color: c.textSecondary)),
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(type.icon, size: 24, color: selected ? c.textPrimary : c.textSecondary),
                                    const SizedBox(height: 5),
                                    Text(type.label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: selected ? c.textPrimary : c.textSecondary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  Text('Item Name', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.textPrimary)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameCtrl,
                    style: TextStyle(color: c.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'e.g., Milk, Medicine, Face Cream',
                      hintStyle: TextStyle(color: c.textHint, fontSize: 14),
                      filled: true, fillColor: c.inputBg,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter item name' : null,
                  ),
                  const SizedBox(height: 14),
                  Text('Quantity', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.textPrimary)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(color: c.inputBg, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () { if (_quantity > 1) setState(() => _quantity--); },
                          child: Container(width: 32, height: 32,
                            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(8), border: Border.all(color: c.border)),
                            child: Icon(Icons.remove, size: 16, color: c.textPrimary),
                          ),
                        ),
                        Expanded(child: Center(child: Text('$_quantity', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.textPrimary)))),
                        GestureDetector(
                          onTap: () => setState(() => _quantity++),
                          child: Container(width: 32, height: 32,
                            decoration: BoxDecoration(color: c.textPrimary, borderRadius: BorderRadius.circular(8)),
                            child: Icon(Icons.add, size: 16, color: c.card),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('Expiration Date', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.textPrimary)),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(color: c.inputBg, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _selectedDate == null ? 'mm/dd/yyyy'
                                  : '${_selectedDate!.month.toString().padLeft(2,'0')}/${_selectedDate!.day.toString().padLeft(2,'0')}/${_selectedDate!.year}',
                              style: TextStyle(fontSize: 14, color: _selectedDate == null ? c.textHint : c.textPrimary),
                            ),
                          ),
                          Icon(Icons.calendar_today_outlined, color: c.textSecondary, size: 18),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity, height: 52,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.purple,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: const Text('Add Item', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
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
}