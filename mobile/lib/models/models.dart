Map<String, dynamic> asMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

List<Map<String, dynamic>> asMaps(Object? value) => value is List
    ? value
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList()
    : <Map<String, dynamic>>[];

String asString(Object? value, [String fallback = '']) =>
    value == null ? fallback : value.toString();

int asInt(Object? value, [int fallback = 0]) {
  if (value is num) return value.round();
  return int.tryParse(value.toString()) ?? fallback;
}

double asDouble(Object? value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? fallback;
}

bool asBool(Object? value) => value == true || value == 'true' || value == 1;

DateTime? asDate(Object? value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

class ClassSlot {
  const ClassSlot({
    required this.batchId,
    required this.batchName,
    required this.batchCode,
    required this.courseTitle,
    required this.studentCount,
    this.courseCode,
    this.date,
    this.occursAt,
    this.day,
    this.time,
    this.timeLabel,
    this.mentorName,
    this.status,
  });

  final String batchId;
  final String batchName;
  final String batchCode;
  final String courseTitle;
  final int studentCount;
  final String? courseCode;
  final String? date;
  final String? occursAt;
  final String? day;
  final String? time;
  final String? timeLabel;
  final String? mentorName;
  final String? status;

  String get displayTime => timeLabel ?? time ?? 'Time not set';

  factory ClassSlot.fromJson(Map<String, dynamic> json) => ClassSlot(
    batchId: asString(json['batchId']),
    batchName: asString(json['batchName'], 'Batch'),
    batchCode: asString(json['batchCode']),
    courseTitle: asString(json['courseTitle'], 'Course'),
    studentCount: asInt(json['studentCount']),
    courseCode: json['courseCode'] == null
        ? null
        : asString(json['courseCode']),
    date: json['date'] == null ? null : asString(json['date']),
    occursAt: json['occursAt'] == null ? null : asString(json['occursAt']),
    day: json['day'] == null ? null : asString(json['day']),
    time: json['time'] == null ? null : asString(json['time']),
    timeLabel: json['timeLabel'] == null ? null : asString(json['timeLabel']),
    mentorName: json['mentorName'] == null
        ? null
        : asString(json['mentorName']),
    status: json['status'] == null ? null : asString(json['status']),
  );
}

ClassSlot? classSlotOrNull(Object? value) {
  if (value == null || value is! Map) return null;
  final map = Map<String, dynamic>.from(value);
  if (map.isEmpty) return null;
  return ClassSlot.fromJson(map);
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.status,
    this.profileImage,
    this.studentId,
    this.mentorId,
    this.phone,
  });

  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String role;
  final String status;
  final String? profileImage;
  final String? studentId;
  final String? mentorId;
  final String? phone;

  String get fullName => '$firstName $lastName'.trim().isEmpty
      ? email
      : '$firstName $lastName'.trim();

  factory AuthUser.fromLogin(Map<String, dynamic> json) => AuthUser(
    id: asString(json['id']),
    email: asString(json['email']),
    firstName: asString(json['firstName']),
    lastName: asString(json['lastName']),
    role: asString(json['role'], 'STUDENT'),
    status: asString(json['status'], 'ACTIVE'),
    profileImage: json['profileImage'] as String?,
    studentId: json['studentId'] as String?,
    mentorId: json['mentorId'] as String?,
  );

  factory AuthUser.fromMe(Map<String, dynamic> json) {
    final student = asMap(json['student']);
    final mentor = asMap(json['mentor']);
    return AuthUser(
      id: asString(json['id']),
      email: asString(json['email']),
      firstName: asString(json['firstName']),
      lastName: asString(json['lastName']),
      role: asString(json['role'], 'STUDENT'),
      status: asString(json['status'], 'ACTIVE'),
      profileImage: json['profileImage'] as String?,
      phone: json['phone'] as String?,
      studentId: student['id'] as String?,
      mentorId: mentor['id'] as String?,
    );
  }
}

class AdminDashboard {
  const AdminDashboard({
    required this.totalStudents,
    required this.totalMentors,
    required this.totalBatches,
    required this.totalCourses,
    required this.todayAttendance,
    required this.submissionRate,
    required this.gradingRate,
    required this.activities,
    required this.announcements,
    required this.assignments,
    this.growthLabels = const <String>[],
    this.growthValues = const <double>[],
  });

  final int totalStudents;
  final int totalMentors;
  final int totalBatches;
  final int totalCourses;
  final int todayAttendance;
  final int submissionRate;
  final int gradingRate;
  final List<Notice> activities;
  final List<Notice> announcements;
  final List<Notice> assignments;
  final List<String> growthLabels;
  final List<double> growthValues;

  factory AdminDashboard.fromJson(Map<String, dynamic> json) {
    final stats = asMap(json['stats']);
    final chart = asMaps(asMap(json['charts'])['studentChart']);
    return AdminDashboard(
      growthLabels: chart.map((item) => asString(item['month'])).toList(),
      growthValues: chart
          .map((item) => asInt(item['students']).toDouble())
          .toList(),
      totalStudents: asInt(stats['totalStudents']),
      totalMentors: asInt(stats['totalMentors']),
      totalBatches: asInt(stats['totalBatches']),
      totalCourses: asInt(stats['totalCourses']),
      todayAttendance: asInt(stats['todayAttendance']),
      submissionRate: asInt(stats['assignmentSubmissionRate']),
      gradingRate: asInt(stats['submissionGradingRate']),
      activities: asMaps(json['recentActivities']).map((item) {
        final person = asMap(item['user']);
        return Notice(
          id: asString(item['id']),
          title: asString(item['action'], 'Activity'),
          content:
              '${person['firstName'] ?? ''} ${person['lastName'] ?? ''}, ${asString(person['role'])}'
                  .trim(),
          createdAt: item['createdAt'] as String?,
        );
      }).toList(),
      announcements: asMaps(json['upcomingAnnouncements'])
          .map((item) => Notice.fromJson(item, contentKey: 'content'))
          .toList(),
      assignments: asMaps(json['upcomingAssignments']).map((item) {
        final batch = asMap(item['batch']);
        return Notice(
          id: asString(item['id']),
          title: asString(item['title']),
          content: '${asString(batch['name'])} (${asString(batch['code'])})',
          createdAt: item['dueDate'] as String?,
        );
      }).toList(),
    );
  }
}

class Notice {
  const Notice({
    required this.id,
    required this.title,
    required this.content,
    this.createdAt,
    this.author,
    this.isRead = true,
    this.type,
  });

  final String id;
  final String title;
  final String content;
  final String? createdAt;
  final String? author;
  final bool isRead;
  final String? type;

  factory Notice.fromJson(
    Map<String, dynamic> json, {
    String contentKey = 'body',
  }) {
    final authorMap = asMap(json['author']);
    return Notice(
      id: asString(json['id']),
      title: asString(json['title']),
      content: asString(json[contentKey] ?? json['body'] ?? json['content']),
      createdAt: (json['createdAt'] ?? json['publishedAt']) as String?,
      author: authorMap.isEmpty
          ? null
          : '${authorMap['firstName'] ?? ''} ${authorMap['lastName'] ?? ''}'
                .trim(),
      isRead: json['isRead'] == null ? true : asBool(json['isRead']),
      type: json['type'] as String?,
    );
  }

  Notice copyWith({
    String? id,
    String? title,
    String? content,
    String? createdAt,
    String? author,
    bool? isRead,
    String? type,
  }) {
    return Notice(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      author: author ?? this.author,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
    );
  }
}

class StudentRow {
  const StudentRow({
    required this.id,
    required this.userId,
    required this.admissionNumber,
    required this.name,
    required this.email,
    required this.phone,
    required this.status,
    required this.batchName,
    required this.attendancePercent,
    this.batchId,
  });

  final String id;
  final String userId;
  final String admissionNumber;
  final String name;
  final String email;
  final String? phone;
  final String status;
  final String? batchName;
  final int attendancePercent;
  final String? batchId;

  factory StudentRow.fromJson(Map<String, dynamic> json) {
    final user = asMap(json['user']);
    final summary = asMap(json['attendanceSummary']);
    final attendanceCount = asInt(json['attendanceCount']);
    final present = asInt(summary['PRESENT']) + asInt(summary['LATE']);
    final batch = asMap(json['batch']);
    return StudentRow(
      id: asString(json['id']),
      userId: asString(json['userId']),
      admissionNumber: asString(json['admissionNumber']),
      name: '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'.trim(),
      email: asString(user['email']),
      phone: user['phone'] as String?,
      status: asString(user['status'], 'ACTIVE'),
      batchName: batch['name'] as String?,
      batchId: batch['id'] == null ? null : asString(batch['id']),
      attendancePercent: attendanceCount == 0
          ? 0
          : (present * 100 ~/ attendanceCount),
    );
  }
}

class StudentDetail {
  const StudentDetail({
    required this.id,
    required this.admissionNumber,
    required this.name,
    required this.email,
    required this.phone,
    required this.status,
    required this.batchName,
    required this.courseTitle,
    required this.gender,
    required this.parentName,
    required this.parentPhone,
    required this.emergencyContact,
    required this.stats,
    required this.attendance,
    required this.submissions,
    this.fee,
    this.dateOfBirth,
    this.address,
  });

  final String id;
  final String admissionNumber;
  final String name;
  final String email;
  final String? phone;
  final String status;
  final String? batchName;
  final String? courseTitle;
  final String? gender;
  final String? parentName;
  final String? parentPhone;
  final String? emergencyContact;
  final StudentStats stats;
  final List<AttendanceRecord> attendance;
  final List<Submission> submissions;
  final FeeSummary? fee;
  final String? dateOfBirth;
  final String? address;

  factory StudentDetail.fromJson(Map<String, dynamic> json) {
    final user = asMap(json['user']);
    final batch = asMap(json['batch']);
    final course = asMap(batch['course']);
    return StudentDetail(
      id: asString(json['id']),
      admissionNumber: asString(json['admissionNumber']),
      name: '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'.trim(),
      email: asString(user['email']),
      phone: user['phone'] as String?,
      status: asString(user['status'], 'ACTIVE'),
      batchName: batch['name'] as String?,
      courseTitle: course['title'] as String?,
      gender: json['gender'] as String?,
      parentName: json['parentName'] as String?,
      parentPhone: json['parentPhone'] as String?,
      emergencyContact: json['emergencyContact'] as String?,
      stats: StudentStats.fromJson(asMap(json['stats'])),
      attendance: asMaps(json['attendance'])
          .map(AttendanceRecord.fromJson)
          .toList(),
      submissions: asMaps(json['submissions'])
          .map(Submission.fromJson)
          .toList(),
      fee: json['fee'] is Map ? FeeSummary.fromJson(asMap(json['fee'])) : null,
      dateOfBirth: json['dateOfBirth'] as String?,
      address: user['address'] as String?,
    );
  }
}

class StudentStats {
  const StudentStats({
    required this.attendancePercent,
    required this.attendanceRecords,
    required this.assignmentsSubmitted,
    required this.averageMarks,
    required this.courseProgress,
    this.upcomingAssignments = 0,
  });

  final int attendancePercent;
  final int attendanceRecords;
  final int assignmentsSubmitted;
  final int averageMarks;
  final int courseProgress;
  final int upcomingAssignments;

  factory StudentStats.fromJson(Map<String, dynamic> json) => StudentStats(
    attendancePercent: asInt(json['attendancePercent']),
    attendanceRecords: asInt(json['attendanceRecords']),
    assignmentsSubmitted: asInt(json['assignmentsSubmitted']),
    averageMarks: asInt(json['averageMarks']),
    courseProgress: asInt(
      json['courseProgress'] ?? json['courseProgressPercent'],
    ),
    upcomingAssignments: asInt(json['upcomingAssignments']),
  );
}

class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.date,
    required this.status,
    this.remarks,
    this.batchName,
  });

  final String id;
  final String? date;
  final String status;
  final String? remarks;
  final String? batchName;

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    final batch = asMap(json['batch']);
    return AttendanceRecord(
      id: asString(json['id']),
      date: json['date'] as String?,
      status: asString(json['status']),
      remarks: json['remarks'] as String?,
      batchName: batch['name'] as String?,
    );
  }
}

class AttendanceHistory {
  const AttendanceHistory({
    required this.records,
    required this.total,
    required this.percent,
    required this.summary,
  });

  final List<AttendanceRecord> records;
  final int total;
  final int percent;
  final Map<String, dynamic> summary;

  factory AttendanceHistory.fromJson(Map<String, dynamic> json) =>
      AttendanceHistory(
        records: asMaps(json['records'])
            .map(AttendanceRecord.fromJson)
            .toList(),
        total: asInt(json['total']),
        percent: asInt(json['attendancePercent']),
        summary: asMap(json['summary']),
      );
}

class Submission {
  const Submission({
    required this.id,
    required this.status,
    this.marks,
    this.feedback,
    this.submittedAt,
    this.gradedAt,
    this.studentName,
    this.studentEmail,
    this.assignmentTitle,
    this.maxMarks,
    this.content,
    this.fileUrl,
    this.fileName,
    this.fileSize,
    this.isLate,
  });

  final String id;
  final String status;
  final int? marks;
  final String? feedback;
  final String? submittedAt;
  final String? gradedAt;
  final String? studentName;
  final String? studentEmail;
  final String? assignmentTitle;
  final int? maxMarks;
  final String? content;
  final String? fileUrl;
  final String? fileName;
  final int? fileSize;
  final bool? isLate;

  factory Submission.fromJson(Map<String, dynamic> json) {
    final student = asMap(json['student']);
    final user = asMap(student['user']);
    final assignment = asMap(json['assignment']);
    return Submission(
      id: asString(json['id']),
      status: asString(json['status'], 'SUBMITTED'),
      marks: json['marks'] is num ? asInt(json['marks']) : null,
      feedback: json['feedback'] as String?,
      submittedAt: json['submittedAt'] as String?,
      gradedAt: json['gradedAt'] as String?,
      studentName: user.isEmpty
          ? null
          : '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'.trim(),
      studentEmail: user['email'] as String?,
      assignmentTitle: assignment['title'] as String?,
      maxMarks: assignment['maxMarks'] is num
          ? asInt(assignment['maxMarks'])
          : null,
      content: json['content'] as String?,
      fileUrl: json['fileUrl'] as String?,
      fileName: json['fileName'] as String?,
      fileSize: json['fileSize'] is num ? asInt(json['fileSize']) : null,
      isLate: json['isLate'] == null ? null : asBool(json['isLate']),
    );
  }
}

class StudentDashboard {
  const StudentDashboard({
    required this.batchName,
    required this.courseTitle,
    required this.stats,
    required this.courseProgress,
    required this.assignments,
    required this.notices,
    required this.marks,
    this.currentBatch,
    this.nextBatch,
  });

  final String? batchName;
  final String? courseTitle;
  final StudentStats stats;
  final List<CourseProgress> courseProgress;
  final List<Assignment> assignments;
  final List<Notice> notices;
  final List<Submission> marks;
  final ClassSlot? currentBatch;
  final ClassSlot? nextBatch;

  factory StudentDashboard.fromJson(Map<String, dynamic> json) {
    final batch = asMap(json['batch']);
    final course = asMap(batch['course']);
    return StudentDashboard(
      batchName: batch['name'] as String?,
      courseTitle: course['title'] as String?,
      stats: StudentStats.fromJson(asMap(json['stats'])),
      courseProgress: asMaps(json['courseProgress'])
          .map(
            (item) => CourseProgress(
              courseId: asString(item['courseId']),
              title: asString(item['title']),
              color: item['color'] as String?,
              percent: asInt(item['progressPercent']),
            ),
          )
          .toList(),
      assignments: asMaps(json['upcomingAssignments'])
          .map(Assignment.fromJson)
          .toList(),
      notices: asMaps(json['recentNotices'])
          .map((item) => Notice.fromJson(item, contentKey: 'content'))
          .toList(),
      marks: asMaps(json['latestMarks']).map(Submission.fromJson).toList(),
      currentBatch: classSlotOrNull(json['currentBatch']),
      nextBatch: classSlotOrNull(json['nextBatch']),
    );
  }
}

class CourseProgress {
  const CourseProgress({
    required this.courseId,
    required this.title,
    required this.percent,
    this.color,
    this.code,
    this.description,
    this.fees,
    this.duration,
  });

  final String courseId;
  final String title;
  final int percent;
  final String? color;
  final String? code;
  final String? description;
  final double? fees;
  final String? duration;
}

class Course {
  const Course({
    required this.id,
    required this.title,
    required this.code,
    required this.color,
    required this.description,
    required this.completedLessons,
    required this.totalLessons,
    required this.modules,
    this.slug,
    this.thumbnail,
    this.previewVideoUrl,
    this.previewVideoProvider,
    this.moduleCount = 0,
    this.lessonCount = 0,
    this.enrolledStudents = 0,
    this.isEnrolled = false,
  });

  final String id;
  final String title;
  final String code;
  final String? color;
  final String? description;
  final int completedLessons;
  final int totalLessons;
  final List<CourseModule> modules;
  final String? slug;
  final String? thumbnail;
  final String? previewVideoUrl;
  final String? previewVideoProvider;
  final int moduleCount;
  final int lessonCount;
  final int enrolledStudents;
  final bool isEnrolled;

  int get percent =>
      totalLessons == 0 ? 0 : (completedLessons * 100 ~/ totalLessons);

  String get summary {
    final text = description?.trim() ?? '';
    return text.isEmpty
        ? 'Preview the lessons, outcomes and learning path for this course.'
        : text;
  }

  factory Course.fromJson(Map<String, dynamic> json) {
    final modules = asMaps(json['modules']).map(CourseModule.fromJson).toList();
    var lessonCount = 0;
    var completedCount = 0;
    for (final module in modules) {
      for (final lesson in module.lessons) {
        lessonCount++;
        if (lesson.completed) completedCount++;
      }
    }
    return Course(
      id: asString(json['id']),
      title: asString(json['title']),
      code: asString(json['code']),
      color: json['color'] as String?,
      description: json['description'] as String?,
      completedLessons: completedCount > 0
          ? completedCount
          : asInt(json['completedLessons']),
      totalLessons: lessonCount > 0 ? lessonCount : asInt(json['totalLessons']),
      modules: modules,
      slug: json['slug'] as String?,
      thumbnail: json['thumbnail'] as String?,
      previewVideoUrl: json['previewVideoUrl'] as String?,
      previewVideoProvider: json['previewVideoProvider'] as String?,
      moduleCount: asInt(
        json['moduleCount'],
        modules.isEmpty ? 0 : modules.length,
      ),
      lessonCount: asInt(json['lessonCount'], lessonCount),
      enrolledStudents: asInt(
        json['enrolledStudents'],
        asInt(asMap(json['_count'])['enrollments']),
      ),
      isEnrolled: json.containsKey('isEnrolled')
          ? asBool(json['isEnrolled'])
          : true, // treat as enrolled when coming from enrolled detail endpoint
    );
  }
}

class CourseModule {
  const CourseModule({
    required this.id,
    required this.title,
    required this.lessons,
    this.kind = 'STANDARD',
    this.description,
  });

  final String id;
  final String title;
  final List<Lesson> lessons;
  final String kind;
  final String? description;

  bool get isCareerStage => kind != 'STANDARD';

  factory CourseModule.fromJson(Map<String, dynamic> json) => CourseModule(
    id: asString(json['id']),
    title: asString(json['title']),
    kind: asString(json['kind'], 'STANDARD'),
    description: json['description'] as String?,
    lessons: asMaps(json['lessons']).map(Lesson.fromJson).toList(),
  );
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.duration,
    required this.completed,
    required this.progressPercent,
    this.videoUrl,
    this.videoProvider,
    this.attachmentUrl,
    this.attachmentName,
    this.locked = false,
  });

  final String id;
  final String title;
  final String? description;
  final int duration;
  final bool completed;
  final int progressPercent;
  final String? videoUrl;
  final String? videoProvider;
  final String? attachmentUrl;
  final String? attachmentName;
  final bool locked;

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
    id: asString(json['id']),
    title: asString(json['title']),
    description: json['description'] as String?,
    duration: asInt(json['duration']),
    completed: asBool(json['completed']),
    progressPercent: asInt(json['progressPercent']),
    videoUrl: json['videoUrl'] as String?,
    videoProvider: json['videoProvider'] as String?,
    attachmentUrl: json['attachmentUrl'] as String?,
    attachmentName: json['attachmentName'] as String?,
    locked: asBool(json['locked']),
  );
}

class FeeSummary {
  const FeeSummary({
    required this.studentId,
    required this.admissionNumber,
    required this.totalFee,
    required this.totalPaid,
    required this.remaining,
    required this.status,
    required this.paymentCount,
    this.lastPaymentAt,
  });

  final String studentId;
  final String admissionNumber;
  final double totalFee;
  final double totalPaid;
  final double remaining;
  final String status;
  final int paymentCount;
  final DateTime? lastPaymentAt;

  factory FeeSummary.fromJson(Map<String, dynamic> json) => FeeSummary(
    studentId: asString(json['studentId']),
    admissionNumber: asString(json['admissionNumber']),
    totalFee: asDouble(json['totalFee']),
    totalPaid: asDouble(json['totalPaid']),
    remaining: asDouble(json['remaining']),
    status: asString(json['status'], 'UNPAID'),
    paymentCount: asInt(json['paymentCount']),
    lastPaymentAt: asDate(json['lastPaymentAt']),
  );
}

class FeePayment {
  const FeePayment({
    required this.id,
    required this.amount,
    required this.method,
    required this.paidAt,
    this.reference,
    this.note,
  });

  final String id;
  final double amount;
  final String method;
  final DateTime? paidAt;
  final String? reference;
  final String? note;

  factory FeePayment.fromJson(Map<String, dynamic> json) => FeePayment(
    id: asString(json['id']),
    amount: asDouble(json['amount']),
    method: asString(json['method'], 'CASH'),
    paidAt: asDate(json['paidAt']),
    reference: json['reference'] as String?,
    note: json['note'] as String?,
  );
}

class Assignment {
  const Assignment({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.maxMarks,
    required this.batchName,
    required this.courseTitle,
    required this.status,
    this.mySubmission,
    this.submissions,
    this.submissionCount,
    this.gradedCount,
    this.batchId,
    this.courseId,
    this.instructions,
    this.attachmentUrl,
    this.attachmentName,
    this.lateSubmissionAllowed = false,
  });

  final String id;
  final String title;
  final String? description;
  final String? dueDate;
  final int maxMarks;
  final String? batchName;
  final String? courseTitle;
  final String status;
  final Submission? mySubmission;
  final List<Submission>? submissions;
  final int? submissionCount;
  final int? gradedCount;
  final String? batchId;
  final String? courseId;
  final String? instructions;
  final String? attachmentUrl;
  final String? attachmentName;
  final bool lateSubmissionAllowed;

  factory Assignment.fromJson(Map<String, dynamic> json) {
    final batch = asMap(json['batch']);
    final course = asMap(json['course']);
    final stats = asMap(json['submissionStats']);
    final count = asMap(json['_count']);
    final mine = asMap(json['mySubmission']);
    return Assignment(
      id: asString(json['id']),
      title: asString(json['title']),
      description: json['description'] as String?,
      dueDate: json['dueDate'] as String?,
      maxMarks: asInt(json['maxMarks'], 100),
      batchName: batch['name'] as String?,
      courseTitle: course['title'] as String?,
      status: asString(json['status'], 'PUBLISHED'),
      mySubmission: mine.isEmpty ? null : Submission.fromJson(mine),
      submissions: json['submissions'] is List
          ? asMaps(json['submissions']).map(Submission.fromJson).toList()
          : null,
      submissionCount: json['submissionStats'] != null
          ? asInt(stats['total'])
          : json['_count'] != null
          ? asInt(count['submissions'])
          : null,
      gradedCount: json['submissionStats'] != null
          ? asInt(stats['graded'])
          : null,
      batchId: json['batchId'] == null
          ? (batch['id'] == null ? null : asString(batch['id']))
          : asString(json['batchId']),
      courseId: json['courseId'] == null
          ? (course['id'] == null ? null : asString(course['id']))
          : asString(json['courseId']),
      instructions: json['instructions'] as String?,
      attachmentUrl: json['attachmentUrl'] as String?,
      attachmentName: json['attachmentName'] as String?,
      lateSubmissionAllowed: asBool(json['lateSubmissionAllowed']),
    );
  }
}

class BatchRow {
  const BatchRow({
    required this.id,
    required this.name,
    required this.code,
    required this.courseTitle,
    required this.status,
    required this.studentCount,
    required this.mentorName,
    this.capacity,
    this.courseId = '',
    this.mentorId,
    this.startDate,
    this.endDate,
    this.classDays = const <int>[],
    this.classTime,
    this.description,
  });

  final String id;
  final String name;
  final String code;
  final String courseTitle;
  final String status;
  final int studentCount;
  final String? mentorName;
  final int? capacity;
  final String courseId;
  final String? mentorId;
  final DateTime? startDate;
  final DateTime? endDate;
  final List<int> classDays;
  final String? classTime;
  final String? description;

  String get scheduleLabel {
    if (classDays.isEmpty) return 'Schedule not set';
    const labels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final days = [...classDays]..sort();
    return '${days.map((d) => labels[d % 7]).join(', ')}${classTime == null ? '' : ' · $classTime'}';
  }

  factory BatchRow.fromJson(Map<String, dynamic> json) {
    final course = asMap(json['course']);
    final mentor = asMap(json['mentor']);
    final mentorUser = asMap(mentor['user']);
    final count = asMap(json['_count']);
    return BatchRow(
      id: asString(json['id']),
      name: asString(json['name']),
      code: asString(json['code']),
      courseTitle: asString(course['title']),
      status: asString(json['status'], 'ACTIVE'),
      studentCount: json['analytics'] is Map
          ? asInt(asMap(json['analytics'])['totalStudents'])
          : asInt(count['students']),
      capacity: json['capacity'] is num ? asInt(json['capacity']) : null,
      mentorName: mentorUser.isEmpty
          ? null
          : '${mentorUser['firstName'] ?? ''} ${mentorUser['lastName'] ?? ''}'
                .trim(),
      courseId: asString(course['id'], asString(json['courseId'])),
      mentorId: json['mentorId'] == null ? null : asString(json['mentorId']),
      startDate: asDate(json['startDate']),
      endDate: asDate(json['endDate']),
      classDays: json['classDays'] is List
          ? (json['classDays'] as List).map((e) => asInt(e)).toList()
          : const <int>[],
      classTime: json['classTime'] == null ? null : asString(json['classTime']),
      description: json['description'] == null
          ? null
          : asString(json['description']),
    );
  }
}

class BatchDetail {
  const BatchDetail({
    required this.id,
    required this.name,
    required this.code,
    required this.courseId,
    required this.courseTitle,
    required this.status,
    required this.studentCount,
    required this.students,
    this.mentorId,
    this.mentorName,
    this.capacity,
    this.startDate,
    this.endDate,
    this.classDays = const <int>[],
    this.classTime,
    this.description,
  });

  final String id;
  final String name;
  final String code;
  final String courseId;
  final String courseTitle;
  final String status;
  final int studentCount;
  final List<StudentRow> students;
  final String? mentorId;
  final String? mentorName;
  final int? capacity;
  final DateTime? startDate;
  final DateTime? endDate;
  final List<int> classDays;
  final String? classTime;
  final String? description;

  factory BatchDetail.fromJson(Map<String, dynamic> json) {
    final course = asMap(json['course']);
    final mentor = asMap(json['mentor']);
    final mentorUser = asMap(mentor['user']);
    final analytics = asMap(json['analytics']);
    return BatchDetail(
      id: asString(json['id']),
      name: asString(json['name'], 'Batch'),
      code: asString(json['code']),
      courseId: asString(course['id'], asString(json['courseId'])),
      courseTitle: asString(course['title'], 'Course'),
      status: asString(json['status'], 'ACTIVE'),
      studentCount: analytics.isEmpty
          ? asMaps(json['students']).length
          : asInt(analytics['totalStudents']),
      students: asMaps(json['students']).map(StudentRow.fromJson).toList(),
      mentorId: json['mentorId'] == null ? null : asString(json['mentorId']),
      mentorName: mentorUser.isEmpty
          ? null
          : '${mentorUser['firstName'] ?? ''} ${mentorUser['lastName'] ?? ''}'
                .trim(),
      capacity: json['capacity'] is num ? asInt(json['capacity']) : null,
      startDate: asDate(json['startDate']),
      endDate: asDate(json['endDate']),
      classDays: json['classDays'] is List
          ? (json['classDays'] as List).map((e) => asInt(e)).toList()
          : const <int>[],
      classTime: json['classTime'] == null ? null : asString(json['classTime']),
      description: json['description'] == null
          ? null
          : asString(json['description']),
    );
  }

  BatchDetail copyWith({String? mentorName, int? studentCount}) {
    return BatchDetail(
      id: id,
      name: name,
      code: code,
      courseId: courseId,
      courseTitle: courseTitle,
      status: status,
      studentCount: studentCount ?? this.studentCount,
      students: students,
      mentorId: mentorId,
      mentorName: mentorName ?? this.mentorName,
      capacity: capacity,
      startDate: startDate,
      endDate: endDate,
      classDays: classDays,
      classTime: classTime,
      description: description,
    );
  }
}

class MentorRow {
  const MentorRow({
    required this.id,
    required this.name,
    required this.email,
    this.department,
    this.batchCount,
    this.status,
  });

  final String id;
  final String name;
  final String email;
  final String? department;
  final int? batchCount;
  final String? status;

  factory MentorRow.fromJson(Map<String, dynamic> json) {
    final user = asMap(json['user']);
    return MentorRow(
      id: asString(json['id']),
      name: '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'.trim(),
      email: asString(user['email']),
      department: json['department'] as String?,
      batchCount: json['batches'] is List
          ? asMaps(json['batches']).length
          : null,
      status: (user['status'] ?? json['status']) as String?,
    );
  }
}

class MentorDashboard {
  const MentorDashboard({
    required this.stats,
    required this.batches,
    required this.assignments,
    required this.progress,
    required this.announcements,
    this.todayClasses = const <ClassSlot>[],
    this.currentBatch,
    this.nextBatch,
  });

  final Map<String, dynamic> stats;
  final List<BatchRow> batches;
  final List<Assignment> assignments;
  final List<CourseProgress> progress;
  final List<Notice> announcements;
  final List<ClassSlot> todayClasses;
  final ClassSlot? currentBatch;
  final ClassSlot? nextBatch;

  factory MentorDashboard.fromJson(Map<String, dynamic> json) =>
      MentorDashboard(
        stats: asMap(json['stats']),
        batches: asMaps(json['batches']).map(BatchRow.fromJson).toList(),
        assignments: asMaps(json['assignments'])
            .map(Assignment.fromJson)
            .toList(),
        progress: asMaps(json['progressData'])
            .map(
              (item) => CourseProgress(
                courseId: '',
                title: asString(item['batch']),
                percent: asInt(item['progressPercent']),
              ),
            )
            .toList(),
        announcements: asMaps(json['announcements'])
            .map((item) => Notice.fromJson(item, contentKey: 'content'))
            .toList(),
        todayClasses: asMaps(json['todayClasses'])
            .map(ClassSlot.fromJson)
            .toList(),
        currentBatch: classSlotOrNull(json['currentBatch']),
        nextBatch: classSlotOrNull(json['nextBatch']),
      );
}

class MentorLesson {
  const MentorLesson({
    required this.id,
    required this.title,
    required this.moduleTitle,
    required this.completed,
    required this.progressPercent,
    required this.markedByMentor,
    this.duration,
    this.completedAt,
  });

  final String id;
  final String title;
  final String moduleTitle;
  final bool completed;
  final int progressPercent;
  final bool markedByMentor;
  final int? duration;
  final DateTime? completedAt;

  factory MentorLesson.fromJson(Map<String, dynamic> json) => MentorLesson(
    id: asString(json['id']),
    title: asString(json['title'], 'Lesson'),
    moduleTitle: asString(json['moduleTitle'], 'Module'),
    completed: asBool(json['completed']),
    progressPercent: asInt(json['progressPercent']),
    markedByMentor: asBool(json['markedByMentor']),
    duration: json['duration'] == null ? null : asInt(json['duration']),
    completedAt: asDate(json['completedAt']),
  );
}

class MentorStudentLessons {
  const MentorStudentLessons({
    required this.studentId,
    required this.studentName,
    required this.batchName,
    required this.lessons,
  });

  final String studentId;
  final String studentName;
  final String batchName;
  final List<MentorLesson> lessons;

  factory MentorStudentLessons.fromJson(Map<String, dynamic> json) {
    final student = asMap(json['student']);
    final batch = asMap(json['batch']);
    return MentorStudentLessons(
      studentId: asString(student['id']),
      studentName: asString(student['name'], 'Student'),
      batchName: asString(batch['name'], 'Batch'),
      lessons: asMaps(json['lessons']).map(MentorLesson.fromJson).toList(),
    );
  }
}

class MentorStudent {
  const MentorStudent({
    required this.id,
    required this.admissionNumber,
    required this.name,
    required this.email,
    required this.batchName,
    required this.stats,
    this.batchId,
  });

  final String id;
  final String admissionNumber;
  final String name;
  final String email;
  final String? batchName;
  final StudentStats stats;
  final String? batchId;

  factory MentorStudent.fromJson(Map<String, dynamic> json) {
    final user = asMap(json['user']);
    final batch = asMap(json['batch']);
    return MentorStudent(
      id: asString(json['id']),
      admissionNumber: asString(json['admissionNumber']),
      name: '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'.trim(),
      email: asString(user['email']),
      batchName: batch['name'] as String?,
      batchId: batch['id'] == null ? null : asString(batch['id']),
      stats: StudentStats.fromJson(asMap(json['stats'])),
    );
  }
}

class MentorReport {
  const MentorReport({
    required this.students,
    required this.batches,
    required this.totalStudents,
  });

  final List<MentorStudent> students;
  final List<BatchRow> batches;
  final int totalStudents;

  factory MentorReport.fromJson(Map<String, dynamic> json) => MentorReport(
    students: asMaps(json['students']).map(MentorStudent.fromJson).toList(),
    batches: asMaps(json['batches']).map(BatchRow.fromJson).toList(),
    totalStudents: asInt(json['totalStudents']),
  );
}

class AttendanceSheet {
  const AttendanceSheet({
    required this.batchName,
    required this.date,
    required this.students,
  });

  final String batchName;
  final String? date;
  final List<AttendanceSheetStudent> students;

  factory AttendanceSheet.fromJson(Map<String, dynamic> json) {
    final batch = asMap(json['batch']);
    return AttendanceSheet(
      batchName: asString(batch['name']),
      date: json['date'] as String?,
      students: asMaps(json['students'])
          .map(AttendanceSheetStudent.fromJson)
          .toList(),
    );
  }
}

class AttendanceSheetStudent {
  const AttendanceSheetStudent({
    required this.id,
    required this.name,
    required this.admissionNumber,
    required this.email,
    this.status,
  });

  final String id;
  final String name;
  final String admissionNumber;
  final String email;
  final String? status;

  factory AttendanceSheetStudent.fromJson(Map<String, dynamic> json) {
    final attendance = asMap(json['attendance']);
    return AttendanceSheetStudent(
      id: asString(json['id']),
      name: asString(json['name']),
      admissionNumber: asString(json['admissionNumber']),
      email: asString(json['email']),
      status: attendance['status'] as String?,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.content,
    required this.createdAt,
    this.senderId,
    this.senderName,
    this.senderRole,
    this.senderImage,
    this.attachmentUrl,
  });

  final String id;
  final String content;
  final String createdAt;
  final String? senderId;
  final String? senderName;
  final String? senderRole;
  final String? senderImage;
  final String? attachmentUrl;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final sender = asMap(json['sender']);
    final name = '${sender['firstName'] ?? ''} ${sender['lastName'] ?? ''}'.trim();
    return ChatMessage(
      id: asString(json['id']),
      content: asString(json['content']),
      createdAt: asString(json['createdAt']),
      senderId: sender['id'] == null ? null : asString(sender['id']),
      senderName: name.isEmpty ? null : name,
      senderRole: sender['role'] as String?,
      senderImage: sender['profileImage'] as String?,
      attachmentUrl: json['attachmentUrl'] as String?,
    );
  }
}

class MentorSlotItem {
  const MentorSlotItem({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.startsAt,
    required this.endsAt,
    required this.mode,
    required this.meetingLink,
    required this.location,
    required this.capacity,
    required this.status,
    required this.mentorName,
    required this.bookedCount,
  });

  final String id;
  final String type;
  final String title;
  final String? description;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String mode;
  final String? meetingLink;
  final String? location;
  final int capacity;
  final String status;
  final String mentorName;
  final int bookedCount;

  factory MentorSlotItem.fromJson(Map<String, dynamic> json) {
    final mentor = json['mentor'] as Map<String, dynamic>?;
    final bookings = (json['bookings'] as List?) ?? const [];
    return MentorSlotItem(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: json['description']?.toString(),
      startsAt: DateTime.tryParse((json['startsAt'] ?? '').toString()),
      endsAt: DateTime.tryParse((json['endsAt'] ?? '').toString()),
      mode: (json['mode'] ?? 'ONLINE').toString(),
      meetingLink: json['meetingLink']?.toString(),
      location: json['location']?.toString(),
      capacity: (json['capacity'] is num) ? (json['capacity'] as num).toInt() : 1,
      status: (json['status'] ?? 'OPEN').toString(),
      mentorName: mentor == null ? '' : '${mentor['firstName'] ?? ''} ${mentor['lastName'] ?? ''}'.trim(),
      bookedCount: bookings.where((b) => (b as Map)['status'] == 'BOOKED').length,
    );
  }
}

class SlotBookingItem {
  const SlotBookingItem({required this.id, required this.status, required this.slot});

  final String id;
  final String status;
  final MentorSlotItem? slot;

  factory SlotBookingItem.fromJson(Map<String, dynamic> json) {
    final slotJson = json['slot'] as Map<String, dynamic>?;
    return SlotBookingItem(
      id: (json['id'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      slot: slotJson == null ? null : MentorSlotItem.fromJson(slotJson),
    );
  }
}

class ProjectSubmissionItem {
  const ProjectSubmissionItem({
    required this.id,
    required this.title,
    required this.description,
    required this.projectUrl,
    required this.fileUrl,
    required this.fileName,
    required this.status,
    required this.feedback,
    required this.submittedAt,
  });

  final String id;
  final String title;
  final String? description;
  final String? projectUrl;
  final String? fileUrl;
  final String? fileName;
  final String status;
  final String? feedback;
  final DateTime? submittedAt;

  factory ProjectSubmissionItem.fromJson(Map<String, dynamic> json) {
    return ProjectSubmissionItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: json['description']?.toString(),
      projectUrl: json['projectUrl']?.toString(),
      fileUrl: json['fileUrl']?.toString(),
      fileName: json['fileName']?.toString(),
      status: (json['status'] ?? 'SUBMITTED').toString(),
      feedback: json['feedback']?.toString(),
      submittedAt: DateTime.tryParse((json['submittedAt'] ?? '').toString()),
    );
  }
}

class FeeOverviewData {
  const FeeOverviewData({required this.totalCollected, required this.totalOutstanding, required this.totalFee, required this.paidStudents, required this.partialStudents, required this.unpaidStudents});
  final double totalCollected;
  final double totalOutstanding;
  final double totalFee;
  final int paidStudents;
  final int partialStudents;
  final int unpaidStudents;
  factory FeeOverviewData.fromJson(Map<String, dynamic> j) => FeeOverviewData(
    totalCollected: asDouble(j['totalCollected']),
    totalOutstanding: asDouble(j['totalOutstanding']),
    totalFee: asDouble(j['totalFee']),
    paidStudents: asInt(j['paidStudents']),
    partialStudents: asInt(j['partialStudents']),
    unpaidStudents: asInt(j['unpaidStudents']),
  );
}

class FeeRow {
  const FeeRow({required this.summary, this.firstName = '', this.lastName = '', this.email = ''});
  final FeeSummary summary;
  final String firstName;
  final String lastName;
  final String email;
  String get name => ('$firstName $lastName').trim().isEmpty ? summary.admissionNumber : ('$firstName $lastName').trim();
  factory FeeRow.fromJson(Map<String, dynamic> j) {
    final u = asMap(j['user']);
    return FeeRow(
      summary: FeeSummary.fromJson(j),
      firstName: asString(u['firstName']),
      lastName: asString(u['lastName']),
      email: asString(u['email']),
    );
  }
}

class AnnouncementRow {
  const AnnouncementRow({required this.id, required this.title, required this.content, required this.target, this.batchId, this.studentId, this.scheduledAt, this.createdAt});
  final String id;
  final String title;
  final String content;
  final String target;
  final String? batchId;
  final String? studentId;
  final String? scheduledAt;
  final String? createdAt;
  factory AnnouncementRow.fromJson(Map<String, dynamic> j) => AnnouncementRow(
    id: asString(j['id']),
    title: asString(j['title']),
    content: asString(j['content']),
    target: asString(j['target'], 'ALL'),
    batchId: j['batchId']?.toString(),
    studentId: j['studentId']?.toString(),
    scheduledAt: j['scheduledAt']?.toString(),
    createdAt: j['createdAt']?.toString(),
  );
}

class ActivityLogRow {
  const ActivityLogRow({required this.id, required this.type, required this.description, this.ip, this.createdAt, this.userName, this.userEmail, this.userRole});
  final String id;
  final String type;
  final String description;
  final String? ip;
  final String? createdAt;
  final String? userName;
  final String? userEmail;
  final String? userRole;
  factory ActivityLogRow.fromJson(Map<String, dynamic> j) {
    final u = asMap(j['user']);
    final name = ('${asString(u['firstName'])} ${asString(u['lastName'])}').trim();
    return ActivityLogRow(
      id: asString(j['id']),
      type: asString(j['type']),
      description: asString(j['description']),
      ip: j['ip']?.toString(),
      createdAt: j['createdAt']?.toString(),
      userName: name.isEmpty ? null : name,
      userEmail: u['email']?.toString(),
      userRole: u['role']?.toString(),
    );
  }
}

class AppSettingsData {
  const AppSettingsData({required this.instituteName, this.address = '', this.theme = 'light', this.academicYear = '', this.semester = '', this.holidays = const []});
  final String instituteName;
  final String address;
  final String theme;
  final String academicYear;
  final String semester;
  final List<String> holidays;
  factory AppSettingsData.fromJson(Map<String, dynamic> j) => AppSettingsData(
    instituteName: asString(j['instituteName'], 'Asquare Campus'),
    address: asString(j['address']),
    theme: asString(j['theme'], 'light'),
    academicYear: asString(j['academicYear']),
    semester: asString(j['semester']),
    holidays: (j['holidays'] is List ? (j['holidays'] as List) : const []).map((e) => e.toString()).where((e) => e.trim().isNotEmpty).toList(),
  );
  Map<String, dynamic> toJson() => {
    'instituteName': instituteName,
    'address': address,
    'theme': theme,
    'academicYear': academicYear,
    'semester': semester,
    'holidays': holidays,
  };
}

class CalendarEvent {
  const CalendarEvent({required this.id, required this.title, required this.content, required this.target, this.date, this.batchName});
  final String id;
  final String title;
  final String content;
  final String target;
  final DateTime? date;
  final String? batchName;
  factory CalendarEvent.fromJson(Map<String, dynamic> j) {
    final raw = j['scheduledAt'] ?? j['publishedAt'] ?? j['createdAt'];
    final batch = asMap(j['batch']);
    return CalendarEvent(
      id: asString(j['id']),
      title: asString(j['title']),
      content: asString(j['content']),
      target: asString(j['target']),
      date: asDate(raw),
      batchName: batch['name']?.toString(),
    );
  }
}

class AcademicCalendarData {
  const AcademicCalendarData({required this.instituteName, required this.academicYear, required this.semester, required this.holidays, required this.announcements});
  final String instituteName;
  final String academicYear;
  final String semester;
  final List<DateTime> holidays;
  final List<CalendarEvent> announcements;
  factory AcademicCalendarData.fromJson(Map<String, dynamic> j) => AcademicCalendarData(
    instituteName: asString(j['instituteName']),
    academicYear: asString(j['academicYear']),
    semester: asString(j['semester']),
    holidays: (j['holidays'] is List ? (j['holidays'] as List) : const []).map((e) => DateTime.tryParse(e.toString())).whereType<DateTime>().toList(),
    announcements: asMaps(j['announcements']).map(CalendarEvent.fromJson).toList(),
  );
}
