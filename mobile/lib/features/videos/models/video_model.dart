class VideoCategoryModel {
  final int id;
  final String name;
  final String? icon;
  final int videosCount;

  const VideoCategoryModel({
    required this.id,
    required this.name,
    this.icon,
    required this.videosCount,
  });

  factory VideoCategoryModel.fromJson(Map<String, dynamic> json) => VideoCategoryModel(
    id: json['id'],
    name: json['name'] ?? '',
    icon: json['icon'],
    videosCount: json['videos_count'] ?? 0,
  );
}

class VideoModel {
  final int id;
  final String title;
  final String? description;
  final String thumbnail;
  final String youtubeId;
  final int duration;
  final bool isPremium;
  final int viewsCount;
  final bool isWatched;
  final VideoCategoryModel? category;

  const VideoModel({
    required this.id,
    required this.title,
    this.description,
    required this.thumbnail,
    required this.youtubeId,
    required this.duration,
    required this.isPremium,
    required this.viewsCount,
    required this.isWatched,
    this.category,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) => VideoModel(
    id: json['id'],
    title: json['title'] ?? '',
    description: json['description'],
    thumbnail: json['thumbnail'] ?? 'https://img.youtube.com/vi/${json['youtube_id']}/hqdefault.jpg',
    youtubeId: json['youtube_id'] ?? '',
    duration: json['duration'] ?? 0,
    isPremium: json['is_premium'] ?? false,
    viewsCount: json['views_count'] ?? 0,
    isWatched: json['is_watched'] ?? false,
    category: json['category'] != null ? VideoCategoryModel.fromJson(json['category']) : null,
  );

  String get formattedDuration {
    final minutes = duration ~/ 60;
    final seconds = duration % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
