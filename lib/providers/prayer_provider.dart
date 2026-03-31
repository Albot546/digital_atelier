import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PrayerProvider extends ChangeNotifier {
  static const _baseUrl = 'https://equran.id/api/v2/shalat';

  // ─── CONFIG ───────────────────────────────────────────────────────────────
  String provinsi = 'Jawa Barat';
  String kabkota = 'Kota Depok';
  // ─────────────────────────────────────────────────────────────────────────

  static const prayerKeys = ['subuh', 'terbit', 'dzuhur', 'ashar', 'maghrib', 'isya'];
  static const prayerLabels = {
    'subuh': 'Fajr',
    'terbit': 'Sunrise',
    'dzuhur': 'Dhuhr',
    'ashar': 'Asr',
    'maghrib': 'Maghrib',
    'isya': 'Isha',
  };
  static const prayerIcons = {
    'subuh': Icons.wb_twilight,
    'terbit': Icons.wb_sunny_outlined,
    'dzuhur': Icons.light_mode_outlined,
    'ashar': Icons.cloud_outlined,
    'maghrib': Icons.nights_stay_outlined,
    'isya': Icons.dark_mode_outlined,
  };
  static const prayerSubtitles = {
    'terbit': 'Makruh time ends',
  };

  bool loading = true;
  String? error;
  Map<String, String> todaySchedule = {};
  String nextPrayerName = '';
  String nextPrayerTime = '';
  String timeUntilNext = '';

  Timer? _ticker;

  PrayerProvider() {
    fetch();
  }

  /// Starts a timer that recomputes the countdown every minute.
  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (todaySchedule.isNotEmpty) {
        _computeNextPrayer(DateTime.now());
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> fetch() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final now = DateTime.now();
      final res = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'provinsi': provinsi,
          'kabkota': kabkota,
          'bulan': now.month,
          'tahun': now.year,
        }),
      );

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final jadwal = data['data']['jadwal'] as List;
        final today = jadwal.firstWhere(
          (d) => d['tanggal'] == now.day,
          orElse: () => jadwal[0],
        );

        final schedule = <String, String>{};
        for (final key in prayerKeys) {
          if (today[key] != null) schedule[key] = today[key].toString();
        }

        todaySchedule = schedule;
        _computeNextPrayer(now);
        _startTicker(); // ← kick off live countdown after successful fetch
        loading = false;
      } else {
        error = 'Failed to fetch prayer times.';
        loading = false;
      }
    } catch (e) {
      error = 'Network error: $e';
      loading = false;
    }

    notifyListeners();
  }

  void _computeNextPrayer(DateTime now) {
    final ordered = prayerKeys.where(
      (p) => p != 'terbit' && todaySchedule.containsKey(p),
    );

    for (final key in ordered) {
      final parts = todaySchedule[key]!.split(':');
      final dt = DateTime(
        now.year, now.month, now.day,
        int.parse(parts[0]), int.parse(parts[1]),
      );
      if (dt.isAfter(now)) {
        final diff = dt.difference(now);
        final h = diff.inHours;
        final m = diff.inMinutes % 60;
        nextPrayerName = (prayerLabels[key] ?? key).toUpperCase();
        nextPrayerTime = todaySchedule[key]!;
        timeUntilNext = h > 0
            ? 'in $h hour${h > 1 ? 's' : ''} and $m minutes'
            : 'in $m minutes';
        return;
      }
    }

    // All done today → Fajr tomorrow
    nextPrayerName = 'FAJR';
    nextPrayerTime = todaySchedule['subuh'] ?? '';
    timeUntilNext = 'tomorrow';
  }
}