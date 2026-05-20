enum UserRole { student, teacher }

class AppUser {
  final String userId;
  // final String userName;
  final String email;
  final String userPass;
  final String userPhone;
  // final String userRole;
  final String name;
  final String subtitle;
  final String avatarUrl;
  final UserRole role;
  final TeacherInfo teacherInfo;
  final StudentInfo studentInfo;

  const AppUser({
    required this.userId,
    required this.email,
    required this.userPass,
    required this.userPhone,
    required this.name,
    required this.subtitle,
    required this.avatarUrl,
    required this.role,
    required this.teacherInfo,
    required this.studentInfo,
  });
}

class TeacherInfo {
  final String subject;
  final String experience;
  final String teacherName;
  final String teacherDesignation;
  final String teacherShift;
  final String teacherSubject;
  final String jobId;
  final List<String> assignedClasses;

  const TeacherInfo({
    required this.subject,
    required this.experience,
    required this.assignedClasses,
    required this.teacherName,
    required this.teacherShift,
    required this.teacherSubject,
    required this.jobId,
    required this.teacherDesignation,
  });
}


class StudentInfo {
  final String studentClass;
  final String rollNumber;
  final String section;
  final String studentId;

  const StudentInfo({
    required this.studentClass,
    required this.rollNumber,
    required this.section,
    required this.studentId,
  });
}