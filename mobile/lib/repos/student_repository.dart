import '../core/api_client.dart';
import '../models/models.dart';
import 'notifications_repository.dart';

class StudentRepository implements NotificationsRepository {
  StudentRepository(this._api);

  final ApiClient _api;

  Future<StudentDashboard> dashboard() async {
    final result = await _api.get('/student/dashboard');
    return StudentDashboard.fromJson(asMap(result.data));
  }

  Future<List<Course>> courses() async {
    final result = await _api.get('/student/courses');
    return asMaps(result.data).map(Course.fromJson).toList();
  }

  /// Every course in the catalogue, including courses the student is not
  /// enrolled in yet.
  Future<List<Course>> exploreCourses() async {
    final result = await _api.get('/student/courses/explore');
    return asMaps(result.data).map(Course.fromJson).toList();
  }

  Future<Course> course(String id) async {
    final result = await _api.get('/student/courses/$id');
    return Course.fromJson(asMap(result.data));
  }

  /// Absolute URL for lesson videos and attachments served by the API.
  String mediaUrl(String url) => _api.mediaUrl(url);

  Future<Course> coursePreview(String id) async {
    final result = await _api.get('/student/courses/$id/preview');
    return Course.fromJson(asMap(result.data));
  }

  Future<ApiResult<dynamic>> expressCourseInterest(String id) =>
      _api.post('/student/courses/$id/interest');

  Future<List<Assignment>> assignments({int page = 1, int limit = 20}) async {
    final result = await _api.get('/student/assignments', {
      'page': page,
      'limit': limit,
    });
    return asMaps(result.data).map(Assignment.fromJson).toList();
  }

  Future<void> submitAssignment(
    String id, {
    String? content,
    String? filePath,
    String? fileName,
    List<int>? fileBytes,
  }) async {
    final hasFile =
        (filePath != null && filePath.isNotEmpty) || (fileBytes != null && fileBytes.isNotEmpty);
    if (hasFile) {
      await _api.uploadFileMultipart(
        '/student/assignments/$id/submit',
        fieldName: 'file',
        filePath: filePath,
        filename: fileName,
        bytes: fileBytes,
        fields: {
          if (content != null && content.isNotEmpty) 'content': content,
        },
      );
    } else {
      await _api.post('/student/assignments/$id/submit', {'content': content ?? ''});
    }
  }

  Future<AttendanceHistory> attendance() async {
    final result = await _api.get('/student/attendance');
    return AttendanceHistory.fromJson(asMap(result.data));
  }

  Future<List<Notice>> announcements() async {
    final result = await _api.get('/student/announcements', {'limit': 20});
    return asMaps(result.data)
        .map((item) => Notice.fromJson(item, contentKey: 'content'))
        .toList();
  }

  Future<AcademicCalendarData> calendar() async {
    final result = await _api.get('/student/calendar');
    return AcademicCalendarData.fromJson(asMap(result.data));
  }

  @override
  Future<List<Notice>> notifications() async {
    final result = await _api.get('/student/notifications', {'limit': 20});
    return asMaps(result.data).map(Notice.fromJson).toList();
  }

  @override
  Future<void> markNotificationRead(String id) =>
      _api.patch('/student/notifications/$id/read');

  @override
  Future<void> markAllNotificationsRead() =>
      _api.patch('/student/notifications/read-all');

  Future<List<ChatMessage>> messages() async {
    final result = await _api.get('/student/messages');
    return asMaps(result.data).map(ChatMessage.fromJson).toList();
  }

  Future<ChatMessage> sendMessage({required String content, String? attachmentUrl}) async {
    final result = await _api.post('/student/messages', {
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
      '/student/chat/attachment',
      fieldName: 'file',
      filename: filename,
      bytes: bytes,
    );
    return asMap(result.data);
  }

  Future<FeeSummary?> myFees() async {
    final result = await _api.get('/student/fees');
    return FeeSummary.fromJson(asMap(result.data));
  }

  Future<List<FeePayment>> myPayments() async {
    final result = await _api.get('/student/fees/payments', {'limit': 50});
    return asMaps(result.data).map(FeePayment.fromJson).toList();
  }

  Future<Map<String, dynamic>> myBatch() async {
    final result = await _api.get('/student/batch');
    return asMap(result.data);
  }

  // Slots
  Future<List<MentorSlotItem>> openSlots() async {
    final result = await _api.get('/student/slots');
    return asMaps(result.data).map(MentorSlotItem.fromJson).toList();
  }

  Future<void> confirmSlotBooking(String id) => _api.patch('/student/slot-bookings/$id/confirm');
  Future<List<SlotBookingItem>> mySlotBookings() async {
    final result = await _api.get('/student/slot-bookings');
    return asMaps(result.data).map(SlotBookingItem.fromJson).toList();
  }
  Future<void> cancelSlotBooking(String id) => _api.patch('/student/slot-bookings/$id/cancel');

  // Project submissions
  Future<List<ProjectSubmissionItem>> myProjects() async {
    final result = await _api.get('/student/projects');
    return asMaps(result.data).map(ProjectSubmissionItem.fromJson).toList();
  }

  Future<void> submitProject({
    required String title,
    String? description,
    String? projectUrl,
    String? filePath,
  }) async {
    if (filePath != null && filePath.isNotEmpty) {
      await _api.uploadFileMultipart(
        '/student/projects',
        fieldName: 'file',
        filePath: filePath,
        fields: {
          'title': title,
          if (description != null && description.isNotEmpty) 'description': description,
          if (projectUrl != null && projectUrl.isNotEmpty) 'projectUrl': projectUrl,
        },
      );
    } else {
      await _api.post('/student/projects', {
        'title': title,
        if (description != null && description.isNotEmpty) 'description': description,
        if (projectUrl != null && projectUrl.isNotEmpty) 'projectUrl': projectUrl,
      });
    }
  }

  Future<Map<String, dynamic>> profile() async {
    final result = await _api.get('/auth/me');
    return asMap(result.data);
  }
}


