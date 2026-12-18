import '../core/api_client.dart';
import '../models/models.dart';
import 'notifications_repository.dart';

class MentorRepository implements NotificationsRepository {
  MentorRepository(this._api);

  final ApiClient _api;

  Future<MentorDashboard> dashboard() async {
    final result = await _api.get('/mentor/dashboard');
    return MentorDashboard.fromJson(asMap(result.data));
  }

  Future<MentorReport> report() async {
    final result = await _api.get('/mentor/reports');
    return MentorReport.fromJson(asMap(result.data));
  }

  Future<StudentDetail> student(String id) async {
    final result = await _api.get('/mentor/students/$id');
    return StudentDetail.fromJson(asMap(result.data));
  }

  Future<AttendanceHistory> studentAttendance(String id) async {
    final result = await _api.get('/mentor/attendance/students/$id');
    return AttendanceHistory.fromJson(asMap(result.data));
  }

  Future<List<BatchRow>> batches() async {
    final result = await _api.get('/mentor/batches');
    return asMaps(result.data).map(BatchRow.fromJson).toList();
  }

  Future<BatchDetail> batchDetail(String id) async {
    final result = await _api.get('/mentor/batches/$id');
    return BatchDetail.fromJson(asMap(result.data));
  }

  Future<MentorStudentLessons> studentLessons(
    String batchId,
    String studentId,
  ) async {
    final result = await _api.get(
      '/mentor/batches/$batchId/students/$studentId/lessons',
    );
    return MentorStudentLessons.fromJson(asMap(result.data));
  }

  Future<void> setStudentLesson(
    String batchId,
    String studentId,
    String lessonId, {
    required bool completed,
  }) async {
    await _api.post(
      '/mentor/batches/$batchId/students/$studentId/lessons/$lessonId/progress',
      {'completed': completed, 'progressPercent': completed ? 100 : 0},
    );
  }

  Future<AttendanceSheet> attendanceSheet(String batchId, String date) async {
    final result = await _api.get('/mentor/batches/$batchId/attendance', {
      'date': date,
    });
    return AttendanceSheet.fromJson(asMap(result.data));
  }

  Future<void> markAttendance(
    String batchId,
    String date,
    Map<String, String> statuses,
  ) async {
    await _api.post('/mentor/batches/$batchId/attendance', {
      'batchId': batchId,
      'date': date,
      'records': statuses.entries
          .map((entry) => {'studentId': entry.key, 'status': entry.value})
          .toList(),
    });
  }

  Future<List<Assignment>> assignments() async {
    final result = await _api.get('/mentor/assignments');
    return asMaps(result.data).map(Assignment.fromJson).toList();
  }

  Future<Assignment> assignment(String id) async {
    final result = await _api.get('/mentor/assignments/$id');
    return Assignment.fromJson(asMap(result.data));
  }

  Future<Assignment> createAssignment(Map<String, dynamic> payload) async {
    final result = await _api.post('/mentor/assignments', payload);
    return Assignment.fromJson(asMap(result.data));
  }

  Future<Assignment> updateAssignment(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final result = await _api.patch('/mentor/assignments/$id', payload);
    return Assignment.fromJson(asMap(result.data));
  }

  Future<void> deleteAssignment(String id) =>
      _api.delete('/mentor/assignments/$id');

  Future<void> grade(
    String assignmentId,
    String submissionId,
    int marks,
    String feedback,
  ) async {
    await _api.post(
      '/mentor/assignments/$assignmentId/submissions/$submissionId/grade',
      {'marks': marks, 'feedback': feedback},
    );
  }

  Future<List<Notice>> announcements() async {
    final result = await _api.get('/mentor/announcements');
    return asMaps(result.data)
        .map((item) => Notice.fromJson(item, contentKey: 'content'))
        .toList();
  }

  Future<AcademicCalendarData> calendar() async {
    final result = await _api.get('/mentor/calendar');
    return AcademicCalendarData.fromJson(asMap(result.data));
  }

  @override
  Future<List<Notice>> notifications() async {
    final result = await _api.get('/mentor/notifications', {'limit': 20});
    return asMaps(result.data).map(Notice.fromJson).toList();
  }

  @override
  Future<void> markNotificationRead(String id) =>
      _api.patch('/mentor/notifications/$id/read');

  @override
  Future<void> markAllNotificationsRead() =>
      _api.patch('/mentor/notifications/read-all');

  Future<void> createAnnouncement(
    String title,
    String content,
    String target,
  ) async {
    await _api.post('/mentor/announcements', {
      'title': title,
      'content': content,
      'target': target,
    });
  }


  Future<List<ChatMessage>> messages(String batchId) async {
    final result = await _api.get('/mentor/batches/$batchId/messages');
    return asMaps(result.data).map(ChatMessage.fromJson).toList();
  }

  Future<ChatMessage> sendMessage(String batchId, {required String content, String? attachmentUrl}) async {
    final result = await _api.post('/mentor/batches/$batchId/messages', {
      'content': content,
      if (attachmentUrl != null && attachmentUrl.isNotEmpty) 'attachmentUrl': attachmentUrl,
    });
    return ChatMessage.fromJson(asMap(result.data));
  }

  Future<Map<String, dynamic>> uploadChatAttachment({
    required String filename,
    required List<int> bytes,
  }) async {
    final result = await _api.uploadFileMultipart(
      '/mentor/chat/attachment',
      fieldName: 'file',
      filename: filename,
      bytes: bytes,
    );
    return asMap(result.data);
  }

  // Slots (project discussion / mock interview)
  Future<List<MentorSlotItem>> slots() async {
    final result = await _api.get('/mentor/slots');
    return asMaps(result.data).map(MentorSlotItem.fromJson).toList();
  }

  Future<List<Map<String, dynamic>>> slotStudents() async {
    final result = await _api.get('/mentor/slot-students');
    return asMaps(result.data);
  }

  Future<void> createSlot(Map<String, dynamic> payload) => _api.post('/mentor/slots', payload);
  Future<void> assignSlot(String slotId, String studentId) => _api.post('/mentor/slots/$slotId/assign', {'studentId': studentId});
  Future<void> deleteSlot(String id) => _api.delete('/mentor/slots/$id');

  Future<List<ProjectSubmissionItem>> projectSubmissions() async {
    final result = await _api.get('/mentor/project-submissions');
    return asMaps(result.data).map(ProjectSubmissionItem.fromJson).toList();
  }

  Future<void> reviewProjectSubmission(String id, {String? status, String? feedback}) =>
      _api.patch('/mentor/project-submissions/$id/review', {
        if (status != null) 'status': status,
        if (feedback != null) 'feedback': feedback,
      });
}