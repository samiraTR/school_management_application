import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// void main() {
//   SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//     statusBarColor: Colors.transparent,
//     statusBarIconBrightness: Brightness.dark,
//   ));
//   runApp(const SchoolApp());
// }

// class SchoolApp extends StatelessWidget {
//   const SchoolApp({Key? key}) : super(key: key);
//   @override
//   Widget build(BuildContext context) => MaterialApp(
//         debugShowCheckedModeBanner: false,
//         theme: ThemeData(
//           useMaterial3: true,
//           fontFamily: 'Nunito',
//           scaffoldBackgroundColor: const Color(0xFFF8F9FF),
//         ),
//         home: const ScheduleScreen(),
//       );
// }

// ─────────────────────────────────────────────
// THEME CONSTANTS
// ─────────────────────────────────────────────
class C {
  static const primary = Color(0xFF4361EE);
  static const surface = Color(0xFFF8F9FF);
  static const cardBg = Colors.white;
  static const textDark = Color(0xFF0D1321);
  static const textMid = Color(0xFF4A5568);
  static const textLight = Color(0xFF9AA5B4);
  static const tiffin = Color(0xFFFF9F1C);
  static const gridLine = Color(0xFFEDF0F7);
  static const nowLine = Color(0xFFEF233C);
}

// ─────────────────────────────────────────────
// DATA MODELS
// ─────────────────────────────────────────────

/// A period defined by start/end in minutes-from-midnight
class Period {
  final String label; // "P1", "Tiffin", etc.
  final int startMin; // e.g. 480 = 08:00
  final int endMin;
  final bool isTiffin;

  const Period({
    required this.label,
    required this.startMin,
    required this.endMin,
    this.isTiffin = false,
  });

  Duration get duration => Duration(minutes: endMin - startMin);
  String get startTime => _fmt(startMin);
  String get endTime => _fmt(endMin);

  static String _fmt(int min) {
    final h = min ~/ 60;
    final m = min % 60;
    final suffix = h < 12 ? 'AM' : 'PM';
    final hh = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '$hh:${m.toString().padLeft(2, '0')} $suffix';
  }
}

/// A scheduled class block on a given day
class ClassBlock {
  final String subject;
  final String teacher;
  final String room;
  final int dayIndex; // 0=Mon … 5=Sat
  final int startMin;
  final int endMin;
  final Color color;

  const ClassBlock({
    required this.subject,
    required this.teacher,
    required this.room,
    required this.dayIndex,
    required this.startMin,
    required this.endMin,
    required this.color,
  });
}

// ─────────────────────────────────────────────
// SCHEDULE DATA  (6-day week, 7 periods)
// ─────────────────────────────────────────────

/// 7 periods: P1-P4 | Tiffin | P5-P7
const List<Period> kPeriods = [
  Period(label: 'P1', startMin: 480, endMin: 525), // 08:00–08:45
  Period(label: 'P2', startMin: 525, endMin: 570), // 08:45–09:30
  Period(label: 'P3', startMin: 570, endMin: 615), // 09:30–10:15
  Period(label: 'P4', startMin: 615, endMin: 660), // 10:15–11:00
  Period(
      label: 'Tiffin',
      startMin: 720,
      endMin: 750,
      isTiffin: true), // 12:00–12:30
  Period(label: 'P5', startMin: 750, endMin: 795), // 12:30–13:15
  Period(label: 'P6', startMin: 795, endMin: 840), // 13:15–14:00
  Period(label: 'P7', startMin: 840, endMin: 885), // 14:00–14:45
];

// Day labels (Mon-Sat)
const List<String> kDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
const List<String> kDaysFull = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday'
];

final List<ClassBlock> kClasses = [
  // ── Monday
  ClassBlock(
      subject: 'Mathematics',
      teacher: 'Mr. Rahman',
      room: 'R-101',
      dayIndex: 0,
      startMin: 480,
      endMin: 525,
      color: const Color(0xFF4361EE)),
  ClassBlock(
      subject: 'Physics',
      teacher: 'Ms. Khatun',
      room: 'R-203',
      dayIndex: 0,
      startMin: 525,
      endMin: 570,
      color: const Color(0xFF0ABFA3)),
  ClassBlock(
      subject: 'English',
      teacher: 'Mr. Hossain',
      room: 'R-102',
      dayIndex: 0,
      startMin: 570,
      endMin: 615,
      color: const Color(0xFFF72585)),
  ClassBlock(
      subject: 'Chemistry',
      teacher: 'Ms. Parvin',
      room: 'Lab-1',
      dayIndex: 0,
      startMin: 615,
      endMin: 660,
      color: const Color(0xFF7048E8)),
  ClassBlock(
      subject: 'History',
      teacher: 'Mr. Alam',
      room: 'R-104',
      dayIndex: 0,
      startMin: 750,
      endMin: 795,
      color: const Color(0xFFF79009)),
  ClassBlock(
      subject: 'Computer Sc',
      teacher: 'Ms. Akter',
      room: 'Lab-2',
      dayIndex: 0,
      startMin: 795,
      endMin: 840,
      color: const Color(0xFF3BC9DB)),
  ClassBlock(
      subject: 'Art',
      teacher: 'Mr. Kamal',
      room: 'R-105',
      dayIndex: 0,
      startMin: 840,
      endMin: 885,
      color: const Color(0xFFE84855)),

  // ── Tuesday
  ClassBlock(
      subject: 'Biology',
      teacher: 'Ms. Sultana',
      room: 'Lab-1',
      dayIndex: 1,
      startMin: 480,
      endMin: 525,
      color: const Color(0xFF12B76A)),
  ClassBlock(
      subject: 'Mathematics',
      teacher: 'Mr. Rahman',
      room: 'R-101',
      dayIndex: 1,
      startMin: 525,
      endMin: 570,
      color: const Color(0xFF4361EE)),
  ClassBlock(
      subject: 'Physics',
      teacher: 'Ms. Khatun',
      room: 'R-203',
      dayIndex: 1,
      startMin: 570,
      endMin: 615,
      color: const Color(0xFF0ABFA3)),
  ClassBlock(
      subject: 'English',
      teacher: 'Mr. Hossain',
      room: 'R-102',
      dayIndex: 1,
      startMin: 615,
      endMin: 660,
      color: const Color(0xFFF72585)),
  ClassBlock(
      subject: 'Chemistry',
      teacher: 'Ms. Parvin',
      room: 'Lab-1',
      dayIndex: 1,
      startMin: 750,
      endMin: 795,
      color: const Color(0xFF7048E8)),
  ClassBlock(
      subject: 'History',
      teacher: 'Mr. Alam',
      room: 'R-104',
      dayIndex: 1,
      startMin: 795,
      endMin: 840,
      color: const Color(0xFFF79009)),
  ClassBlock(
      subject: 'Computer Sc',
      teacher: 'Ms. Akter',
      room: 'Lab-2',
      dayIndex: 1,
      startMin: 840,
      endMin: 885,
      color: const Color(0xFF3BC9DB)),

  // ── Wednesday
  ClassBlock(
      subject: 'English',
      teacher: 'Mr. Hossain',
      room: 'R-102',
      dayIndex: 2,
      startMin: 480,
      endMin: 525,
      color: const Color(0xFFF72585)),
  ClassBlock(
      subject: 'History',
      teacher: 'Mr. Alam',
      room: 'R-104',
      dayIndex: 2,
      startMin: 525,
      endMin: 570,
      color: const Color(0xFFF79009)),
  ClassBlock(
      subject: 'Mathematics',
      teacher: 'Mr. Rahman',
      room: 'R-101',
      dayIndex: 2,
      startMin: 570,
      endMin: 615,
      color: const Color(0xFF4361EE)),
  ClassBlock(
      subject: 'Biology',
      teacher: 'Ms. Sultana',
      room: 'Lab-1',
      dayIndex: 2,
      startMin: 615,
      endMin: 660,
      color: const Color(0xFF12B76A)),
  ClassBlock(
      subject: 'Art',
      teacher: 'Mr. Kamal',
      room: 'R-105',
      dayIndex: 2,
      startMin: 750,
      endMin: 795,
      color: const Color(0xFFE84855)),
  ClassBlock(
      subject: 'Physics',
      teacher: 'Ms. Khatun',
      room: 'R-203',
      dayIndex: 2,
      startMin: 795,
      endMin: 840,
      color: const Color(0xFF0ABFA3)),
  ClassBlock(
      subject: 'Chemistry',
      teacher: 'Ms. Parvin',
      room: 'Lab-1',
      dayIndex: 2,
      startMin: 840,
      endMin: 885,
      color: const Color(0xFF7048E8)),

  // ── Thursday
  ClassBlock(
      subject: 'Computer Sc',
      teacher: 'Ms. Akter',
      room: 'Lab-2',
      dayIndex: 3,
      startMin: 480,
      endMin: 525,
      color: const Color(0xFF3BC9DB)),
  ClassBlock(
      subject: 'English',
      teacher: 'Mr. Hossain',
      room: 'R-102',
      dayIndex: 3,
      startMin: 525,
      endMin: 570,
      color: const Color(0xFFF72585)),
  ClassBlock(
      subject: 'Biology',
      teacher: 'Ms. Sultana',
      room: 'Lab-1',
      dayIndex: 3,
      startMin: 570,
      endMin: 615,
      color: const Color(0xFF12B76A)),
  ClassBlock(
      subject: 'Physics',
      teacher: 'Ms. Khatun',
      room: 'R-203',
      dayIndex: 3,
      startMin: 615,
      endMin: 660,
      color: const Color(0xFF0ABFA3)),
  ClassBlock(
      subject: 'Mathematics',
      teacher: 'Mr. Rahman',
      room: 'R-101',
      dayIndex: 3,
      startMin: 750,
      endMin: 795,
      color: const Color(0xFF4361EE)),
  ClassBlock(
      subject: 'Art',
      teacher: 'Mr. Kamal',
      room: 'R-105',
      dayIndex: 3,
      startMin: 795,
      endMin: 840,
      color: const Color(0xFFE84855)),
  ClassBlock(
      subject: 'History',
      teacher: 'Mr. Alam',
      room: 'R-104',
      dayIndex: 3,
      startMin: 840,
      endMin: 885,
      color: const Color(0xFFF79009)),

  // ── Friday
  ClassBlock(
      subject: 'Chemistry',
      teacher: 'Ms. Parvin',
      room: 'Lab-1',
      dayIndex: 4,
      startMin: 480,
      endMin: 525,
      color: const Color(0xFF7048E8)),
  ClassBlock(
      subject: 'Biology',
      teacher: 'Ms. Sultana',
      room: 'Lab-1',
      dayIndex: 4,
      startMin: 525,
      endMin: 570,
      color: const Color(0xFF12B76A)),
  ClassBlock(
      subject: 'Art',
      teacher: 'Mr. Kamal',
      room: 'R-105',
      dayIndex: 4,
      startMin: 570,
      endMin: 615,
      color: const Color(0xFFE84855)),
  ClassBlock(
      subject: 'Computer Sc',
      teacher: 'Ms. Akter',
      room: 'Lab-2',
      dayIndex: 4,
      startMin: 615,
      endMin: 660,
      color: const Color(0xFF3BC9DB)),
  ClassBlock(
      subject: 'Physics',
      teacher: 'Ms. Khatun',
      room: 'R-203',
      dayIndex: 4,
      startMin: 750,
      endMin: 795,
      color: const Color(0xFF0ABFA3)),
  ClassBlock(
      subject: 'English',
      teacher: 'Mr. Hossain',
      room: 'R-102',
      dayIndex: 4,
      startMin: 795,
      endMin: 840,
      color: const Color(0xFFF72585)),
  ClassBlock(
      subject: 'Mathematics',
      teacher: 'Mr. Rahman',
      room: 'R-101',
      dayIndex: 4,
      startMin: 840,
      endMin: 885,
      color: const Color(0xFF4361EE)),

  // ── Saturday
  ClassBlock(
      subject: 'History',
      teacher: 'Mr. Alam',
      room: 'R-104',
      dayIndex: 5,
      startMin: 480,
      endMin: 525,
      color: const Color(0xFFF79009)),
  ClassBlock(
      subject: 'Computer Sc',
      teacher: 'Ms. Akter',
      room: 'Lab-2',
      dayIndex: 5,
      startMin: 525,
      endMin: 570,
      color: const Color(0xFF3BC9DB)),
  ClassBlock(
      subject: 'Chemistry',
      teacher: 'Ms. Parvin',
      room: 'Lab-1',
      dayIndex: 5,
      startMin: 570,
      endMin: 615,
      color: const Color(0xFF7048E8)),
  ClassBlock(
      subject: 'Mathematics',
      teacher: 'Mr. Rahman',
      room: 'R-101',
      dayIndex: 5,
      startMin: 615,
      endMin: 660,
      color: const Color(0xFF4361EE)),
  ClassBlock(
      subject: 'Biology',
      teacher: 'Ms. Sultana',
      room: 'Lab-1',
      dayIndex: 5,
      startMin: 750,
      endMin: 795,
      color: const Color(0xFF12B76A)),
  ClassBlock(
      subject: 'History',
      teacher: 'Mr. Alam',
      room: 'R-104',
      dayIndex: 5,
      startMin: 795,
      endMin: 840,
      color: const Color(0xFFF79009)),
  ClassBlock(
      subject: 'Art',
      teacher: 'Mr. Kamal',
      room: 'R-105',
      dayIndex: 5,
      startMin: 840,
      endMin: 885,
      color: const Color(0xFFE84855)),
];

// ─────────────────────────────────────────────
// LAYOUT CONSTANTS
// ─────────────────────────────────────────────
const double kTimeColW = 56.0; // left time-label column
const double kDayRowH = 56.0; // top day-header row height
const double kRowH = 88.0; // height per period row
const double kTiffinH = 40.0; // tiffin row is slimmer
const double kDayColW = 148.0; // width of each day column

// Maps periodIndex → top offset in the scrollable grid
double _periodTop(int idx) {
  double y = 0;
  for (int i = 0; i < idx; i++) {
    y += kPeriods[i].isTiffin ? kTiffinH : kRowH;
  }
  return y;
}

double get _totalGridH {
  double h = 0;
  for (final p in kPeriods) {
    h += p.isTiffin ? kTiffinH : kRowH;
  }
  return h;
}

// ─────────────────────────────────────────────
// SCHEDULE SCREEN
// ─────────────────────────────────────────────
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({Key? key}) : super(key: key);

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with SingleTickerProviderStateMixin {
  final _vertScroll = ScrollController(); // period rows (vertical)
  final _horizScroll = ScrollController(); // day columns (horizontal)
  final _headerScroll = ScrollController(); // day header (sync with horiz)
  final _timeScroll = ScrollController(); // time col (sync with vert)

  int _selectedDay = DateTime.now().weekday - 1; // 0=Mon
  ClassBlock? _tapped;

  @override
  void initState() {
    super.initState();
    // Sync horizontal scrolls
    _horizScroll.addListener(() {
      if (_headerScroll.hasClients &&
          _headerScroll.offset != _horizScroll.offset) {
        _headerScroll.jumpTo(_horizScroll.offset);
      }
    });
    // Sync vertical scrolls
    _vertScroll.addListener(() {
      if (_timeScroll.hasClients && _timeScroll.offset != _vertScroll.offset) {
        _timeScroll.jumpTo(_vertScroll.offset);
      }
    });
    // Scroll to today
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetX = (_selectedDay * kDayColW) -
          (MediaQuery.of(context).size.width - kTimeColW) / 2 +
          kDayColW / 2;
      if (_horizScroll.hasClients) {
        _horizScroll.animateTo(
          targetX.clamp(0, _horizScroll.position.maxScrollExtent),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _vertScroll.dispose();
    _horizScroll.dispose();
    _headerScroll.dispose();
    _timeScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            _buildWeekStrip(),
            const SizedBox(height: 4),
            Expanded(child: _buildCalendarGrid()),
          ],
        ),
      ),
      // Detail bottom sheet when a class is tapped
      bottomSheet: _tapped != null ? _buildDetailSheet(_tapped!) : null,
    );
  }

  // ── App Bar ─────────────────────────────────
  Widget _buildAppBar() {
    final now = DateTime.now();
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Class Schedule',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: C.textDark,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                '${months[now.month - 1]} ${now.year}  •  Class 10-A',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: C.textLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Spacer(),
          _pill(Icons.today_rounded, 'Today', onTap: _scrollToToday),
          const SizedBox(width: 8),
          _iconBtn(Icons.search_rounded),
        ],
      ),
    );
  }

  Widget _pill(IconData icon, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: C.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: C.primary),
            const SizedBox(width: 5),
            Text(label,
                style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: C.primary)),
          ],
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon) => Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(11),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Icon(icon, color: C.textDark, size: 18),
      );

  void _scrollToToday() {
    final idx = DateTime.now().weekday - 1;
    setState(() => _selectedDay = idx);
    final targetX = (idx * kDayColW) -
        (MediaQuery.of(context).size.width - kTimeColW) / 2 +
        kDayColW / 2;
    _horizScroll.animateTo(
      targetX.clamp(0.0, _horizScroll.position.maxScrollExtent),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  // ── Week Strip (day selector) ────────────────
  Widget _buildWeekStrip() {
    final today = DateTime.now().weekday - 1; // 0=Mon
    return SizedBox(
      height: 70,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        scrollDirection: Axis.horizontal,
        itemCount: 6,
        itemBuilder: (_, i) {
          final isToday = i == today;
          final isSelected = i == _selectedDay;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedDay = i);
              final targetX = (i * kDayColW) -
                  (MediaQuery.of(context).size.width - kTimeColW) / 2 +
                  kDayColW / 2;
              _horizScroll.animateTo(
                targetX.clamp(0.0, _horizScroll.position.maxScrollExtent),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
              );
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected
                    ? C.primary
                    : isToday
                        ? C.primary.withOpacity(0.08)
                        : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: isToday && !isSelected
                    ? Border.all(color: C.primary, width: 1.5)
                    : null,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: C.primary.withOpacity(0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        )
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    kDays[i],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : C.textLight,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${i + 12}', // mock date numbers
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: isSelected ? Colors.white : C.textDark,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Main Calendar Grid ───────────────────────
  Widget _buildCalendarGrid() {
    return Column(
      children: [
        // ── Sticky header row (day names)
        Row(
          children: [
            SizedBox(width: kTimeColW), // spacer above time col
            Expanded(
              child: SingleChildScrollView(
                controller: _headerScroll,
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                child: _buildDayHeaders(),
              ),
            ),
          ],
        ),
        // ── Divider
        Container(height: 1, color: C.gridLine),
        // ── Scrollable body
        Expanded(
          child: SingleChildScrollView(
            controller: _vertScroll,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Time column (sticky via sync scroll)
                SizedBox(
                  width: kTimeColW,
                  child: _buildTimeColumn(),
                ),
                // Day columns grid
                Expanded(
                  child: SingleChildScrollView(
                    controller: _horizScroll,
                    scrollDirection: Axis.horizontal,
                    child: _buildDayGrid(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Day header row ───────────────────────────
  Widget _buildDayHeaders() {
    final today = DateTime.now().weekday - 1;
    return Row(
      children: List.generate(6, (i) {
        final isToday = i == today;
        final isSelected = i == _selectedDay;
        return Container(
          width: kDayColW,
          height: kDayRowH - 1,
          decoration: BoxDecoration(
            color:
                isSelected ? C.primary.withOpacity(0.05) : Colors.transparent,
            border: Border(
              right: BorderSide(color: C.gridLine, width: 1),
              bottom: isSelected
                  ? const BorderSide(color: C.primary, width: 2.5)
                  : BorderSide.none,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  kDays[i].toUpperCase(),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: isSelected ? C.primary : C.textLight,
                  ),
                ),
                const SizedBox(height: 2),
                if (isToday)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: C.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        );
      }),
    );
  }

  // ── Time column ──────────────────────────────
  Widget _buildTimeColumn() {
    return SizedBox(
      height: _totalGridH,
      child: Stack(
        children: List.generate(kPeriods.length, (i) {
          final p = kPeriods[i];
          final top = _periodTop(i);
          final rowH = p.isTiffin ? kTiffinH : kRowH;
          return Positioned(
            top: top,
            left: 0,
            right: 0,
            height: rowH,
            child: Container(
              alignment: Alignment.topCenter,
              padding: const EdgeInsets.only(top: 8),
              child: p.isTiffin
                  ? const SizedBox.shrink()
                  : Column(
                      children: [
                        Text(
                          p.startTime,
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: C.textLight,
                          ),
                        ),
                      ],
                    ),
            ),
          );
        }),
      ),
    );
  }

  // ── Main day grid ────────────────────────────
  Widget _buildDayGrid() {
    return SizedBox(
      width: kDayColW * 6,
      height: _totalGridH,
      child: Stack(
        children: [
          // Background grid (horizontal period dividers + vertical day dividers)
          _buildGridBackground(),
          // Tiffin banner
          _buildTiffinBanner(),
          // Class blocks
          ..._buildClassBlocks(),
          // "Now" indicator line
          _buildNowLine(),
        ],
      ),
    );
  }

  // ── Grid background ──────────────────────────
  Widget _buildGridBackground() {
    return SizedBox(
      width: kDayColW * 6,
      height: _totalGridH,
      child: CustomPaint(painter: _GridPainter()),
    );
  }

  // ── Tiffin banner ────────────────────────────
  Widget _buildTiffinBanner() {
    final idx = kPeriods.indexWhere((p) => p.isTiffin);
    final top = _periodTop(idx);
    return Positioned(
      top: top,
      left: 0,
      right: 0,
      height: kTiffinH,
      child: Container(
        color: C.tiffin.withOpacity(0.08),
        child: Row(
          children: [
            // repeating label across each column
            ...List.generate(
                6,
                (_) => SizedBox(
                      width: kDayColW,
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lunch_dining_rounded,
                                size: 13, color: C.tiffin),
                            const SizedBox(width: 4),
                            Text(
                              'Tiffin  12:00–12:30',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: C.tiffin,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
          ],
        ),
      ),
    );
  }

  // ── Class blocks ─────────────────────────────
  List<Widget> _buildClassBlocks() {
    return kClasses.map((block) {
      // Find which period rows this block spans
      final periodIdx =
          kPeriods.indexWhere((p) => p.startMin == block.startMin);
      if (periodIdx == -1) return const SizedBox.shrink();
      final top = _periodTop(periodIdx);
      final p = kPeriods[periodIdx];
      final rowH = p.isTiffin ? kTiffinH : kRowH;
      final isSelected = _selectedDay == block.dayIndex;

      return Positioned(
        top: top + 5,
        left: block.dayIndex * kDayColW + 5,
        width: kDayColW - 10,
        height: rowH - 10,
        child: GestureDetector(
          onTap: () =>
              setState(() => _tapped = _tapped == block ? null : block),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: block.color.withOpacity(isSelected ? 0.18 : 0.10),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: block.color.withOpacity(isSelected ? 0.7 : 0.3),
                width: isSelected ? 2 : 1.2,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: block.color.withOpacity(0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      )
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Stack(
                children: [
                  // Left accent bar
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 4,
                    child: Container(color: block.color),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 7, 6, 7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          block.subject,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: block.color,
                            height: 1.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          block.room,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: block.color.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }).toList();
  }

  // ── "Now" time indicator line ─────────────────
  Widget _buildNowLine() {
    final now = DateTime.now();
    final nowMin = now.hour * 60 + now.minute;
    // Find position
    double? top;
    for (int i = 0; i < kPeriods.length; i++) {
      final p = kPeriods[i];
      if (nowMin >= p.startMin && nowMin < p.endMin) {
        final frac = (nowMin - p.startMin) / (p.endMin - p.startMin);
        final rowH = p.isTiffin ? kTiffinH : kRowH;
        top = _periodTop(i) + frac * rowH;
        break;
      }
    }
    if (top == null) return const SizedBox.shrink();
    return Positioned(
      top: top,
      left: 0,
      right: 0,
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: C.nowLine,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Container(
              height: 2,
              color: C.nowLine,
            ),
          ),
        ],
      ),
    );
  }

  // ── Detail Bottom Sheet ──────────────────────
  Widget _buildDetailSheet(ClassBlock block) {
    final periodIdx = kPeriods.indexWhere((p) => p.startMin == block.startMin);
    final period = periodIdx >= 0 ? kPeriods[periodIdx] : null;
    return GestureDetector(
      onTap: () => setState(() => _tapped = null),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: block.color.withOpacity(0.2),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: block.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.menu_book_rounded,
                      color: block.color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        block.subject,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: C.textDark,
                        ),
                      ),
                      Text(
                        block.teacher,
                        style: const TextStyle(
                          fontSize: 13,
                          color: C.textMid,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: block.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    kDays[block.dayIndex],
                    style: TextStyle(
                      color: block.color,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: Colors.grey.shade100),
            const SizedBox(height: 12),
            Row(
              children: [
                _detailChip(
                    Icons.access_time_rounded,
                    period != null
                        ? '${period.startTime} – ${period.endTime}'
                        : '—',
                    block.color),
                const SizedBox(width: 12),
                _detailChip(Icons.room_rounded, block.room, block.color),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _detailChip(IconData icon, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// GRID PAINTER
// ─────────────────────────────────────────────
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = C.gridLine
      ..strokeWidth = 1;

    // Horizontal period dividers
    double y = 0;
    for (int i = 0; i < kPeriods.length; i++) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
      y += kPeriods[i].isTiffin ? kTiffinH : kRowH;
    }
    canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);

    // Vertical day dividers
    for (int d = 1; d < 6; d++) {
      final x = d * kDayColW;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}
