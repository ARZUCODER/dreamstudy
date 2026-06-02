class CourseQuestion {
  final String id;
  final String text;
  final List<String> options;
  final int correctAnswerIndex;

  CourseQuestion({
    required this.id,
    required this.text,
    required this.options,
    required this.correctAnswerIndex,
  });

  factory CourseQuestion.fromJson(Map<String, dynamic> json) {
    return CourseQuestion(
      id: json['id'] as String,
      text: json['text'] as String,
      options: List<String>.from(json['options']),
      correctAnswerIndex: json['correctAnswerIndex'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'options': options,
      'correctAnswerIndex': correctAnswerIndex,
    };
  }
}

class CourseLesson {
  final String id;
  final String title;
  final String description;
  final String? videoUrl;
  final String theory;
  final List<CourseQuestion> quiz;

  CourseLesson({
    required this.id,
    required this.title,
    required this.description,
    this.videoUrl,
    required this.theory,
    required this.quiz,
  });

  factory CourseLesson.fromJson(Map<String, dynamic> json) {
    return CourseLesson(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      videoUrl: json['videoUrl'] as String?,
      theory: json['theory'] as String,
      quiz: (json['quiz'] as List).map((e) => CourseQuestion.fromJson(e)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'videoUrl': videoUrl,
      'theory': theory,
      'quiz': quiz.map((e) => e.toJson()).toList(),
    };
  }
}

class CourseSubject {
  final String id;
  final String title;
  final String description;
  final String icon;
  final String color;
  final List<CourseLesson> lessons;

  CourseSubject({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.lessons,
  });

  factory CourseSubject.fromJson(Map<String, dynamic> json) {
    return CourseSubject(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      color: json['color'] as String,
      lessons: (json['lessons'] as List).map((e) => CourseLesson.fromJson(e)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'color': color,
      'lessons': lessons.map((e) => e.toJson()).toList(),
    };
  }
}