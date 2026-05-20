import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_management_application/Features/Attendance/attendance_screen.dart';
import 'package:school_management_application/Features/Leave/leave_screen.dart';
import 'package:school_management_application/full_schedule.dart';
import 'package:school_management_application/models/activity_item.dart';
import 'package:school_management_application/models/feature_tile.dart';
import 'package:school_management_application/models/user_model.dart';

// void main() {
//   SystemChrome.setSystemUIOverlayStyle(
//     const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//     ),
//   );
//   runApp(const SchoolApp());
// }

// class SchoolApp extends StatelessWidget {
//   const SchoolApp({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       theme: AppTheme.lightTheme,
//       home: const HomePage(),
//     );
//   }
// }

// ─────────────────────────────────────────────
// THEME
// ─────────────────────────────────────────────
class AppTheme {
  static const Color primary = Color(0xFF4361EE);
  static const Color secondary = Color(0xFF3BC9DB);
  static const Color accent = Color(0xFFF72585);
  static const Color surface = Color(0xFFF8F9FF);
  static const Color cardBg = Colors.white;
  static const Color textDark = Color(0xFF0D1321);
  static const Color textMid = Color(0xFF4A5568);
  static const Color textLight = Color(0xFF9AA5B4);

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: surface,
        fontFamily: 'Nunito',
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.light,
        ),
      );
}

// ─────────────────────────────────────────────
// MODELS
// ─────────────────────────────────────────────

// ─────────────────────────────────────────────
// DATA
// ─────────────────────────────────────────────
const AppUser currentUser = AppUser(
  name: 'John Doe',
  subtitle: 'Class 10 – Section A',
  avatarUrl:
      'https://api.dicebear.com/7.x/notionists/png?seed=john&backgroundColor=b6e3f4',
  role: UserRole.student,
  userId: '',
  email: '',
  userPass: '',
  userPhone: '',
  studentInfo: const StudentInfo(
    studentClass: 'Class 10',
    rollNumber: '12345',
    section: 'Section A',
    studentId: 'STU001',
  ),
  teacherInfo: TeacherInfo(
      subject: "Mathematics",
      experience: "2year",
      assignedClasses: ["IX"],
      teacherName: "Zulfiqar Rahman",
      teacherShift: "Morning",
      teacherSubject: "Mathematics",
      jobId: "T001",
      teacherDesignation: "Senior Teacher"),
);

final List<FeatureTile> studentFeatures = [
  const FeatureTile(
    label: 'Assignment',
    icon: Icons.assignment_rounded,
    color: Color(0xFFEEF2FF),
    iconColor: Color(0xFF4361EE),
    badge: '3',
  ),
  const FeatureTile(
    label: 'Transport',
    icon: Icons.directions_bus_rounded,
    color: Color(0xFFE8FFF3),
    iconColor: Color(0xFF12B76A),
  ),
  const FeatureTile(
    label: 'Exam',
    icon: Icons.quiz_rounded,
    color: Color(0xFFFFF4E5),
    iconColor: Color(0xFFF79009),
    badge: '!',
  ),
  const FeatureTile(
    label: 'Attendance',
    icon: Icons.fact_check_rounded,
    color: Color(0xFFF0FDF9),
    iconColor: Color(0xFF0ABFA3),
  ),
  const FeatureTile(
    label: 'Leave',
    icon: Icons.beach_access_rounded,
    color: Color(0xFFFFF0F9),
    iconColor: Color(0xFFF72585),
  ),
  const FeatureTile(
    label: 'Library',
    icon: Icons.local_library_rounded,
    color: Color(0xFFF5F0FF),
    iconColor: Color(0xFF7048E8),
  ),
  const FeatureTile(
    label: 'Homework',
    icon: Icons.edit_note_rounded,
    color: Color(0xFFE8F4FD),
    iconColor: Color(0xFF0284C7),
  ),
  const FeatureTile(
    label: 'Schedule',
    icon: Icons.calendar_month_rounded,
    color: Color(0xFFFFF0EB),
    iconColor: Color(0xFFE84855),
  ),
];

final List<ActivityItem> recentActivity = [
  const ActivityItem(
    title: 'Math Assignment Due',
    subtitle: 'Chapter 5 – Quadratic Equations',
    time: 'Tomorrow',
    icon: Icons.assignment_late_rounded,
    color: Color(0xFF4361EE),
  ),
  const ActivityItem(
    title: 'New Exam Schedule',
    subtitle: 'Mid-term exams starting Nov 12',
    time: '2h ago',
    icon: Icons.event_note_rounded,
    color: Color(0xFFF79009),
  ),
  const ActivityItem(
    title: 'Library Book Return',
    subtitle: '"The Great Gatsby" due today',
    time: 'Today',
    icon: Icons.bookmark_remove_rounded,
    color: Color(0xFFF72585),
  ),
];

// ─────────────────────────────────────────────
// HOME PAGE
// ─────────────────────────────────────────────
class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppTheme.surface,
        body: CustomScrollView(
          slivers: [
            // ── Header ──
            SliverToBoxAdapter(child: _buildHeader()),
            // ── Stats Strip ──
            SliverToBoxAdapter(child: _buildStatsStrip()),
            // ── Section: Quick Access ──
            SliverToBoxAdapter(
              child: _sectionHeader('Quick Access', 'See all'),
            ),
            // ── Feature Grid ──
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _FeatureCard(
                    tile: studentFeatures[i],
                    onTap: () => onSelectNavigation(studentFeatures[i].label),
                  ),
                  childCount: studentFeatures.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.82,
                ),
              ),
            ),
            // ── Section: Today's Schedule ──
            SliverToBoxAdapter(
              child: _sectionHeader("Today's Classes", 'Full schedule'),
            ),
            SliverToBoxAdapter(child: _buildScheduleStrip()),
            // ── Section: Recent Activity ──
            SliverToBoxAdapter(
              child: _sectionHeader('Recent Activity', 'View all'),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _ActivityCard(item: recentActivity[i]),
                  childCount: recentActivity.length,
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  // ── Header ──────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(
        children: [
          // Avatar
          Stack(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppTheme.primary, AppTheme.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.network(
                    currentUser.avatarUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: const Color(0xFF12B76A),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          // Name + role
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Good morning 👋',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textLight,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  currentUser.name,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                ),
                Text(
                  currentUser.subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textMid,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // Notification bell
          _iconButton(
            icon: Icons.notifications_outlined,
            badge: true,
          ),
          const SizedBox(width: 8),
          _iconButton(icon: Icons.tune_rounded),
        ],
      ),
    );
  }

  void onSelectNavigation(String label) {
    // Handle feature navigation based on label
    switch (label) {
      case 'Assignment':
        // Navigate to Assignment screen
        break;
      case 'Transport':
        // Navigate to Transport screen
        break;
      case 'Exam':
        // Navigate to Exam screen
        break;
      case 'Attendance':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AttendanceScreen()),
        );
        break;
      case 'Leave':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LeaveApplicationScreen()),
        );
        break;
      case 'Library':
        // Navigate to Library screen
        break;
      case 'Homework':
        // Navigate to Homework screen
        break;
      case 'Schedule':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ScheduleScreen()),
        );
        break;
      default:
    }
  }

  Widget _iconButton({required IconData icon, bool badge = false}) {
    return Stack(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, color: AppTheme.textDark, size: 20),
        ),
        if (badge)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 9,
              height: 9,
              decoration: const BoxDecoration(
                color: AppTheme.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }

  // ── Stats Strip ──────────────────────────────
  Widget _buildStatsStrip() {
    final stats = [
      ('92%', 'Attendance'),
      ('8', 'Assignments'),
      ('A+', 'Last Grade'),
    ];
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4361EE), Color(0xFF3A86FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: List.generate(stats.length * 2 - 1, (i) {
          if (i.isOdd) {
            return Container(
              width: 1,
              height: 36,
              color: Colors.white.withOpacity(0.25),
            );
          }
          final s = stats[i ~/ 2];
          return Expanded(
            child: Column(
              children: [
                Text(
                  s.$1,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s.$2,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.white.withOpacity(0.75),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ── Section Header ───────────────────────────
  Widget _sectionHeader(String title, String action) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          InkWell(
            onTap: () => _onSectionAction(action),
            child: Text(
              action,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onSectionAction(String action) {
    switch (action) {
      case 'Full schedule':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ScheduleScreen()),
        );
        break;
      // case ''
      case 'See all':
        // Navigate to features page
        break;
      default:
    }
  }

  // ── Schedule Strip ───────────────────────────
  Widget _buildScheduleStrip() {
    final classes = [
      ('Math', '08:00', 'Mr. Rahman', const Color(0xFF4361EE)),
      ('Physics', '09:30', 'Ms. Khatun', const Color(0xFF0ABFA3)),
      ('English', '11:00', 'Mr. Hossain', const Color(0xFFF72585)),
      ('CS', '13:00', 'Ms. Akter', const Color(0xFFF79009)),
    ];
    return SizedBox(
      height: 108,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: classes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (ctx, i) {
          final c = classes[i];
          final isNow = i == 1;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 130,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isNow ? c.$4 : AppTheme.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: isNow
                  ? null
                  : Border.all(color: Colors.grey.shade100, width: 1.5),
              boxShadow: isNow
                  ? [
                      BoxShadow(
                        color: c.$4.withOpacity(0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      )
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      )
                    ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      c.$1,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: isNow ? Colors.white : AppTheme.textDark,
                      ),
                    ),
                    if (isNow)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'NOW',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.$3,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isNow
                            ? Colors.white.withOpacity(0.8)
                            : AppTheme.textLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 11,
                          color: isNow
                              ? Colors.white.withOpacity(0.7)
                              : AppTheme.textLight,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          c.$2,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: isNow
                                ? Colors.white.withOpacity(0.9)
                                : AppTheme.textMid,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Bottom Nav ───────────────────────────────
  Widget _buildBottomNav() {
    final items = [
      (Icons.home_rounded, Icons.home_outlined, 'Home'),
      (Icons.calendar_month_rounded, Icons.calendar_month_outlined, 'Schedule'),
      (Icons.chat_bubble_rounded, Icons.chat_bubble_outline_rounded, 'Chat'),
      (Icons.person_rounded, Icons.person_outline_rounded, 'Profile'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final selected = _currentIndex == i;
              return GestureDetector(
                onTap: () => setState(() => _currentIndex = i),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppTheme.primary.withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected ? items[i].$1 : items[i].$2,
                        color: selected ? AppTheme.primary : AppTheme.textLight,
                        size: 22,
                      ),
                      if (selected) ...[
                        const SizedBox(width: 6),
                        Text(
                          items[i].$3,
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// FEATURE CARD
// ─────────────────────────────────────────────
class _FeatureCard extends StatelessWidget {
  final FeatureTile tile;
  final VoidCallback onTap;

  const _FeatureCard({required this.tile, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: tile.color,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: tile.iconColor.withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(tile.icon, color: tile.iconColor, size: 26),
              ),
              if (tile.badge != null)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    constraints:
                        const BoxConstraints(minWidth: 18, minHeight: 18),
                    decoration: const BoxDecoration(
                      color: AppTheme.accent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      tile.badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            tile.label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMid,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ACTIVITY CARD
// ─────────────────────────────────────────────
class _ActivityCard extends StatelessWidget {
  final ActivityItem item;
  const _ActivityCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: item.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(item.icon, color: item.color, size: 22),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textLight,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            item.time,
            style: TextStyle(
              fontSize: 11,
              color: item.color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
