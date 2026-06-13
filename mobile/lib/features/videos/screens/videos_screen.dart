import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_widgets.dart';
import '../models/video_model.dart';

final videoCategoriesProvider = FutureProvider<List<VideoCategoryModel>>((ref) async {
  final res = await ApiClient.instance.getVideoCategories();
  return (res['data'] as List? ?? []).map((e) => VideoCategoryModel.fromJson(e)).toList();
});

final videosProvider = FutureProvider.family<List<VideoModel>, int?>((ref, catId) async {
  final res = await ApiClient.instance.getVideos(categoryId: catId);
  return (res['data'] as List? ?? []).map((e) => VideoModel.fromJson(e)).toList();
});

class VideosScreen extends ConsumerStatefulWidget {
  const VideosScreen({super.key});

  @override
  ConsumerState<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends ConsumerState<VideosScreen> {
  int? _selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(videoCategoriesProvider);
    final videosAsync = ref.watch(videosProvider(_selectedCategoryId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("O'quv videolari")),
      body: Column(
        children: [
          // Categories
          categoriesAsync.when(
            loading: () => const SizedBox(height: 52),
            error: (_, __) => const SizedBox(),
            data: (cats) => Container(
              color: Colors.white,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    _CategoryChip(
                      label: 'Hammasi',
                      selected: _selectedCategoryId == null,
                      onTap: () => setState(() => _selectedCategoryId = null),
                    ),
                    ...cats.map((cat) => _CategoryChip(
                      label: cat.name,
                      selected: _selectedCategoryId == cat.id,
                      onTap: () => setState(() => _selectedCategoryId = cat.id),
                    )),
                  ],
                ),
              ),
            ),
          ),

          // Videos
          Expanded(
            child: videosAsync.when(
              loading: () => ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: 5,
                itemBuilder: (_, __) => const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: ShimmerCard(height: 100),
                ),
              ),
              error: (e, _) => EmptyStateWidget(
                icon: Icons.error_outline, title: 'Xatolik', subtitle: e.toString(),
              ),
              data: (videos) => videos.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.play_circle_outlined,
                      title: 'Videolar topilmadi',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: videos.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) => _VideoCard(
                        video: videos[i],
                        onTap: () => context.push('/videos/play/${videos[i].id}'),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.primary : AppColors.divider),
        ),
        child: Text(label,
          style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  final VideoModel video;
  final VoidCallback onTap;

  const _VideoCard({required this.video, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            // Thumbnail
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                  ),
                  child: Image.network(
                    video.thumbnail,
                    width: 120, height: 85,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 120, height: 85,
                      color: AppColors.primary.withOpacity(0.1),
                      child: const Icon(Icons.play_circle_rounded,
                        color: AppColors.primary, size: 32),
                    ),
                  ),
                ),
                Positioned(
                  right: 6, bottom: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(video.formattedDuration,
                      style: const TextStyle(
                        color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                if (video.isPremium)
                  Positioned(
                    left: 6, top: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.warning,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('PRO',
                        style: TextStyle(
                          color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(video.title,
                      style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    if (video.category != null)
                      Text(video.category!.name,
                        style: const TextStyle(
                          fontSize: 11, color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.visibility_outlined,
                          size: 12, color: AppColors.textHint),
                        const SizedBox(width: 4),
                        Text('${video.viewsCount}',
                          style: const TextStyle(
                            fontSize: 11, color: AppColors.textHint,
                          ),
                        ),
                        if (video.isWatched) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.check_circle_rounded,
                            size: 12, color: AppColors.success),
                          const SizedBox(width: 2),
                          const Text("Ko'rildi",
                            style: TextStyle(
                              fontSize: 11, color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
