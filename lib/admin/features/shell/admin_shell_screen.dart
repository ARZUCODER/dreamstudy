import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/cyberpunk_background.dart';

class AdminShellScreen extends StatefulWidget {
  final Widget child;

  const AdminShellScreen({super.key, required this.child});

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen> {
  bool _isSidebarOpen = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children:[
          const CyberpunkBackground(),
          Row(
            children:[
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                width: _isSidebarOpen ? 300 : 0,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  color: const Color(0xFF070B19).withOpacity(0.85),
                  border: const Border(
                    right: BorderSide(color: Color(0xFF00F0FF), width: 1.5),
                  ),
                  boxShadow: const[
                    BoxShadow(
                      color: Color(0x3300F0FF),
                      blurRadius: 20,
                      spreadRadius: 2,
                    )
                  ],
                ),
                child: ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: SizedBox(
                        width: 300,
                        height: MediaQuery.of(context).size.height,
                        child: Column(
                          children:[
                            const SizedBox(height: 40),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children:[
                                const Icon(Icons.admin_panel_settings, color: Color(0xFF00F0FF), size: 30),
                                const SizedBox(width: 12),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: const Text(
                                      "BOSHQARUV PANELI",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.5,
                                      ),
                                    ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(
                                      color: const Color(0xFF00F0FF),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "DREAMSTUDY ADMIN v1.0",
                              style: TextStyle(color: Color(0xFF39FF14), fontSize: 12, letterSpacing: 1),
                            ),
                            const SizedBox(height: 50),
                            const _SidebarItem(
                              icon: Icons.dashboard_rounded,
                              label: "ASOSIY PANEL",
                              route: '/dashboard',
                            ),
                            const _SidebarItem(
                              icon: Icons.people_alt_rounded,
                              label: "FOYDALANUVCHILAR",
                              route: '/users',
                            ),
                            const _SidebarItem(
                              icon: Icons.quiz_rounded,
                              label: "OMMAVIY TESTLAR",
                              route: '/tests',
                            ),
                            const Spacer(),
                            const Divider(color: Color(0xFF00F0FF), thickness: 0.5),
                            InkWell(
                              onTap: () => context.go('/login'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 20),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children:[
                                    Icon(Icons.power_settings_new_rounded, color: Color(0xFFFF003C)),
                                    SizedBox(width: 12),
                                    Text(
                                      "TIZIMDAN CHIQISH",
                                      style: TextStyle(
                                        color: Color(0xFFFF003C),
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  color: const Color(0xFF070B19).withOpacity(0.7),
                  child: Column(
                    children:[
                      ClipRRect(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                          child: Container(
                            height: 60,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF111827).withOpacity(0.8),
                              border: const Border(
                                bottom: BorderSide(color: Color(0xFF00F0FF), width: 0.5),
                              ),
                            ),
                            child: Row(
                              children:[
                                IconButton(
                                  icon: Icon(
                                    _isSidebarOpen ? Icons.menu_open_rounded : Icons.menu_rounded,
                                    color: const Color(0xFF00F0FF),
                                    size: 28,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _isSidebarOpen = !_isSidebarOpen;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(child: widget.child),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final isSelected = location.startsWith(route);

    return InkWell(
      onTap: () => context.go(route),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00F0FF).withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: const Color(0xFF00F0FF), width: 1.5)
              : Border.all(color: Colors.transparent),
          boxShadow: isSelected
              ?[const BoxShadow(color: Color(0x3300F0FF), blurRadius: 10)]
              :[],
        ),
        child: Row(
          children:[
            Icon(
              icon,
              color: isSelected ? const Color(0xFF00F0FF) : const Color(0xFF94A3B8),
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  letterSpacing: 1.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}