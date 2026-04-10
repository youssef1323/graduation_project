import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'homeScreen.dart';
import 'login_screen.dart';
import 'settingScreen.dart';

// ═════════════════════════════════════════════════════════════════════════════
// ProfilePage  —  receives real items from HomeScreen
// ═════════════════════════════════════════════════════════════════════════════

class ProfilePage extends StatefulWidget {
  final List<Item> items; // ← real data from HomeScreen

  const ProfilePage({super.key, required this.items});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with TickerProviderStateMixin {

  // ── User data (SharedPreferences) ────────────────────────
  String _userName  = 'Your Name';
  String _userEmail = 'your@email.com';
  bool   _loadingProfile = true;

  // ── Animation controllers ─────────────────────────────────
  late AnimationController _headerCtrl;
  late AnimationController _avatarCtrl;
  late AnimationController _statsCtrl;
  late AnimationController _listCtrl;
  late AnimationController _settingsCtrl;

  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  late Animation<double> _avatarScale;
  late Animation<double> _avatarFade;

  late List<Animation<double>> _statFades;
  late List<Animation<double>> _statScales;
  late List<Animation<Offset>> _statSlides;

  late Animation<double> _listFade;
  late Animation<double> _settingsFade;
  late Animation<Offset> _settingsSlide;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadProfile();
  }

  // ── Setup animations ──────────────────────────────────────
  void _setupAnimations() {
    _headerCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
    _headerFade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut));
    _headerSlide =
        Tween<Offset>(begin: const Offset(0, -0.4), end: Offset.zero).animate(
            CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOutCubic));

    _avatarCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _avatarScale = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _avatarCtrl, curve: Curves.elasticOut));
    _avatarFade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
            parent: _avatarCtrl,
            curve: const Interval(0.0, 0.4, curve: Curves.easeOut)));

    // 2 stat cards
    _statsCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _statFades  = [];
    _statScales = [];
    _statSlides = [];
    for (int i = 0; i < 2; i++) {
      final start = i * 0.3;
      final end   = (start + 0.6).clamp(0.0, 1.0);
      _statFades.add(Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
          parent: _statsCtrl,
          curve: Interval(start, end, curve: Curves.easeOut))));
      _statScales.add(Tween<double>(begin: 0.82, end: 1.0).animate(
          CurvedAnimation(
              parent: _statsCtrl,
              curve: Interval(start, end, curve: Curves.easeOutBack))));
      _statSlides.add(
          Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(
              CurvedAnimation(
                  parent: _statsCtrl,
                  curve: Interval(start, end, curve: Curves.easeOutCubic))));
    }

    _listCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _listFade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _listCtrl, curve: Curves.easeOut));

    _settingsCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _settingsFade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _settingsCtrl, curve: Curves.easeOut));
    _settingsSlide =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
            CurvedAnimation(
                parent: _settingsCtrl, curve: Curves.easeOutCubic));
  }

  // ── Load name/email from SharedPreferences ────────────────
  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName     = prefs.getString('profile_name')  ?? 'Your Name';
      _userEmail    = prefs.getString('profile_email') ?? 'your@email.com';
      _loadingProfile = false;
    });
    _playSequence();
  }

  Future<void> _playSequence() async {
    await _headerCtrl.forward();
    _avatarCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    _statsCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 250));
    _listCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 150));
    _settingsCtrl.forward();
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    _avatarCtrl.dispose();
    _statsCtrl.dispose();
    _listCtrl.dispose();
    _settingsCtrl.dispose();
    super.dispose();
  }

  // ── Computed stats from real items ────────────────────────
  int get _totalItems   => widget.items.length;
  int get _expiringSoon =>
      widget.items.where((i) => i.status == ItemStatus.soon).length;

  List<Item> get _expiringSoonItems => widget.items
      .where((i) => i.status == ItemStatus.soon || i.status == ItemStatus.expired)
      .toList()
    ..sort((a, b) => a.daysLeft.compareTo(b.daysLeft));

  // ── Edit Profile Sheet ────────────────────────────────────
  void _openEditProfile() {
    final nameCtrl  = TextEditingController(text: _userName);
    final emailCtrl = TextEditingController(text: _userEmail);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditProfileSheet(
        nameController:  nameCtrl,
        emailController: emailCtrl,
        onSave: (name, email) async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('profile_name',  name);
          await prefs.setString('profile_email', email);
          setState(() {
            _userName  = name;
            _userEmail = email;
          });
        },
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (_loadingProfile) {
      return const Scaffold(
        backgroundColor: Color(0xFF001B30),
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    final soonItems = _expiringSoonItems.take(5).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF001B30),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────
            FadeTransition(
              opacity: _headerFade,
              child: SlideTransition(
                position: _headerSlide,
                child: _buildHeader(),
              ),
            ),

            // ── Avatar + Name ─────────────────────────────
            FadeTransition(
              opacity: _avatarFade,
              child: ScaleTransition(
                scale: _avatarScale,
                child: _buildUserInfo(),
              ),
            ),

            // ── Stats Row ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _animatedStatCard(
                    index: 0,
                    value: _totalItems,
                    label: 'All Items',
                    icon: Icons.notifications_outlined,
                    color: const Color(0xFF6C63FF),
                  ),
                  const SizedBox(width: 7),
                  _animatedStatCard(
                    index: 1,
                    value: _expiringSoon,
                    label: 'Expiring Soon',
                    icon: Icons.warning_amber_rounded,
                    color: const Color(0xFFFF6B6B),
                  ),
                ],
              ),
            ),

            // ── Expiring Soon List ────────────────────────
            FadeTransition(
              opacity: _listFade,
              child: _buildExpiringSoonSection(soonItems),
            ),

            // ── Settings ──────────────────────────────────
            FadeTransition(
              opacity: _settingsFade,
              child: SlideTransition(
                position: _settingsSlide,
                child: _buildSettingsSection(),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────
  Widget _buildHeader() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new,
                    color: Colors.white, size: 16),
              ),
            ),
            const Text('Profile',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            const SizedBox(width: 36),
          ],
        ),
      ),
    );
  }

  // ── User Info ─────────────────────────────────────────────
  Widget _buildUserInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Container(
            width: 88, height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF3ECFCF)]),
              border: Border.all(color: const Color(0xFF1A1A2E), width: 3),
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 14),
          Text(_userName,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(_userEmail,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.45), fontSize: 13)),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _openEditProfile,
            icon: const Icon(Icons.edit_outlined,
                size: 14, color: Color(0xFF6C63FF)),
            label: const Text('Edit Profile',
                style: TextStyle(color: Color(0xFF6C63FF), fontSize: 13)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF6C63FF), width: 1),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }

  // ── Animated stat card ────────────────────────────────────
  Widget _animatedStatCard({
    required int index,
    required int value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: FadeTransition(
        opacity: _statFades[index],
        child: SlideTransition(
          position: _statSlides[index],
          child: ScaleTransition(
            scale: _statScales[index],
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Animated counter
                      AnimatedBuilder(
                        animation: _statsCtrl,
                        builder: (_, __) {
                          final displayed =
                          (_statFades[index].value * value).round();
                          return Text('$displayed',
                              style: TextStyle(
                                  color: color,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold));
                        },
                      ),
                      Text(label,
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.45),
                              fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Expiring Soon Section (real items) ────────────────────
  Widget _buildExpiringSoonSection(List<Item> items) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time_filled,
                  color: Color(0xFFFF6B6B), size: 18),
              const SizedBox(width: 5),
              const Text('Expiring Soon',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600)),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Text('See all',
                    style:
                    TextStyle(color: Color(0xFF6C63FF), fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline,
                      color: Color(0xFF3ECFCF), size: 20),
                  const SizedBox(width: 12),
                  Text('All items are fresh!',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 14)),
                ],
              ),
            )
          else
            ...items.asMap().entries.map((e) =>
                _buildItemTile(e.value, e.key)),
        ],
      ),
    );
  }

  Widget _buildItemTile(Item item, int index) {
    final days = item.daysLeft;
    final Color urgencyColor = days < 0
        ? const Color(0xFFFF6B6B)
        : days <= 2
        ? const Color(0xFFFF6B6B)
        : days <= 5
        ? const Color(0xFFFFB347)
        : const Color(0xFF3ECFCF);

    final String daysLabel = days < 0
        ? 'Expired!'
        : days == 0
        ? 'Today!'
        : days == 1
        ? '1 day left'
        : '$days days left';

    return TweenAnimationBuilder<double>(
      key: ValueKey(item.id),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + (index * 60).clamp(0, 300)),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: child),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: urgencyColor.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: urgencyColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item.type.icon, color: urgencyColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500)),
                  Text(item.type.label,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 11)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: urgencyColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(daysLabel,
                  style: TextStyle(
                      color: urgencyColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Settings Section ──────────────────────────────────────
  Widget _buildSettingsSection() {
    final settings = [
      {
        'icon': Icons.notifications_outlined,
        'label': 'Notification Settings',
        'color': const Color(0xFF6C63FF),
      },
      {
        'icon': Icons.palette_outlined,
        'label': 'Appearance',
        'color': const Color(0xFF3ECFCF),
      },
      {
        'icon': Icons.backup_outlined,
        'label': 'Backup & Restore',
        'color': const Color(0xFFFFB347),
      },
      {
        'icon': Icons.logout,
        'label': 'Log Out',
        'color': const Color(0xFFFF6B6B),
      },
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Settings',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: Column(
              children: List.generate(settings.length, (i) {
                final s      = settings[i];
                final isLast = i == settings.length - 1;
                final color  = s['color'] as Color;
                final label  = s['label'] as String;

                return Column(
                  children: [
                    _SettingsTileAnimated(
                      icon:  s['icon'] as IconData,
                      label: label,
                      color: color,
                      index: i,
                      onTap: () {
                        if (label == 'Log Out') {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => LoginScreen()),
                                (route) => false,
                          );
                        } else {
                          Navigator.push(context,
                              MaterialPageRoute(
                                  builder: (_) => const SettingsScreen()));
                        }
                      },
                    ),
                    if (!isLast)
                      Divider(
                          height: 1,
                          color: Colors.white.withOpacity(0.06),
                          indent: 60),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Animated settings tile with press effect ──────────────
class _SettingsTileAnimated extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final int index;
  final VoidCallback onTap;

  const _SettingsTileAnimated({
    required this.icon,
    required this.label,
    required this.color,
    required this.index,
    required this.onTap,
  });

  @override
  State<_SettingsTileAnimated> createState() => _SettingsTileAnimatedState();
}

class _SettingsTileAnimatedState extends State<_SettingsTileAnimated>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressCtrl;
  late Animation<double> _pressScale;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100));
    _pressScale = Tween<double>(begin: 1.0, end: 0.97).animate(
        CurvedAnimation(parent: _pressCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLogout = widget.label == 'Log Out';
    return GestureDetector(
      onTapDown:  (_) => _pressCtrl.forward(),
      onTapUp:    (_) { _pressCtrl.reverse(); widget.onTap(); },
      onTapCancel: () => _pressCtrl.reverse(),
      child: ScaleTransition(
        scale: _pressScale,
        child: ListTile(
          leading: Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: widget.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(widget.icon, color: widget.color, size: 18),
          ),
          title: Text(widget.label,
              style: TextStyle(
                  color: isLogout ? const Color(0xFFFF6B6B) : Colors.white,
                  fontSize: 14)),
          trailing: !isLogout
              ? Icon(Icons.chevron_right,
              color: Colors.white.withOpacity(0.25), size: 20)
              : null,
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// Edit Profile Sheet
// ═════════════════════════════════════════════════════════════════════════════

class _EditProfileSheet extends StatefulWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;
  final void Function(String name, String email) onSave;

  const _EditProfileSheet({
    required this.nameController,
    required this.emailController,
    required this.onSave,
  });

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _sheetCtrl;
  late Animation<double> _sheetFade;
  late Animation<Offset> _sheetSlide;

  @override
  void initState() {
    super.initState();
    _sheetCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
    _sheetFade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _sheetCtrl, curve: Curves.easeOut));
    _sheetSlide =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
            CurvedAnimation(parent: _sheetCtrl, curve: Curves.easeOutCubic));
    _sheetCtrl.forward();
  }

  @override
  void dispose() {
    _sheetCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name  = widget.nameController.text.trim();
    final email = widget.emailController.text.trim();
    if (name.isEmpty) return;
    widget.onSave(name, email);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return FadeTransition(
      opacity: _sheetFade,
      child: SlideTransition(
        position: _sheetSlide,
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0D2137),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Edit Profile',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          shape: BoxShape.circle),
                      child: const Icon(Icons.close,
                          size: 14, color: Colors.white54),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Name field
              Text('Name',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.6), fontSize: 12)),
              const SizedBox(height: 6),
              _darkField(widget.nameController, 'Your name', Icons.person_outline),
              const SizedBox(height: 16),

              // Email field
              Text('Email',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.6), fontSize: 12)),
              const SizedBox(height: 6),
              _darkField(widget.emailController, 'your@email.com',
                  Icons.email_outlined,
                  inputType: TextInputType.emailAddress),
              const SizedBox(height: 24),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: const Text('Save Changes',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _darkField(
      TextEditingController ctrl,
      String hint,
      IconData icon, {
        TextInputType inputType = TextInputType.text,
      }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: inputType,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle:
          TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
          prefixIcon:
          Icon(icon, color: Colors.white.withOpacity(0.4), size: 18),
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}