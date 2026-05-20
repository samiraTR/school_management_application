import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;

import 'package:school_management_application/utils/theme_constants.dart';

class LeaveApplicationScreen extends StatefulWidget {
  const LeaveApplicationScreen({Key? key}) : super(key: key);
  @override
  State<LeaveApplicationScreen> createState() => _LeaveApplicationScreenState();
}

class _LeaveApplicationScreenState extends State<LeaveApplicationScreen>
    with SingleTickerProviderStateMixin {
  // ── Controllers ──────────────────────────────
  final _subjectCtrl = TextEditingController();
  final _nameCtrl = TextEditingController(text: 'John Doe');
  final _classCtrl = TextEditingController(text: '10 – A');
  final _rollCtrl = TextEditingController(text: '15');
  final _reasonCtrl = TextEditingController();
  final _fromDateCtrl = TextEditingController();
  final _toDateCtrl = TextEditingController();
  final _regardsCtrl = TextEditingController(text: 'John Doe');
  final _parentCtrl = TextEditingController(text: 'Mr. Aminul Doe');

  DateTime? _fromDate;
  DateTime? _toDate;
  bool _submitted = false;

  late AnimationController _fadeCtrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);

    _subjectCtrl.text = 'Grant of Leave for Personal Reason';
  }

  @override
  void dispose() {
    for (final c in [
      _subjectCtrl,
      _nameCtrl,
      _classCtrl,
      _rollCtrl,
      _reasonCtrl,
      _fromDateCtrl,
      _toDateCtrl,
      _regardsCtrl,
      _parentCtrl,
    ]) {
      c.dispose();
    }
    _fadeCtrl.dispose();
    super.dispose();
  }

  // ── Date picker helper ────────────────────────
  Future<void> _pickDate(
      BuildContext ctx, TextEditingController ctrl, bool isFrom) async {
    final init =
        isFrom ? (_fromDate ?? DateTime.now()) : (_toDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: ctx,
      initialDate: init,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (_, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: C.accent,
            onSurface: C.ink,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isFrom)
          _fromDate = picked;
        else
          _toDate = picked;
        ctrl.text = _fmtDate(picked);
      });
    }
  }

  String _fmtDate(DateTime d) {
    const months = [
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
      'December'
    ];
    return '${d.day} ${months[d.month - 1]}, ${d.year}';
  }

  String get _todayStr => _fmtDate(DateTime.now());

  // ── Days count ────────────────────────────────
  String get _dayCount {
    if (_fromDate == null || _toDate == null) return '___';
    final diff = _toDate!.difference(_fromDate!).inDays + 1;
    return '$diff day${diff == 1 ? '' : 's'}';
  }

  // ── Submit ────────────────────────────────────
  void _submit() {
    if (_reasonCtrl.text.trim().isEmpty ||
        _fromDateCtrl.text.isEmpty ||
        _toDateCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill in all required fields.'),
          backgroundColor: C.red,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }
    setState(() => _submitted = true);
    Future.delayed(const Duration(milliseconds: 300), () {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Application submitted successfully!'),
          backgroundColor: const Color(0xFF2D6A4F),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        // backgroundColor: const Color(0xFFE8E0D0),
        body: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: SingleChildScrollView(
                    // padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    child: _buildPaper(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Top bar ──────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: const BoxDecoration(
        color: C.accent,
        boxShadow: [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3))
        ],
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).pop(),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Leave Application',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.2,
              ),
            ),
          ),
          if (_submitted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle_rounded,
                      color: Colors.white, size: 14),
                  SizedBox(width: 5),
                  Text('Submitted',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── Paper ─────────────────────────────────────
  Widget _buildPaper() {
    return Container(
      decoration: BoxDecoration(
        color: C.paper,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.18),
            blurRadius: 20,
            offset: const Offset(3, 6),
          ),
          BoxShadow(
            color: Colors.brown.withOpacity(0.08),
            blurRadius: 40,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Ruled lines background
          Positioned.fill(
            child: CustomPaint(painter: _RuledLinePainter()),
          ),
          // Left red margin line
          Positioned(
            left: 40,
            top: 0,
            bottom: 0,
            child: Container(width: 1.5, color: C.red.withOpacity(0.35)),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.fromLTRB(48, 24, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // _buildSchoolHeader(),
                // const SizedBox(height: 18),
                const SizedBox(height: 18),
                // _buildDateLine(),
                const SizedBox(height: 18),
                _buildToSection(),
                const SizedBox(height: 14),
                _buildSubjectLine(),
                const SizedBox(height: 16),
                _buildSalutation(),
                const SizedBox(height: 12),
                _buildBodyText(),
                const SizedBox(height: 20),
                _buildSignatureBlock(),
                const SizedBox(height: 28),
                _buildSubmitButton(),
              ],
            ),
          ),
          // Submitted stamp overlay
          if (_submitted) _buildStamp(),
        ],
      ),
    );
  }

  // ── School header ─────────────────────────────
  Widget _buildSchoolHeader() {
    return Column(
      children: [
        // School crest icon placeholder
        Center(
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: C.accent, width: 2),
              color: C.accentFade,
            ),
            child: const Icon(Icons.school_rounded, color: C.accent, size: 26),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'BRIGHT FUTURE HIGH SCHOOL',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: C.accent,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const Center(
          child: Text(
            'Dhaka, Bangladesh',
            style: TextStyle(
              fontSize: 10.5,
              color: C.inkLight,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(height: 2, color: C.accent),
        const SizedBox(height: 2),
        Container(height: 0.5, color: C.accent.withOpacity(0.4)),
      ],
    );
  }

  // ── Date line ────────────────────────────────
  Widget _buildDateLine() {
    return Row(
      // mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          'Date: $_todayStr',
          style: const TextStyle(
            fontSize: 12.5,
            color: C.inkFaded,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  // ── To section ───────────────────────────────
  Widget _buildToSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDateLine(),
        const SizedBox(
          height: 5,
        ),
        // const Text('To,',
        //     style: TextStyle(fontSize: 13, color: C.ink, height: 1.8)),
        const Text('The Headmaster / Headmistress,',
            style: TextStyle(
                fontSize: 13,
                color: C.ink,
                fontWeight: FontWeight.w600,
                height: 1.7)),
        const Text('Bright Future High School,',
            style: TextStyle(fontSize: 13, color: C.inkFaded, height: 1.7)),
        const Text('Dhaka, Bangladesh.',
            style: TextStyle(fontSize: 13, color: C.inkFaded, height: 1.7)),
      ],
    );
  }

  // ── Subject line ─────────────────────────────
  Widget _buildSubjectLine() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'Subject: ',
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: C.ink,
              decoration: TextDecoration.underline),
        ),
        Expanded(
          child: _InlineField(
            controller: _subjectCtrl,
            hint: 'Enter subject...',
            fontWeight: FontWeight.w700,
            underline: true,
          ),
        ),
      ],
    );
  }

  // ── Salutation ───────────────────────────────
  Widget _buildSalutation() {
    return const Text(
      'Sir / Madam,',
      style:
          TextStyle(fontSize: 13.5, color: C.ink, fontWeight: FontWeight.w600),
    );
  }

  // ── Body text ────────────────────────────────
  Widget _buildBodyText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Opening sentence
        _BodyParagraph(
          children: [
            const TextSpan(
                text:
                    'With due respect and humble submission, I beg to state that I, '),
            _inlineFieldSpan(
                controller: _nameCtrl, hint: 'Your Name', width: 110),
            const TextSpan(text: ', a student of Class '),
            _inlineFieldSpan(controller: _classCtrl, hint: 'Class', width: 50),
            const TextSpan(text: ', Roll No. '),
            _inlineFieldSpan(controller: _rollCtrl, hint: 'Roll', width: 36),
            const TextSpan(text: ', am unable to attend school from '),
            _inlineFieldSpan(
                controller: _fromDateCtrl,
                hint: 'From Date',
                width: 110,
                isDate: true,
                onTap: () => _pickDate(context, _fromDateCtrl, true)),
            const TextSpan(text: ' to '),
            _inlineFieldSpan(
                controller: _toDateCtrl,
                hint: 'To Date',
                width: 110,
                isDate: true,
                onTap: () => _pickDate(context, _toDateCtrl, false)),
            TextSpan(text: ' (total $_dayCount) due to the following reason:'),
          ],
        ),
        const SizedBox(height: 14),

        // Reason label
        const Text(
          'Reason:',
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: C.ink,
              decoration: TextDecoration.underline),
        ),
        const SizedBox(height: 6),

        // Reason text area (multi-line, ruled)
        _ReasonField(controller: _reasonCtrl),

        const SizedBox(height: 16),

        // Closing paragraph
        const _BodyParagraph(
          children: [
            TextSpan(
                text:
                    'I, therefore, pray and hope that you would be kind enough to grant me leave for the said period and oblige thereby.'),
          ],
        ),
        const SizedBox(height: 6),
        const _BodyParagraph(
          children: [
            TextSpan(
                text:
                    'I shall be highly grateful to you for this act of kindness.'),
          ],
        ),
      ],
    );
  }

  // Helper: inline editable span as a Widget row wrapped in RichText
  WidgetSpan _inlineFieldSpan({
    required TextEditingController controller,
    required String hint,
    required double width,
    bool isDate = false,
    VoidCallback? onTap = null,
  }) {
    return WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: _InlineField(
        controller: controller,
        hint: hint,
        width: width,
        isDate: isDate,
        onTap: onTap,
      ),
    );
  }

  // ── Signature block ───────────────────────────
  Widget _buildSignatureBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Yours obediently,',
          style: TextStyle(
              fontSize: 13, color: C.ink, fontStyle: FontStyle.italic),
        ),
        // const SizedBox(height: 24),
        // Signature line
        // Row(
        //   children: [
        //     Container(width: 130, height: 1, color: C.ink.withOpacity(0.3)),
        //   ],
        // ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text('Name: ',
                style: TextStyle(fontSize: 12.5, color: C.inkFaded)),
            Expanded(
              child: _InlineField(
                controller: _regardsCtrl,
                hint: 'Student Name',
                fontSize: 12.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Text("Parent's / Guardian's Name: ",
                style: TextStyle(fontSize: 12.5, color: C.inkFaded)),
            Expanded(
              child: _InlineField(
                controller: _parentCtrl,
                hint: "Parent's Name",
                fontSize: 12.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Date: $_todayStr',
          style: const TextStyle(fontSize: 12.5, color: C.inkFaded),
        ),
      ],
    );
  }

  // ── Submit button ─────────────────────────────
  Widget _buildSubmitButton() {
    return Center(
      child: GestureDetector(
        onTap: _submitted ? null : _submit,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
          decoration: BoxDecoration(
            color: _submitted ? const Color(0xFF2D6A4F) : C.accent,
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: C.accent.withOpacity(0.35),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _submitted
                    ? Icons.check_circle_outline_rounded
                    : Icons.send_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 10),
              Text(
                _submitted ? 'Application Submitted' : 'Submit Application',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Stamp overlay ─────────────────────────────
  Widget _buildStamp() {
    return Positioned(
      right: 32,
      top: 160,
      child: Transform.rotate(
        angle: -0.35,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: C.stamp, width: 3),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            children: [
              Text(
                'SUBMITTED',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: C.stamp.withOpacity(0.75),
                  letterSpacing: 3,
                ),
              ),
              Text(
                _todayStr,
                style: TextStyle(
                  fontSize: 9,
                  color: C.stamp.withOpacity(0.65),
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// BODY PARAGRAPH – wraps mixed Text + Widget spans
// ─────────────────────────────────────────────
class _BodyParagraph extends StatelessWidget {
  final List<InlineSpan> children;
  const _BodyParagraph({required this.children});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: const TextStyle(
          fontSize: 13,
          color: C.inkFaded,
          height: 2.0,
          fontFamily: 'Georgia',
        ),
        children: children,
      ),
      textAlign: TextAlign.justify,
    );
  }
}

// ─────────────────────────────────────────────
// INLINE EDITABLE FIELD
// ─────────────────────────────────────────────
class _InlineField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final double? width;
  final bool isDate;
  final VoidCallback? onTap;
  final double fontSize;
  final FontWeight fontWeight;
  final bool underline;

  const _InlineField({
    required this.controller,
    required this.hint,
    this.width,
    this.isDate = false,
    this.onTap,
    this.fontSize = 13,
    this.fontWeight = FontWeight.w600,
    this.underline = false,
  });

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      readOnly: isDate,
      onTap: onTap,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: C.accent,
        fontFamily: 'Georgia',
        decoration: underline ? TextDecoration.underline : null,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: fontSize,
          color: C.ruledLine,
          fontStyle: FontStyle.italic,
        ),
        isDense: true,
        suffixIconConstraints: const BoxConstraints(
          minWidth: 10,
          minHeight: 30,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        border: const UnderlineInputBorder(
          borderSide: BorderSide(color: C.ruledLine, width: 1),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: C.inkLight.withOpacity(0.4), width: 1),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: C.accent, width: 1.5),
        ),
        suffixIcon: isDate
            ? const Icon(Icons.calendar_today_rounded,
                size: 13, color: C.inkLight)
            : null,
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: field);
    }
    return field;
  }
}

// ─────────────────────────────────────────────
// REASON MULTI-LINE FIELD
// ─────────────────────────────────────────────
class _ReasonField extends StatelessWidget {
  final TextEditingController controller;
  const _ReasonField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: C.accentFade.withOpacity(0.25),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: C.ruledLine, width: 1),
      ),
      child: TextField(
        controller: controller,
        maxLines: 5,
        minLines: 4,
        style: const TextStyle(
          fontSize: 13,
          color: C.inkFaded,
          height: 2.0,
          fontFamily: 'Georgia',
        ),
        decoration: const InputDecoration(
          hintText: 'Briefly describe the reason for your leave request...',
          hintStyle: TextStyle(
            fontSize: 12.5,
            color: C.ruledLine,
            fontStyle: FontStyle.italic,
            height: 2.0,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// RULED LINE PAINTER (notebook lines)
// ─────────────────────────────────────────────
class _RuledLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = C.ruledLine.withOpacity(0.45)
      ..strokeWidth = 0.83;

    const lineSpacing = 26.0;
    const topOffset = 60.0;

    double y = topOffset;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      y += lineSpacing;
    }
  }

  @override
  bool shouldRepaint(_RuledLinePainter old) => false;
}
