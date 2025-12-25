import 'package:shared_preferences/shared_preferences.dart';
import '../models/dream_entry.dart';

class GamificationService {
  static const String _streakKey = 'current_streak';
  static const String _lastJournalDateKey = 'last_journal_date';

  Future<int> calculateStreak(List<DreamEntry> dreams) async {
    if (dreams.isEmpty) return 0;
    
    // Sort dreams by date descending
    dreams.sort((a, b) => b.date.compareTo(a.date));
    
    int streak = 0;
    DateTime? lastDate;

    for (var dream in dreams) {
      if (lastDate == null) {
        lastDate = dream.date;
        streak = 1;
        continue;
      }

      final difference = lastDate.difference(dream.date).inDays;
      if (difference == 1) {
        streak++;
        lastDate = dream.date;
      } else if (difference > 1) {
        break; 
      }
      // If difference is 0 (same day), continue without breaking streak
    }
    
    return streak;
  }
}
