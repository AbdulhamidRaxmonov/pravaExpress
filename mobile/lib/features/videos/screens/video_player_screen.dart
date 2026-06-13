import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../models/video_model.dart';

final videoDetailProvider = FutureProvider.family<VideoModel, int>((ref, id) async {
  final res = await ApiClient.instance.getVideoDetail(id);
  return VideoModel.fromJson(res['data']);
});

class VideoPlayerScreen extends ConsumerStatefulWidget {
  final int videoId;
  const VideoPlayerScreen({super.key, required this.videoId});

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends ConsumerState<VideoPlayerScreen> {
  YoutubePlayerController? _controller;

  void _initPlayer(String youtubeId) {
    _controller = YoutubePlayerController(
      initialVideoId: youtubeId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        enableCaption: true,
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final videoAsync = ref.watch(videoDetailProvider(widget.videoId));

    return Scaffold(
      backgroundColor: Colors.black,
      body: videoAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 12),
              Text('Xatolik: $e',
                style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref.invalidate(videoDetailProvider(widget.videoId)),
                child: const Text('Qayta yuklash'),
              ),
            ],
          ),
        ),
        data: (video) {
          if (_controller == null) _initPlayer(video.youtubeId);
          return YoutubePlayerBuilder(
            player: YoutubePlayer(
              controller: _controller!,
              showVideoProgressIndicator: true,
              progressIndicatorColor: AppColors.primary,
              progressColors: const ProgressBarColors(
                playedColor: AppColors.primary,
                handleColor: AppColors.primaryLight,
              ),
              onEnded: (_) {
                ApiClient.instance.saveVideoProgress(widget.videoId, 100);
              },
            ),
            builder: (context, player) {
              return Scaffold(
                backgroundColor: AppColors.background,
                appBar: AppBar(
                  title: Text(video.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                body: ListView(
                  children: [
                    player,
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Text(video.title,
                            style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Meta
                          Row(
                            children: [
                              const Icon(Icons.visibility_outlined,
                                size: 14, color: AppColors.textHint),
                              const SizedBox(width: 4),
                              Text('${video.viewsCount} marta ko\'rildi',
                                style: const TextStyle(
                                  fontSize: 12, color: AppColors.textHint,
                                ),
                              ),
                              if (video.isPremium) ...[
                                const SizedBox(width: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.warning,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text('Premium',
                                    style: TextStyle(
                                      color: Colors.white, fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                              if (video.category != null) ...[
                                const SizedBox(width: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(video.category!.name,
                                    style: const TextStyle(
                                      color: AppColors.primary, fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),

                          if (video.description != null) ...[
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 12),
                            const Text('Tavsif',
                              style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(video.description!,
                              style: const TextStyle(
                                fontSize: 14, color: AppColors.textSecondary,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
