class CategoryModel {
  final int id;
  final String code;
  final String name;
  final String? description;
  final String? icon;
  final int ticketsCount;

  const CategoryModel({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    this.icon,
    required this.ticketsCount,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: json['id'],
    code: json['code'] ?? '',
    name: json['name'] ?? '',
    description: json['description'],
    icon: json['icon'],
    ticketsCount: json['tickets_count'] ?? 0,
  );
}

class TicketModel {
  final int id;
  final int number;
  final String title;
  final CategoryModel? category;
  final int questionsCount;
  final ProgressModel? progress;

  const TicketModel({
    required this.id,
    required this.number,
    required this.title,
    this.category,
    required this.questionsCount,
    this.progress,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) => TicketModel(
    id: json['id'],
    number: json['number'],
    title: json['title'] ?? '',
    category: json['category'] != null ? CategoryModel.fromJson(json['category']) : null,
    questionsCount: json['questions_count'] ?? 0,
    progress: json['progress'] != null ? ProgressModel.fromJson(json['progress']) : null,
  );
}

class ProgressModel {
  final double completionPercent;
  final int correctAnswers;
  final bool isCompleted;

  const ProgressModel({
    required this.completionPercent,
    required this.correctAnswers,
    required this.isCompleted,
  });

  factory ProgressModel.fromJson(Map<String, dynamic> json) => ProgressModel(
    completionPercent: (json['completion_percent'] ?? 0).toDouble(),
    correctAnswers: json['correct_answers'] ?? 0,
    isCompleted: json['is_completed'] ?? false,
  );
}

class QuestionModel {
  final int id;
  final String question;
  final String? image;
  final List<OptionModel> options;
  final String? explanation;
  final String? topic;
  final String? difficulty;
  bool? isFavorite;

  QuestionModel({
    required this.id,
    required this.question,
    this.image,
    required this.options,
    this.explanation,
    this.topic,
    this.difficulty,
    this.isFavorite,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) => QuestionModel(
    id: json['id'],
    question: json['question'] ?? '',
    image: json['image'],
    options: (json['options'] as List? ?? []).map((o) => OptionModel.fromJson(o)).toList(),
    explanation: json['explanation'],
    topic: json['topic'],
    difficulty: json['difficulty'],
    isFavorite: json['is_favorite'],
  );
}

class OptionModel {
  final int? index;
  final String text;
  final bool? isCorrect;

  const OptionModel({this.index, required this.text, this.isCorrect});

  factory OptionModel.fromJson(Map<String, dynamic> json) => OptionModel(
    index: json['index'],
    text: json['text'] ?? '',
    isCorrect: json['is_correct'],
  );
}
