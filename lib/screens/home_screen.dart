import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/prayer_provider.dart';

class HomeScreen extends StatelessWidget {
  final void Function(int) onNavigate;
  const HomeScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F6),
      body: SafeArea(
        child: Column(
          children: [
            _AppBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    const _ProfileHeader(),
                    const SizedBox(height: 28),
                    _QuickStatsRow(onNavigate: onNavigate),
                    const SizedBox(height: 28),
                    const _RecentProjectsSection(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          const Icon(Icons.menu, color: Color(0xFF2C2C2C), size: 22),
          const SizedBox(width: 12),
          const Text(
            'The Digital Atelier',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2C2C2C),
              letterSpacing: 0.2,
            ),
          ),
          const Spacer(),
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFF1A6B6B),
            child: const Icon(Icons.person, color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset('assets/profile.png', width: 90, height: 90, fit: BoxFit.cover),
            ),
            Positioned(
              bottom: 4,
              right: 4,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFF1A6B6B),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(Icons.edit, color: Colors.white, size: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE0F0F0),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text(
            'CREATIVE DIRECTOR', // ← replace with your title
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A6B6B),
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Tanaka', // ← replace with your name
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A1A),
            height: 1.1,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          ' a successful and cunning businessman. also hosts a home shopping show, "Tanakas Amazing Commodities," which shows every Sunday morning.',
          // ← replace with your bio
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF666666),
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

class _QuickStatsRow extends StatelessWidget {
  final void Function(int) onNavigate;
  const _QuickStatsRow({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final prayer = context.watch<PrayerProvider>();

    final String prayerTitle;
    final String prayerSubtitle;

    if (prayer.loading) {
      prayerTitle = 'Next Prayer';
      prayerSubtitle = 'Loading...';
    } else if (prayer.error != null) {
      prayerTitle = 'Next Prayer';
      prayerSubtitle = 'Unavailable';
    } else {
      // e.g. "MAGHRIB" → "Maghrib"
      prayerTitle = prayer.nextPrayerName[0].toUpperCase() +
          prayer.nextPrayerName.substring(1).toLowerCase();
      prayerSubtitle = prayer.nextPrayerTime;
    }

    return Row(
      children: [
        Expanded(
          child: _QuickCard(
            icon: Icons.calculate_outlined,
            title: 'BMI',
            subtitle: 'Check yours',
            color: const Color(0xFF1A6B6B),
            isLoading: false,
            onTap: () => onNavigate(1), // → Calculator tab
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickCard(
            icon: Icons.access_time_outlined,
            title: prayerTitle,
            subtitle: prayerSubtitle,
            color: const Color(0xFF2C5F5F),
            isLoading: prayer.loading,
            onTap: () => onNavigate(3), // → Prayer Times tab
          ),
        ),
      ],
    );
  }
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool isLoading;
  final VoidCallback onTap;

  const _QuickCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isLoading
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  )
                : Icon(icon, color: Colors.white.withOpacity(0.85), size: 22),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withOpacity(0.85),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentProjectsSection extends StatelessWidget {
  const _RecentProjectsSection();

  static const _projects = [
    {'title': 'Lumina Analytics', 'desc': 'Real-time data orchestration platform'},
    {'title': 'Aeon Mobile',      'desc': 'Minimalist wellness tracker'},
    {'title': 'Tactile Hub',      'desc': 'IoT bridge for smart home ecosystems'},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Projects',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A)),
            ),
            Text(
              'View all',
              style: const TextStyle(fontSize: 13, color: Color(0xFF1A6B6B), fontWeight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ..._projects.map(
          (p) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: const Color(0xFFE8F4F4), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.work_outline, color: Color(0xFF1A6B6B), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p['title']!, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF1A1A1A))),
                      Text(p['desc']!, style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFFCCCCCC)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
