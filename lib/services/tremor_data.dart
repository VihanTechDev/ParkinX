class TremorData {
  static final Map<DateTime, List<int>> _dailyTremors = {};

  static void addTremorPoint({DateTime? date, int? hour, int frequency = 1}) {
    final now = date ?? DateTime.now();
    final key = DateTime(now.year, now.month, now.day);
    _dailyTremors.putIfAbsent(key, () => List.filled(24, 0));
    int h = hour ?? now.hour;
    _dailyTremors[key]![h] += frequency;
  }

  static List<DateTime> getDates() => _dailyTremors.keys.toList()..sort();

  static List<int> getHourlyData(DateTime date) {
    final key = DateTime(date.year, date.month, date.day);
    return _dailyTremors[key] ?? List.filled(24, 0);
  }

  static void setHourlyData(DateTime date, List<int> hourlyData) {
    final key = DateTime(date.year, date.month, date.day);
    _dailyTremors[key] = hourlyData;
  }
}
