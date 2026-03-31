import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/prayer_provider.dart';

class PrayerTimesScreen extends StatelessWidget {
  const PrayerTimesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prayer = context.watch<PrayerProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F6),
      body: SafeArea(
        child: Column(
          children: [
            _AppBar(),
            Expanded(
              child: prayer.loading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF1A6B6B)))
                  : prayer.error != null
                      ? _ErrorView(error: prayer.error!, onRetry: prayer.fetch)
                      : _PrayerContent(prayer: prayer),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  const _AppBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          const Icon(Icons.menu, color: Color(0xFF2C2C2C), size: 22),
          const SizedBox(width: 12),
          const Text(
            'Prayer Times',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFF2C2C2C)),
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

class _PrayerContent extends StatelessWidget {
  final PrayerProvider prayer;
  const _PrayerContent({required this.prayer});

  String _formatDate(DateTime dt) {
    const days   = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final location = '${prayer.kabkota}, ${prayer.provinsi}';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 8),
          _NextPrayerCard(
            nextPrayerName: prayer.nextPrayerName,
            nextPrayerTime: prayer.nextPrayerTime,
            timeUntilNext: prayer.timeUntilNext,
            location: location,
            date: _formatDate(now),
          ),
          const SizedBox(height: 20),
          ...PrayerProvider.prayerKeys.map((key) {
            if (!prayer.todaySchedule.containsKey(key)) return const SizedBox.shrink();
            final label = PrayerProvider.prayerLabels[key] ?? key;
            final isUpcoming = label.toUpperCase() == prayer.nextPrayerName;
            return _PrayerRow(
              label: label,
              time: prayer.todaySchedule[key]!,
              icon: PrayerProvider.prayerIcons[key] ?? Icons.access_time,
              subtitle: PrayerProvider.prayerSubtitles[key],
              isUpcoming: isUpcoming,
            );
          }),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _NextPrayerCard extends StatelessWidget {
  final String nextPrayerName;
  final String nextPrayerTime;
  final String timeUntilNext;
  final String location;
  final String date;

  const _NextPrayerCard({
    required this.nextPrayerName,
    required this.nextPrayerTime,
    required this.timeUntilNext,
    required this.location,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A6B6B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NEXT PRAYER: $nextPrayerName',
            style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2),
          ),
          const SizedBox(height: 6),
          Text(
            nextPrayerTime,
            style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w800, height: 1.1),
          ),
          Text(
            timeUntilNext,
            style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 14),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.location_on_outlined, color: Colors.white.withOpacity(0.8), size: 16),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '$location\n$date',
                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12, height: 1.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  final String label;
  final String time;
  final IconData icon;
  final String? subtitle;
  final bool isUpcoming;

  const _PrayerRow({
    required this.label,
    required this.time,
    required this.icon,
    this.subtitle,
    required this.isUpcoming,
  });

  @override
  Widget build(BuildContext context) {
    if (isUpcoming) {
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFF1A6B6B), borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                  child: Icon(icon, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                      Container(
                        margin: const EdgeInsets.only(top: 3),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                        child: const Text('UPCOMING', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)),
                      ),
                    ],
                  ),
                ),
                Text(time, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: 0.6,
                backgroundColor: Colors.white.withOpacity(0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                minHeight: 3,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF555555), size: 22),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: const TextStyle(color: Color(0xFF2C2C2C), fontWeight: FontWeight.w500, fontSize: 15))),
              Text(time, style: const TextStyle(color: Color(0xFF2C2C2C), fontWeight: FontWeight.w600, fontSize: 15)),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 34),
              child: Text(subtitle!, style: const TextStyle(fontSize: 11, color: Color(0xFFAAAAAA))),
            ),
          ],
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_outlined, size: 48, color: Color(0xFFCCCCCC)),
            const SizedBox(height: 16),
            Text(error, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF888888), fontSize: 14)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A6B6B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
