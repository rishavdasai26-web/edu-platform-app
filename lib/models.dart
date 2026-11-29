int _toInt(dynamic v) => v is int ? v : int.tryParse('${v ?? 0}') ?? 0;

class User {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? phone;
  final String? apiToken;
  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.apiToken,
  });
  factory User.fromJson(Map<String, dynamic> j) => User(
        id: _toInt(j['id']),
        name: (j['name'] ?? '') as String,
        email: (j['email'] ?? '') as String,
        role: (j['role'] ?? 'student') as String,
        phone: j['phone']?.toString(),
        apiToken: j['api_token']?.toString(),
      );
}

class ClassItem {
  final int id;
  final String title;
  final String description;
  final String type;
  final String? meetLink;
  final String? videoUrl;
  final int enrolled;
  ClassItem({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    this.meetLink,
    this.videoUrl,
    this.enrolled = 0,
  });
  factory ClassItem.fromJson(Map<String, dynamic> j) => ClassItem(
        id: _toInt(j['id']),
        title: (j['title'] ?? '') as String,
        description: (j['description'] ?? '') as String,
        type: (j['type'] ?? 'live') as String,
        meetLink: (j['meet_link'] != null && j['meet_link'].toString().isNotEmpty)
            ? j['meet_link'].toString()
            : null,
        videoUrl: (j['video_url'] != null && j['video_url'].toString().isNotEmpty)
            ? j['video_url'].toString()
            : null,
        enrolled: _toInt(j['enrolled']),
      );
}

class MaterialItem {
  final int id;
  final String title;
  final String? fileUrl;
  MaterialItem({required this.id, required this.title, this.fileUrl});
  factory MaterialItem.fromJson(Map<String, dynamic> j) => MaterialItem(
        id: _toInt(j['id']),
        title: (j['title'] ?? '') as String,
        fileUrl: (j['file_url'] != null && j['file_url'].toString().isNotEmpty)
            ? j['file_url'].toString()
            : null,
      );
}

class QuizBrief {
  final int id;
  final String title;
  QuizBrief({required this.id, required this.title});
  factory QuizBrief.fromJson(Map<String, dynamic> j) => QuizBrief(
        id: _toInt(j['id']),
        title: (j['title'] ?? '') as String,
      );
}

class ClassDetail {
  final ClassItem cls;
  final List<MaterialItem> materials;
  final QuizBrief? quiz;
  ClassDetail({required this.cls, required this.materials, this.quiz});
  factory ClassDetail.fromJson(Map<String, dynamic> d) => ClassDetail(
        cls: ClassItem.fromJson(Map<String, dynamic>.from(d['class'] as Map)),
        materials: ((d['materials'] ?? []) as List)
            .map((e) => MaterialItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        quiz: d['quiz'] is Map
            ? QuizBrief.fromJson(Map<String, dynamic>.from(d['quiz'] as Map))
            : null,
      );
}

class Attendance {
  final int id;
  final int classId;
  final String status;
  final String title;
  Attendance({
    required this.id,
    required this.classId,
    required this.status,
    required this.title,
  });
  factory Attendance.fromJson(Map<String, dynamic> j) => Attendance(
        id: _toInt(j['id']),
        classId: _toInt(j['class_id']),
        status: (j['status'] ?? 'present') as String,
        title: (j['title'] ?? '') as String,
      );
}

class Question {
  final int id;
  final String question;
  final String a;
  final String b;
  final String c;
  final String d;
  Question({
    required this.id,
    required this.question,
    required this.a,
    required this.b,
    required this.c,
    required this.d,
  });
  factory Question.fromJson(Map<String, dynamic> j) => Question(
        id: _toInt(j['id']),
        question: (j['question'] ?? '') as String,
        a: (j['opt_a'] ?? '') as String,
        b: (j['opt_b'] ?? '') as String,
        c: (j['opt_c'] ?? '') as String,
        d: (j['opt_d'] ?? '') as String,
      );
}

class Quiz {
  final int id;
  final String title;
  final List<Question> questions;
  Quiz({required this.id, required this.title, required this.questions});
  factory Quiz.fromJson(Map<String, dynamic> d) => Quiz(
        id: d['quiz'] is Map ? _toInt(d['quiz']['id']) : _toInt(d['id']),
        title: d['quiz'] is Map
            ? (d['quiz']['title'] ?? '') as String
            : (d['title'] ?? '') as String,
        questions: ((d['questions'] ?? []) as List)
            .map((e) => Question.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class StudentRow {
  final int id;
  final String name;
  final String email;
  String? status;
  StudentRow({
    required this.id,
    required this.name,
    required this.email,
    this.status,
  });
  factory StudentRow.fromJson(Map<String, dynamic> j) => StudentRow(
        id: _toInt(j['id']),
        name: (j['name'] ?? '') as String,
        email: (j['email'] ?? '') as String,
        status: j['status']?.toString(),
      );
}
