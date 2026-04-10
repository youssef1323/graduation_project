import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';

class SettingScreen extends StatelessWidget {
     const SettingScreen({super.key});

     @override
     Widget build(BuildContext context) => const SettingsScreen();
}

class SettingsScreen extends StatefulWidget {
     const SettingsScreen({super.key});

     @override
     State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
     bool   _darkMode             = false;
     bool   _notificationsEnabled = true;
     String _selectedDays         = '3 days';

     final List<String> _dayOptions = [
          '1 day', '2 days', '3 days', '5 days', '7 days',
     ];

     // ── Animation controllers ─────────────────────────────────
     late AnimationController _headerCtrl;
     late AnimationController _sectionsCtrl;

     late Animation<double> _headerFade;
     late Animation<Offset> _headerSlide;

     late List<Animation<double>> _sectionFades;
     late List<Animation<Offset>> _sectionSlides;
     late List<Animation<double>> _sectionScales;

     @override
     void initState() {
          super.initState();
          _setupAnimations();
          _loadPrefs();
     }

     void _setupAnimations() {
          _headerCtrl = AnimationController(
              vsync: this, duration: const Duration(milliseconds: 350));
          _headerFade = Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut));
          _headerSlide =
              Tween<Offset>(begin: const Offset(0, -0.4), end: Offset.zero).animate(
                  CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOutCubic));

          _sectionsCtrl = AnimationController(
              vsync: this, duration: const Duration(milliseconds: 800));
          _sectionFades  = [];
          _sectionSlides = [];
          _sectionScales = [];

          for (int i = 0; i < 5; i++) {
               final start = i * 0.16;
               final end   = (start + 0.50).clamp(0.0, 1.0);
               _sectionFades.add(Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
                   parent: _sectionsCtrl,
                   curve: Interval(start, end, curve: Curves.easeOut))));
               _sectionSlides.add(
                   Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero)
                       .animate(CurvedAnimation(
                       parent: _sectionsCtrl,
                       curve: Interval(start, end, curve: Curves.easeOutCubic))));
               _sectionScales.add(Tween<double>(begin: 0.94, end: 1.0).animate(
                   CurvedAnimation(
                       parent: _sectionsCtrl,
                       curve: Interval(start, end, curve: Curves.easeOut))));
          }
     }

     Future<void> _loadPrefs() async {
          final prefs = await SharedPreferences.getInstance();
          setState(() {
               _darkMode             = prefs.getBool('dark_mode')              ?? false;
               _notificationsEnabled = prefs.getBool('notifications_enabled')  ?? true;
               _selectedDays         = prefs.getString('notify_days')          ?? '3 days';
          });
          _playSequence();
     }

     Future<void> _playSequence() async {
          await _headerCtrl.forward();
          await Future.delayed(const Duration(milliseconds: 60));
          _sectionsCtrl.forward();
     }

     // ── Dark mode toggle ──────────────────────────────────────
     Future<void> _toggleDarkMode(bool val) async {
          setState(() => _darkMode = val);
          // Tell MyApp to switch theme globally
          MyApp.of(context).setTheme(val);
     }

     // ── Notifications toggle ──────────────────────────────────
     Future<void> _toggleNotifications(bool val) async {
          setState(() => _notificationsEnabled = val);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('notifications_enabled', val);
     }

     // ── Notify days ───────────────────────────────────────────
     Future<void> _setNotifyDays(String val) async {
          setState(() => _selectedDays = val);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('notify_days', val);
     }

     @override
     void dispose() {
          _headerCtrl.dispose();
          _sectionsCtrl.dispose();
          super.dispose();
     }

     // ── Dialogs ───────────────────────────────────────────────
     void _showExportDialog() {
          showDialog(
               context: context,
               builder: (_) => AlertDialog(
                    title: const Text('Export Data'),
                    content: const Text('Your data has been exported successfully.'),
                    actions: [
                         TextButton(
                             onPressed: () => Navigator.pop(context),
                             child: const Text('OK')),
                    ],
               ),
          );
     }

     void _showClearDialog() {
          showDialog(
               context: context,
               builder: (_) => AlertDialog(
                    title: const Text('Clear All Items'),
                    content: const Text(
                        'Are you sure you want to clear all items? This action cannot be undone.'),
                    actions: [
                         TextButton(
                             onPressed: () => Navigator.pop(context),
                             child: const Text('Cancel')),
                         TextButton(
                             onPressed: () => Navigator.pop(context),
                             style: TextButton.styleFrom(foregroundColor: Colors.red),
                             child: const Text('Clear')),
                    ],
               ),
          );
     }

     // ── Animated section wrapper ──────────────────────────────
     Widget _animated(int i, Widget child) => FadeTransition(
          opacity: _sectionFades[i],
          child: SlideTransition(
               position: _sectionSlides[i],
               child: ScaleTransition(scale: _sectionScales[i], child: child),
          ),
     );

     // ── Build ─────────────────────────────────────────────────
     @override
     Widget build(BuildContext context) {
          final isDark   = Theme.of(context).brightness == Brightness.dark;
          final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
          final borderColor =
          isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE0E0E0);
          final bgColor =
          isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F5);
          final textColor    = isDark ? Colors.white       : Colors.black87;
          final subtextColor = isDark ? Colors.white54     : Colors.black54;

          return Scaffold(
               backgroundColor: bgColor,
               body: SafeArea(
                    child: SingleChildScrollView(
                         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                         child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                   // ── Header ──────────────────────────────────────
                                   FadeTransition(
                                        opacity: _headerFade,
                                        child: SlideTransition(
                                             position: _headerSlide,
                                             child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                       Text('Settings',
                                                           style: TextStyle(
                                                               fontSize: 28,
                                                               fontWeight: FontWeight.bold,
                                                               color: textColor)),
                                                       const SizedBox(height: 4),
                                                       Text('Customize your experience',
                                                           style: TextStyle(
                                                               fontSize: 14, color: subtextColor)),
                                                  ],
                                             ),
                                        ),
                                   ),

                                   const SizedBox(height: 24),

                                   // ── Appearance ────────────────────────────────
                                   _animated(
                                        0,
                                        _SectionCard(
                                             cardColor: cardColor,
                                             borderColor: borderColor,
                                             header: _sectionHeader(
                                                 Icons.wb_sunny_outlined, 'Appearance', textColor),
                                             children: [
                                                  _SettingsTile(
                                                       title: 'Dark Mode',
                                                       subtitle: 'Switch between light and dark themes',
                                                       textColor: textColor,
                                                       subtextColor: subtextColor,
                                                       trailing: Switch(
                                                            value: _darkMode,
                                                            onChanged: _toggleDarkMode,
                                                            activeColor: const Color(0xFF6C63FF),
                                                       ),
                                                  ),
                                             ],
                                        ),
                                   ),

                                   const SizedBox(height: 16),

                                   // ── Notifications ────────────────────────────
                                   _animated(
                                        1,
                                        _SectionCard(
                                             cardColor: cardColor,
                                             borderColor: borderColor,
                                             header: _sectionHeader(
                                                 Icons.notifications_outlined, 'Notifications', textColor),
                                             children: [
                                                  _SettingsTile(
                                                       title: 'Enable Notifications',
                                                       subtitle: 'Get notified about expiring items',
                                                       textColor: textColor,
                                                       subtextColor: subtextColor,
                                                       trailing: Switch(
                                                            value: _notificationsEnabled,
                                                            onChanged: _toggleNotifications,
                                                            activeColor: const Color(0xFF6C63FF),
                                                       ),
                                                  ),
                                                  Divider(height: 1, thickness: 1, color: borderColor),
                                                  Padding(
                                                       padding: const EdgeInsets.symmetric(
                                                           horizontal: 16, vertical: 14),
                                                       child: Row(
                                                            children: [
                                                                 Expanded(
                                                                      child: Column(
                                                                           crossAxisAlignment: CrossAxisAlignment.start,
                                                                           children: [
                                                                                Text('Notify me when items expire in',
                                                                                    style: TextStyle(
                                                                                        fontSize: 15,
                                                                                        fontWeight: FontWeight.w500,
                                                                                        color: textColor)),
                                                                                const SizedBox(height: 2),
                                                                                Text('Days before expiration',
                                                                                    style: TextStyle(
                                                                                        fontSize: 13,
                                                                                        color: subtextColor)),
                                                                           ],
                                                                      ),
                                                                 ),
                                                                 const SizedBox(width: 12),
                                                                 Container(
                                                                      padding: const EdgeInsets.symmetric(
                                                                          horizontal: 14, vertical: 8),
                                                                      decoration: BoxDecoration(
                                                                           color: isDark
                                                                               ? const Color(0xFF2A2A2A)
                                                                               : const Color(0xFFF2F2F2),
                                                                           borderRadius: BorderRadius.circular(10),
                                                                      ),
                                                                      child: DropdownButtonHideUnderline(
                                                                           child: DropdownButton<String>(
                                                                                value: _selectedDays,
                                                                                dropdownColor: cardColor,
                                                                                icon: Icon(Icons.keyboard_arrow_down,
                                                                                    size: 20, color: textColor),
                                                                                isDense: true,
                                                                                style: TextStyle(
                                                                                    color: textColor,
                                                                                    fontSize: 15,
                                                                                    fontWeight: FontWeight.w500),
                                                                                onChanged: (val) => _setNotifyDays(val!),
                                                                                items: _dayOptions
                                                                                    .map((d) => DropdownMenuItem(
                                                                                    value: d, child: Text(d)))
                                                                                    .toList(),
                                                                           ),
                                                                      ),
                                                                 ),
                                                            ],
                                                       ),
                                                  ),
                                             ],
                                        ),
                                   ),

                                   const SizedBox(height: 16),

                                   // ── Data Management ──────────────────────────
                                   _animated(
                                        2,
                                        _SectionCard(
                                             cardColor: cardColor,
                                             borderColor: borderColor,
                                             header: _sectionHeader(
                                                 Icons.download_outlined, 'Data Management', textColor),
                                             children: [
                                                  Padding(
                                                       padding: const EdgeInsets.symmetric(
                                                           horizontal: 16, vertical: 12),
                                                       child: Column(
                                                            children: [
                                                                 _OutlinedActionButton(
                                                                      icon: Icons.download_outlined,
                                                                      label: 'Export Data',
                                                                      onTap: _showExportDialog,
                                                                      borderColor: borderColor,
                                                                      textColor: textColor,
                                                                 ),
                                                                 const SizedBox(height: 10),
                                                                 _OutlinedActionButton(
                                                                      icon: Icons.delete_outline,
                                                                      label: 'Clear All Items',
                                                                      onTap: _showClearDialog,
                                                                      isDestructive: true,
                                                                      borderColor: borderColor,
                                                                      textColor: textColor,
                                                                 ),
                                                            ],
                                                       ),
                                                  ),
                                             ],
                                        ),
                                   ),

                                   const SizedBox(height: 16),

                                   // ── About ────────────────────────────────────
                                   _animated(
                                        3,
                                        _SectionCard(
                                             cardColor: cardColor,
                                             borderColor: borderColor,
                                             header: _sectionHeader(
                                                 Icons.info_outline, 'About', textColor),
                                             children: [
                                                  _InfoRow(
                                                      label: 'Version',
                                                      value: '1.0.0',
                                                      textColor: textColor,
                                                      subtextColor: subtextColor),
                                                  Divider(height: 1, thickness: 1, color: borderColor),
                                                  _InfoRow(
                                                      label: 'Storage',
                                                      value: 'Local Device',
                                                      textColor: textColor,
                                                      subtextColor: subtextColor),
                                             ],
                                        ),
                                   ),

                                   const SizedBox(height: 16),

                                   // ── Info Banner ──────────────────────────────
                                   _animated(
                                        4,
                                        Container(
                                             padding: const EdgeInsets.all(16),
                                             decoration: BoxDecoration(
                                                  color: cardColor,
                                                  border: Border.all(color: borderColor),
                                                  borderRadius: BorderRadius.circular(12),
                                                  boxShadow: [
                                                       BoxShadow(
                                                           color: Colors.black.withOpacity(0.03),
                                                           blurRadius: 8,
                                                           offset: const Offset(0, 2)),
                                                  ],
                                             ),
                                             child: Row(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                       Container(
                                                            padding: const EdgeInsets.all(8),
                                                            decoration: BoxDecoration(
                                                                 color: const Color(0xFF6C63FF).withOpacity(0.1),
                                                                 borderRadius: BorderRadius.circular(8),
                                                            ),
                                                            child: const Icon(Icons.info_outline,
                                                                size: 18, color: Color(0xFF6C63FF)),
                                                       ),
                                                       const SizedBox(width: 12),
                                                       Expanded(
                                                            child: Column(
                                                                 crossAxisAlignment: CrossAxisAlignment.start,
                                                                 children: [
                                                                      Text('Your data is stored locally',
                                                                          style: TextStyle(
                                                                              fontSize: 14,
                                                                              fontWeight: FontWeight.w600,
                                                                              color: textColor)),
                                                                      const SizedBox(height: 4),
                                                                      Text(
                                                                           'All your items are saved on your device. Export your data regularly to keep a backup.',
                                                                           style: TextStyle(
                                                                               fontSize: 13,
                                                                               color: subtextColor,
                                                                               height: 1.4),
                                                                      ),
                                                                 ],
                                                            ),
                                                       ),
                                                  ],
                                             ),
                                        ),
                                   ),

                                   const SizedBox(height: 24),
                              ],
                         ),
                    ),
               ),
          );
     }

     Widget _sectionHeader(IconData icon, String title, Color textColor) {
          return Row(
               children: [
                    Container(
                         padding: const EdgeInsets.all(6),
                         decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                         ),
                         child: Icon(icon, size: 18, color: textColor),
                    ),
                    const SizedBox(width: 10),
                    Text(title,
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: textColor)),
               ],
          );
     }
}

// ─────────────────────────────────────────────
// Helper Widgets
// ─────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
     final Widget header;
     final List<Widget> children;
     final Color cardColor;
     final Color borderColor;

     const _SectionCard({
          required this.header,
          required this.children,
          required this.cardColor,
          required this.borderColor,
     });

     @override
     Widget build(BuildContext context) {
          return Container(
               decoration: BoxDecoration(
                    color: cardColor,
                    border: Border.all(color: borderColor),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                         BoxShadow(
                             color: Colors.black.withOpacity(0.03),
                             blurRadius: 8,
                             offset: const Offset(0, 2)),
                    ],
               ),
               child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                         Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              child: header,
                         ),
                         Divider(height: 1, thickness: 1, color: borderColor),
                         ...children,
                    ],
               ),
          );
     }
}

class _SettingsTile extends StatelessWidget {
     final String title;
     final String subtitle;
     final Widget trailing;
     final Color textColor;
     final Color subtextColor;

     const _SettingsTile({
          required this.title,
          required this.subtitle,
          required this.trailing,
          required this.textColor,
          required this.subtextColor,
     });

     @override
     Widget build(BuildContext context) {
          return Padding(
               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
               child: Row(
                    children: [
                         Expanded(
                              child: Column(
                                   crossAxisAlignment: CrossAxisAlignment.start,
                                   children: [
                                        Text(title,
                                            style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w500,
                                                color: textColor)),
                                        const SizedBox(height: 2),
                                        Text(subtitle,
                                            style: TextStyle(fontSize: 13, color: subtextColor)),
                                   ],
                              ),
                         ),
                         trailing,
                    ],
               ),
          );
     }
}

class _OutlinedActionButton extends StatefulWidget {
     final IconData icon;
     final String label;
     final VoidCallback onTap;
     final bool isDestructive;
     final Color borderColor;
     final Color textColor;

     const _OutlinedActionButton({
          required this.icon,
          required this.label,
          required this.onTap,
          required this.borderColor,
          required this.textColor,
          this.isDestructive = false,
     });

     @override
     State<_OutlinedActionButton> createState() => _OutlinedActionButtonState();
}

class _OutlinedActionButtonState extends State<_OutlinedActionButton>
    with SingleTickerProviderStateMixin {
     late AnimationController _pressCtrl;
     late Animation<double> _pressScale;

     @override
     void initState() {
          super.initState();
          _pressCtrl = AnimationController(
              vsync: this, duration: const Duration(milliseconds: 100));
          _pressScale = Tween<double>(begin: 1.0, end: 0.96).animate(
              CurvedAnimation(parent: _pressCtrl, curve: Curves.easeInOut));
     }

     @override
     void dispose() {
          _pressCtrl.dispose();
          super.dispose();
     }

     @override
     Widget build(BuildContext context) {
          final color = widget.isDestructive ? Colors.red : widget.textColor;
          return GestureDetector(
               onTapDown:   (_) => _pressCtrl.forward(),
               onTapUp:     (_) { _pressCtrl.reverse(); widget.onTap(); },
               onTapCancel: () => _pressCtrl.reverse(),
               child: ScaleTransition(
                    scale: _pressScale,
                    child: Container(
                         width: double.infinity,
                         padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                         decoration: BoxDecoration(
                              color: widget.isDestructive
                                  ? Colors.red.withOpacity(0.05)
                                  : Colors.transparent,
                              border: Border.all(
                                   color: widget.isDestructive
                                       ? Colors.red.withOpacity(0.4)
                                       : widget.borderColor,
                              ),
                              borderRadius: BorderRadius.circular(10),
                         ),
                         child: Row(
                              children: [
                                   Icon(widget.icon, size: 20, color: color),
                                   const SizedBox(width: 10),
                                   Text(widget.label,
                                       style: TextStyle(
                                           fontSize: 15,
                                           fontWeight: FontWeight.w500,
                                           color: color)),
                              ],
                         ),
                    ),
               ),
          );
     }
}

class _InfoRow extends StatelessWidget {
     final String label;
     final String value;
     final Color textColor;
     final Color subtextColor;

     const _InfoRow({
          required this.label,
          required this.value,
          required this.textColor,
          required this.subtextColor,
     });

     @override
     Widget build(BuildContext context) {
          return Padding(
               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
               child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                         Text(label, style: TextStyle(fontSize: 15, color: subtextColor)),
                         Text(value,
                             style: TextStyle(
                                 fontSize: 15,
                                 fontWeight: FontWeight.w500,
                                 color: textColor)),
                    ],
               ),
          );
     }
}