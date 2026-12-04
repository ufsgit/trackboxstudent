import 'package:anandhu_s_application4/core/utils/pref_utils.dart';
import 'package:anandhu_s_application4/http/http_request.dart';
import 'package:anandhu_s_application4/http/http_urls.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BlockedUserItem {
  final int teacherId;
  final String teacherName;
  final String blockedAt;

  BlockedUserItem({
    required this.teacherId,
    required this.teacherName,
    required this.blockedAt,
  });

  factory BlockedUserItem.fromJson(Map<String, dynamic> json) {
    final rawId = json['teacher_id'] ?? json['blocked_teacher_id'] ?? 0;
    return BlockedUserItem(
      teacherId: rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0,
      teacherName:
          (json['teacher_name'] ?? json['blocked_teacher_name'] ?? 'Unknown')
              .toString(),
      blockedAt: (json['blocked_at'] ?? json['created_at'] ?? '').toString(),
    );
  }
}

class ModerationResult {
  final bool success;
  final String message;

  ModerationResult({required this.success, required this.message});
}

/// Centralizes User Reporting, Message Reporting, and User Blocking API calls
/// and keeps local SharedPreferences ('blocked_teachers') in sync.
class ModerationService {
  static const String _blockedPrefsKey = 'blocked_teachers';

  static final RxSet<String> blockedTeacherIds = <String>{}.obs;

  static Future<(String, String)> _getStudentIdentity() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('breffini_student_id') ??
        PrefUtils().getStudentId();
    final name =
        prefs.getString('First_Name') ?? PrefUtils().getStudentName();
    return (id, name == 'NA' ? '' : name);
  }

  static Future<void> loadLocalBlockedUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_blockedPrefsKey) ?? [];
    blockedTeacherIds
      ..clear()
      ..addAll(list);
  }

  static Future<void> _saveLocalBlockedIds(Iterable<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final unique = ids.toSet().toList();
    await prefs.setStringList(_blockedPrefsKey, unique);
    blockedTeacherIds
      ..clear()
      ..addAll(unique);
  }

  static bool isTeacherBlockedLocal(int teacherId) {
    return blockedTeacherIds.contains(teacherId.toString());
  }

  /// POST /student/Report_User
  static Future<ModerationResult> reportUser({
    required int teacherId,
    required String teacherName,
    required String reason,
    String additionalComments = '',
  }) async {
    final (studentId, studentName) = await _getStudentIdentity();
    final response = await HttpRequest.httpPostBodyRequest(
      endPoint: HttpUrls.reportUser,
      bodyData: {
        'reported_by_student_id': studentId,
        'reported_by_student_name': studentName,
        'reported_teacher_id': teacherId,
        'reported_teacher_name': teacherName,
        'report_reason': reason,
        'additional_comments': additionalComments,
      },
    );

    if (response != null && response.statusCode == 200) {
      final data = response.data;
      final ok = data is Map ? (data['status'] != false) : true;
      final msg = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : 'User reported successfully. Our team will review the report.';
      return ModerationResult(success: ok, message: msg);
    }

    return ModerationResult(
      success: false,
      message: 'Failed to submit report. Please try again.',
    );
  }

  /// POST /student/Report_Message
  static Future<ModerationResult> reportMessage({
    required String messageDocId,
    required String messageContent,
    required String messageFilePath,
    required String senderId,
    required String senderName,
    required bool isStudentSender,
    required int teacherId,
    required int courseId,
    required String reason,
  }) async {
    final (studentId, studentName) = await _getStudentIdentity();
    final response = await HttpRequest.httpPostBodyRequest(
      endPoint: HttpUrls.reportMessage,
      bodyData: {
        'reported_by_student_id': studentId,
        'reported_by_student_name': studentName,
        'message_doc_id': messageDocId,
        'message_content': messageContent,
        'message_file_path': messageFilePath,
        'sender_id': senderId,
        'sender_name': senderName,
        'is_student_sender': isStudentSender,
        'teacher_id': teacherId,
        'course_id': courseId,
        'report_reason': reason,
      },
    );

    if (response != null && response.statusCode == 200) {
      final data = response.data;
      final ok = data is Map ? (data['status'] != false) : true;
      final msg = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : 'Message reported successfully.';
      return ModerationResult(success: ok, message: msg);
    }

    return ModerationResult(
      success: false,
      message: 'Failed to submit report. Please try again.',
    );
  }

  /// POST /student/Block_User
  static Future<ModerationResult> blockUser({
    required int teacherId,
    required String teacherName,
  }) async {
    final (studentId, studentName) = await _getStudentIdentity();
    final response = await HttpRequest.httpPostBodyRequest(
      endPoint: HttpUrls.blockUser,
      bodyData: {
        'blocked_by_student_id': studentId,
        'blocked_by_student_name': studentName,
        'blocked_teacher_id': teacherId,
        'blocked_teacher_name': teacherName,
      },
    );

    if (response != null && response.statusCode == 200) {
      final data = response.data;
      final ok = data is Map ? (data['status'] != false) : true;
      if (ok) {
        final updated = {...blockedTeacherIds, teacherId.toString()};
        await _saveLocalBlockedIds(updated);
      }
      final msg = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : '$teacherName has been blocked.';
      return ModerationResult(success: ok, message: msg);
    }

    return ModerationResult(
      success: false,
      message: 'Failed to block user. Please try again.',
    );
  }

  /// POST /student/Unblock_User
  static Future<ModerationResult> unblockUser({
    required int teacherId,
  }) async {
    final (studentId, _) = await _getStudentIdentity();
    final response = await HttpRequest.httpPostBodyRequest(
      endPoint: HttpUrls.unblockUser,
      bodyData: {
        'blocked_by_student_id': studentId,
        'blocked_teacher_id': teacherId,
      },
    );

    if (response != null && response.statusCode == 200) {
      final data = response.data;
      final ok = data is Map ? (data['status'] != false) : true;
      if (ok) {
        final updated = Set<String>.from(blockedTeacherIds)
          ..remove(teacherId.toString());
        await _saveLocalBlockedIds(updated);
      }
      final msg = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : 'User has been unblocked successfully.';
      return ModerationResult(success: ok, message: msg);
    }

    return ModerationResult(
      success: false,
      message: 'Failed to unblock user. Please try again.',
    );
  }

  /// GET /student/Get_Blocked_Users/:student_id
  static Future<List<BlockedUserItem>> fetchBlockedUsers() async {
    final (studentId, _) = await _getStudentIdentity();
    if (studentId.isEmpty || studentId == '0') {
      await loadLocalBlockedUsers();
      return [];
    }

    final response = await HttpRequest.httpGetRequest(
      endPoint: HttpUrls.getBlockedUsers(studentId),
    );

    if (response != null && response.statusCode == 200 && response.data is Map) {
      final rawList = response.data['data'];
      if (rawList is List) {
        final items = rawList
            .whereType<Map>()
            .map((e) =>
                BlockedUserItem.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        await _saveLocalBlockedIds(
            items.map((e) => e.teacherId.toString()));
        return items;
      }
    }

    await loadLocalBlockedUsers();
    return [];
  }
}
