import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;

import 'package:school_management_application/utils/theme_constants.dart';

// // ─────────────────────────────────────────────
// // COLORS
// // ─────────────────────────────────────────────
// class C {
//   static const bgTop = Color(0xFFBFC8F5);
//   static const bgBottom = Color(0xFFE8ECFB);
//   static const cardBg = Colors.white;
//   static const present = Color(0xFF4A7CFF);
//   static const absent = Color(0xFFFF4D6D);
//   static const leave = Color(0xFFFFB020);
//   static const textDark = Color(0xFF1A1F36);
//   static const textMid = Color(0xFF4A5568);
//   static const textLight = Color(0xFF9AA5C4);
//   static const sunday = Color(0xFFFF4D6D);
//   static const saturday = Color(0xFFFF4D6D);
//   static const progressBg = Color(0xFFE8ECFB);
// }

// ─────────────────────────────────────────────
// DATA MODEL
// ─────────────────────────────────────────────
enum DayStatus { none, present, absent, leave, holiday }

class MonthData {
  final int year;
  final int month;
  final Map<int, DayStatus> statuses; // day → status

  const MonthData({
    required this.year,
    required this.month,
    required this.statuses,
  });

  String get monthName {
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return names[month - 1];
  }

  int get daysInMonth => DateTime(year, month + 1, 0).day;
  int get firstWeekday => DateTime(year, month, 1).weekday % 7; // 0=Sun

  int get workingDays => statuses.values
      .where((s) => s != DayStatus.none && s != DayStatus.holiday)
      .length;
  int get presentCount =>
      statuses.values.where((s) => s == DayStatus.present).length;
  int get absentCount =>
      statuses.values.where((s) => s == DayStatus.absent).length;
  int get leaveCount =>
      statuses.values.where((s) => s == DayStatus.leave).length;
  double get attendancePct =>
      workingDays == 0 ? 0 : (presentCount / workingDays).clamp(0, 1);
}

// ── Mock data for Oct 2025 ────────────────────
final Map<int, DayStatus> _oct2025 = {
  1: DayStatus.present, 2: DayStatus.present, 3: DayStatus.present,
  4: DayStatus.absent, // Sat
  6: DayStatus.present, 7: DayStatus.present, 8: DayStatus.absent,
  9: DayStatus.present, 10: DayStatus.present, 11: DayStatus.leave,
  13: DayStatus.present, 14: DayStatus.present, 15: DayStatus.present,
  16: DayStatus.absent, 17: DayStatus.present, 18: DayStatus.present,
  20: DayStatus.present, 21: DayStatus.present, 22: DayStatus.present,
  23: DayStatus.absent, 24: DayStatus.present, 25: DayStatus.present,
  27: DayStatus.present, 28: DayStatus.present, 29: DayStatus.present,
  30: DayStatus.present, 31: DayStatus.present,
};

// Build a simple dataset across months
MonthData _buildMonth(int year, int month) {
  if (year == 2025 && month == 10) {
    return MonthData(year: year, month: month, statuses: _oct2025);
  }
  // Generate random mock for other months
  final rng = math.Random(year * 100 + month);
  final days = DateTime(year, month + 1, 0).day;
  final Map<int, DayStatus> s = {};
  for (int d = 1; d <= days; d++) {
    final wd = DateTime(year, month, d).weekday;
    if (wd == 7) continue; // Sunday off
    final r = rng.nextDouble();
    if (r < 0.70)
      s[d] = DayStatus.present;
    else if (r < 0.85)
      s[d] = DayStatus.absent;
    else
      s[d] = DayStatus.leave;
  }
  return MonthData(year: year, month: month, statuses: s);
}

// ─────────────────────────────────────────────
// SCREEN
// ─────────────────────────────────────────────
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({Key? key}) : super(key: key);
  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  int _year = 2025;
  int _month = 10;
  late MonthData _data;
  late AnimationController _animCtrl;
  late Animation<double> _progressAnim;

  @override
  void initState() {
    super.initState();
    _data = _buildMonth(_year, _month);
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _progressAnim = CurvedAnimation(
      parent: _animCtrl,
      curve: Curves.easeOutCubic,
    );
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void _changeMonth(int delta) {
    setState(() {
      _month += delta;
      if (_month > 12) {
        _month = 1;
        _year++;
      }
      if (_month < 1) {
        _month = 12;
        _year--;
      }
      _data = _buildMonth(_year, _month);
    });
    _animCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [C.bgTop, C.bgBottom],
            stops: [0.0, 0.45],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Column(
                    children: [
                      _buildCalendarCard(),
                      const SizedBox(height: 16),
                      _buildStatsCard(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── App Bar ──────────────────────────────────
  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Row(
        children: [
          _circleBtn(Icons.arrow_back_ios_new_rounded),
          const Expanded(
            child: Column(
              children: [
                Text(
                  'Attendance',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: C.textDark,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  'Emma Roberts · Grade 7 B',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: C.textMid,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Stack(
            children: [
              _circleBtn(Icons.notifications_outlined),
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: C.absent,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _circleBtn(IconData icon) => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.7),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 18, color: C.textDark),
      );

  // ── Calendar Card ────────────────────────────
  Widget _buildCalendarCard() {
    return Container(
      decoration: BoxDecoration(
        color: C.cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildCalendarHeader(),
          const Divider(height: 1, color: Color(0xFFF0F2FA)),
          _buildWeekdayRow(),
          _buildDaysGrid(),
          const SizedBox(height: 12),
          _buildLegend(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Month title + prev/next
  Widget _buildCalendarHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
      child: Row(
        children: [
          Text(
            '${_data.monthName} $_year',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: C.textDark,
              letterSpacing: -0.3,
            ),
          ),
          const Spacer(),
          _navBtn(Icons.chevron_left_rounded, () => _changeMonth(-1)),
          const SizedBox(width: 4),
          _navBtn(Icons.chevron_right_rounded, () => _changeMonth(1)),
        ],
      ),
    );
  }

  Widget _navBtn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFFF0F2FA),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: C.textMid),
        ),
      );

  // Sun Mon Tue … Sat
  Widget _buildWeekdayRow() {
    const labels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: labels.map((l) {
          final isSun = l == 'Sun';
          return Expanded(
            child: Center(
              child: Text(
                l,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: isSun ? C.sunday.withOpacity(0.7) : C.textLight,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Day cells grid
  Widget _buildDaysGrid() {
    final firstWd = _data.firstWeekday; // 0=Sun
    final totalDays = _data.daysInMonth;
    final today = DateTime.now();
    final isThisMonth = today.year == _year && today.month == _month;

    // Build flat cell list: leading blanks + day cells
    final cells = <Widget>[];

    for (int b = 0; b < firstWd; b++) {
      cells.add(const SizedBox());
    }

    for (int d = 1; d <= totalDays; d++) {
      final weekdayIdx = (firstWd + d - 1) % 7;
      final isSunday = weekdayIdx == 0;
      final isSaturday = weekdayIdx == 6;
      final isToday = isThisMonth && today.day == d;
      final status = _data.statuses[d] ?? DayStatus.none;

      cells.add(_DayCell(
        day: d,
        status: status,
        isSunday: isSunday,
        isSaturday: isSaturday,
        isToday: isToday,
      ));
    }

    // Fill trailing blanks to complete last row
    final remainder = cells.length % 7;
    if (remainder != 0) {
      for (int i = 0; i < 7 - remainder; i++) {
        cells.add(const SizedBox());
      }
    }

    // Build rows
    final rows = <Widget>[];
    for (int i = 0; i < cells.length; i += 7) {
      rows.add(Row(
        children: List.generate(7, (j) => Expanded(child: cells[i + j])),
      ));
      if (i + 7 < cells.length) rows.add(const SizedBox(height: 2));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(children: rows),
    );
  }

  // Legend: Present / Absent / Leave
  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendDot(C.present, 'Present'),
        _divider(),
        _legendDot(C.absent, 'Absent'),
        _divider(),
        _legendDot(C.leave, 'Leave'),
      ],
    );
  }

  Widget _legendDot(Color color, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  fontSize: 12.5,
                  color: C.textMid,
                  fontWeight: FontWeight.w600)),
        ],
      );

  Widget _divider() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Container(width: 1, height: 14, color: const Color(0xFFE0E4F0)),
      );

  // ── Stats Card ───────────────────────────────
  Widget _buildStatsCard() {
    final pct = (_data.attendancePct * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: C.cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Month title
          Text(
            '${_data.monthName} $_year',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: C.textDark,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 14),
          // Attendance percentage label
          Text(
            '$pct% Attendance',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: C.textMid,
            ),
          ),
          const SizedBox(height: 8),
          // Progress bar
          AnimatedBuilder(
            animation: _progressAnim,
            builder: (_, __) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _data.attendancePct * _progressAnim.value,
                minHeight: 8,
                backgroundColor: C.progressBg,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _data.attendancePct >= 0.75 ? C.present : C.absent,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Divider(color: Color(0xFFF0F2FA), height: 1),
          const SizedBox(height: 16),
          // Stats row
          Row(
            children: [
              _statCell('Working Days', '${_data.workingDays}', C.textDark),
              _vertDivider(),
              _statCell('Present', '${_data.presentCount}', C.present),
              _vertDivider(),
              _statCell('Absent', '${_data.absentCount}', C.absent),
            ],
          ),
          if (_data.leaveCount > 0) ...[
            const SizedBox(height: 12),
            const Divider(color: Color(0xFFF0F2FA), height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                _statCell('Leave', '${_data.leaveCount}', C.leave),
                _vertDivider(),
                _statCell(
                  'Attendance %',
                  '$pct%',
                  _data.attendancePct >= 0.75 ? C.present : C.absent,
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _statCell(String label, String value, Color valueColor) => Expanded(
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                color: C.textLight,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: valueColor,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      );

  Widget _vertDivider() => Container(
        width: 1,
        height: 40,
        color: const Color(0xFFF0F2FA),
        margin: const EdgeInsets.symmetric(horizontal: 4),
      );
}

// ─────────────────────────────────────────────
// DAY CELL WIDGET
// ─────────────────────────────────────────────
class _DayCell extends StatelessWidget {
  final int day;
  final DayStatus status;
  final bool isSunday;
  final bool isSaturday;
  final bool isToday;

  const _DayCell({
    required this.day,
    required this.status,
    required this.isSunday,
    required this.isSaturday,
    required this.isToday,
  });

  Color get _dotColor {
    switch (status) {
      case DayStatus.present:
        return C.present;
      case DayStatus.absent:
        return C.absent;
      case DayStatus.leave:
        return C.leave;
      default:
        return Colors.transparent;
    }
  }

  Color get _numberColor {
    if (isSunday) return C.sunday;
    switch (status) {
      case DayStatus.present:
        return C.present;
      case DayStatus.absent:
        return C.absent;
      case DayStatus.leave:
        return C.leave;
      default:
        return C.textMid;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: isToday ? C.present.withOpacity(0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: isToday
            ? Border.all(color: C.present.withOpacity(0.4), width: 1.5)
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$day',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _numberColor,
            ),
          ),
          const SizedBox(height: 3),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: _dotColor,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
