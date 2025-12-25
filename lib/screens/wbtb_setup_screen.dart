import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/notification_service.dart';

class WBTBSetupScreen extends StatefulWidget {
  const WBTBSetupScreen({super.key});

  @override
  State<WBTBSetupScreen> createState() => _WBTBSetupScreenState();
}

class _WBTBSetupScreenState extends State<WBTBSetupScreen> {
  final NotificationService _notificationService = NotificationService();
  TimeOfDay _bedTime = const TimeOfDay(hour: 23, minute: 0);
  bool _alarmSet = false;
  String _statusMessage = 'Atur jam tidur Anda untuk memulai.';

  @override
  void initState() {
    super.initState();
    _notificationService.init();
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _bedTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF9D4EDD),
              onPrimary: Colors.white,
              surface: Color(0xFF1E1A24),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: const Color(0xFF1E1A24),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _bedTime) {
      setState(() {
        _bedTime = picked;
      });
    }
  }

  void _scheduleWBTB() async {
    final now = DateTime.now();
    var bedDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      _bedTime.hour,
      _bedTime.minute,
    );
    
    // If selected time is earlier than now, assume it's for tomorrow
    if (bedDateTime.isBefore(now)) {
      bedDateTime = bedDateTime.add(const Duration(days: 1));
    }
    
    // WBTB is usually 5-6 hours after sleep
    final wakeTime = bedDateTime.add(const Duration(hours: 5));

    await _notificationService.scheduleAlarm(
      wakeTime,
      'Saatnya bangun untuk WBTB! Lakukan teknik ini sekarang.',
    );

    setState(() {
      _alarmSet = true;
      _statusMessage = 'Alarm diatur untuk ${wakeTime.hour.toString().padLeft(2, '0')}:${wakeTime.minute.toString().padLeft(2, '0')}\n(5 jam setelah tidur)';
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Alarm WBTB berhasil dijadwalkan!')),
    );
  }

  void _cancelAlarm() async {
    await _notificationService.cancelAll();
    setState(() {
      _alarmSet = false;
      _statusMessage = 'Alarm dibatalkan.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('WBTB Assistant'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfoDialog(context),
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2E0249), Color(0xFF000000)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bedtime, size: 80, color: Color(0xFFE0AAFF)),
            const SizedBox(height: 20),
            Text(
              'Wake Back To Bed',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Teknik ini membangunkan Anda setelah 5-6 jam tidur. Anda akan bangun sebentar, lalu tidur lagi untuk memicu Lucid Dream.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  Text(
                    'Jam Tidur Anda',
                    style: TextStyle(color: Colors.white.withOpacity(0.6)),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: _selectTime, // Using lambda to strictly match signature if needed
                    child: Text(
                      '${_bedTime.hour.toString().padLeft(2, '0')}:${_bedTime.minute.toString().padLeft(2, '0')}',
                      style: GoogleFonts.poppins(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFE0AAFF),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Tap jam untuk mengubah',
                    style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.4)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Text(
              _statusMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.yellowAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            if (!_alarmSet)
              ElevatedButton.icon(
                onPressed: _scheduleWBTB,
                icon: const Icon(Icons.alarm_add),
                label: const Text('Aktifkan WBTB Alarm'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9D4EDD),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
              )
            else
              OutlinedButton.icon(
                onPressed: _cancelAlarm,
                icon: const Icon(Icons.alarm_off),
                label: const Text('Batalkan Alarm'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
            if (!_alarmSet)
              Padding(
                padding: const EdgeInsets.only(top: 20.0),
                child: TextButton.icon(
                  onPressed: _testAlarm,
                  icon: const Icon(Icons.bug_report, color: Colors.orange),
                  label: const Text('Test Alarm (10 detik)', style: TextStyle(color: Colors.orange)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _testAlarm() async {
    final wakeTime = DateTime.now().add(const Duration(seconds: 10));
    
    await _notificationService.scheduleAlarm(
      wakeTime,
      'Test Alarm Berhasil! 🔔',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Alarm test diatur untuk 10 detik lagi...')),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1A24),
        title: Text('About WBTB', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
          'Wake Back To Bed (WBTB) adalah teknik yang melibatkan bangun tidur setelah 5-6 jam, tetap terjaga sebentar (15-60 menit), lalu kembali tidur.\n\nMetode ini meningkatkan peluang Lucid Dream karena Anda akan langsung masuk ke fase REM dengan kesadaran yang lebih tinggi.',
          style: TextStyle(color: Colors.white.withOpacity(0.8), height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: Color(0xFFE0AAFF))),
          ),
        ],
      ),
    );
  }
}
