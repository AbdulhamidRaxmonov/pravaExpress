class SignGroupModel {
  final int id;
  final String code;
  final String name;
  final String? icon;
  final String? color;
  final int signsCount;

  const SignGroupModel({
    required this.id,
    required this.code,
    required this.name,
    this.icon,
    this.color,
    required this.signsCount,
  });

  factory SignGroupModel.fromJson(Map<String, dynamic> json) => SignGroupModel(
    id: json['id'],
    code: json['code'] ?? '',
    name: json['name'] ?? '',
    icon: json['icon'],
    color: json['color'],
    signsCount: json['signs_count'] ?? 0,
  );
}

class RoadSignModel {
  final int id;
  final String code;
  final String name;
  final String? image;
  final String? description;
  final SignGroupModel? group;

  const RoadSignModel({
    required this.id,
    required this.code,
    required this.name,
    this.image,
    this.description,
    this.group,
  });

  factory RoadSignModel.fromJson(Map<String, dynamic> json) => RoadSignModel(
    id: json['id'],
    code: json['code'] ?? '',
    name: json['name'] ?? '',
    image: json['image'],
    description: json['description'],
    group: json['group'] != null ? SignGroupModel.fromJson(json['group']) : null,
  );
}
