class Task {
  final int? id;
  final String title;
  final String course;
  final String description;
  final String deadline;
  final bool isDone;
  final String? photoBase64;
  final double? latitude;
  final double? longitude;

  const Task({
    this.id,
    required this.title,
    required this.course,
    required this.description,
    required this.deadline,
    this.isDone = false,
    this.photoBase64,
    this.latitude,
    this.longitude,
  });

  Task copyWith({
    int? id,
    String? title,
    String? course,
    String? description,
    String? deadline,
    bool? isDone,
    String? photoBase64,
    double? latitude,
    double? longitude,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      course: course ?? this.course,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      isDone: isDone ?? this.isDone,
      photoBase64: photoBase64 ?? this.photoBase64,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'course': course,
      'description': description,
      'deadline': deadline,
      'isDone': isDone ? 1 : 0,
      'photoBase64': photoBase64,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] ?? '',
      course: map['course'] ?? '',
      description: map['description'] ?? '',
      deadline: map['deadline'] ?? '',
      isDone: map['isDone'] == 1 || map['isDone'] == true,
      photoBase64: map['photoBase64'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'course': course,
      'description': description,
      'deadline': deadline,
      'isDone': isDone,
      'photoBase64': photoBase64,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: (json['id'] as num?)?.toInt(),
      title: json['title']?.toString() ?? '',
      course: json['course']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      deadline: json['deadline']?.toString() ?? '',
      isDone: json['isDone'] == true || json['completed'] == true,
      photoBase64: json['photoBase64'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }
}
