import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/dream_provider.dart';
import '../services/auth_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Load data when dashboard opens to ensure streak is up to date
    Future.microtask(() =>
        Provider.of<DreamProvider>(context, listen: false).loadDreams());
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 18) return 'Good Afternoon';
    return 'Good Night';
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    
    return Scaffold(
      appBar: AppBar(
        title: Consumer<DreamProvider>(
          builder: (context, provider, child) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  provider.isCloudSynced ? Icons.cloud_done : Icons.cloud_off,
                  size: 20,
                  color: provider.isCloudSynced ? Colors.greenAccent : Colors.white54,
                ),
                const SizedBox(width: 8),
                Text(
                  provider.isCloudSynced ? 'Cloud Synced' : 'Local Only',
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
              ],
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'App Info',
            onPressed: () => _showAppInfoDialog(context),
          ),
          StreamBuilder<User?>(
            stream: authService.user,
            builder: (context, snapshot) {
              final isLoggedIn = snapshot.data != null;
              return IconButton(
                icon: Icon(isLoggedIn ? Icons.logout : Icons.login),
                tooltip: isLoggedIn ? 'Logout' : 'Login',
                onPressed: () async {
                  if (isLoggedIn) {
                    await authService.signOut();
                  } else {
                    Navigator.pushNamed(context, '/login');
                  }
                },
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2E0249), // Deep Purple
              Color(0xFF190028),
              Color(0xFF000000), // Black
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              // Header Section
              const SizedBox(height: 20),
              Text(
                _getGreeting(),
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Dreamer',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Streak Card (Safe Implementation)
              Consumer<DreamProvider>(
                builder: (context, provider, child) {
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF9D4EDD), Color(0xFF5A189A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF9D4EDD).withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Current Streak',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.local_fire_department, color: Colors.orangeAccent, size: 32),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${provider.streak} Days',
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Motivational Graphic Placeholder
                        const Icon(Icons.emoji_events, color: Colors.white24, size: 60),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 30),
              Text(
                'Quick Actions',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),

              // Grid Menu
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.4,
                children: [
                  _DashboardCard(
                    title: 'New Dream',
                    icon: Icons.add_circle_outline,
                    color: const Color(0xFFF72585),
                    onTap: () => Navigator.pushNamed(context, '/form'),
                    isCompact: true,
                  ),
                  _DashboardCard(
                    title: 'My Journal',
                    icon: Icons.book,
                    color: const Color(0xFF4CC9F0),
                    onTap: () => Navigator.pushNamed(context, '/journal'),
                    isCompact: true,
                  ),
                  _DashboardCard(
                    title: 'Statistics',
                    icon: Icons.pie_chart,
                    color: const Color(0xFF7209B7),
                    onTap: () => Navigator.pushNamed(context, '/stats'),
                    isCompact: true,
                  ),
                  _DashboardCard(
                    title: 'Sleep Aid',
                    icon: Icons.headphones,
                    color: const Color(0xFF4361EE),
                    onTap: () => Navigator.pushNamed(context, '/audio'),
                    isCompact: true,
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              // Full Width WBTB Card
              _DashboardCard(
                title: 'WBTB Alarm',
                icon: Icons.alarm,
                color: const Color(0xFFFFB703),
                onTap: () => Navigator.pushNamed(context, '/wbtb'),
                isFullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAppInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1A24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.auto_awesome, color: Color(0xFFE0AAFF)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'DreamJournal & Lucid Dreaming',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoSection(
                'Apa itu Lucid Dreaming?',
                'Lucid Dream adalah kondisi di mana Anda sadar bahwa Anda sedang bermimpi saat mimpi itu berlangsung. Ini memungkinkan Anda menjelajahi imajinasi tanpa batas.',
              ),
              const SizedBox(height: 15),
              _buildInfoSection(
                'Manfaat Menulis Jurnal',
                'Mencatat mimpi setiap bangun tidur meningkatkan daya ingat mimpi (dream recall) dan kesadaran diri, yang merupakan kunci utama untuk mencapai Lucid Dream.',
              ),
              const SizedBox(height: 15),
              _buildInfoSection(
                'Fitur Utama Kami',
                '• Smart Journaling dengan Cloud Sync\n• Analisis Pola Mimpi & Statistik\n• Sleep Aid & WBTB Assistant\n• Gamifikasi Streak untuk konsistensi',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Mengerti',
              style: GoogleFonts.poppins(
                color: const Color(0xFFE0AAFF),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            color: const Color(0xFFE0AAFF),
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          description,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool isFullWidth;
  final bool isCompact;

  const _DashboardCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
    this.isFullWidth = false,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    // Defines whether to use the Row layout (horizontal) or Column (vertical)
    final bool useRowLayout = isFullWidth || isCompact;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: isFullWidth ? double.infinity : null,
          height: isFullWidth ? 100 : null,
          padding: EdgeInsets.all(isCompact ? 16 : 20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: useRowLayout
              ? Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color, size: isCompact ? 24 : 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: isCompact ? 14 : 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isFullWidth) ...[
                       const Spacer(),
                       const Icon(Icons.arrow_forward_ios,
                          color: Colors.white24, size: 16),
                    ]
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color, size: 28),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
