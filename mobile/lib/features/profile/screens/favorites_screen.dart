import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../tickets/models/ticket_model.dart';

final favoritesProvider = FutureProvider<List<QuestionModel>>((ref) async {
  final res = await ApiClient.instance.getFavorites();
  return (res['data'] as List? ?? []).map((q) => QuestionModel.fromJson(q)).toList();
});

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favAsync = ref.watch(favoritesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Sevimli savollar')),
      body: favAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyStateWidget(
          icon: Icons.error_outline, title: 'Xatolik', subtitle: e.toString(),
        ),
        data: (questions) => questions.isEmpty
            ? const EmptyStateWidget(
                icon: Icons.favorite_border_rounded,
                title: 'Sevimlilar yo\'q',
                subtitle: 'Imtihon paytida ♡ belgisini bosib savollarni saqlang',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: questions.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final q = questions[i];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(q.question,
                          style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary, height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...q.options.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final opt = entry.value;
                          final correct = opt.isCorrect ?? false;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 5),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              color: correct
                                  ? AppColors.success.withOpacity(0.08)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: correct ? AppColors.success : AppColors.divider,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text('${String.fromCharCode(65 + idx)}.',
                                  style: TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w700,
                                    color: correct ? AppColors.success : AppColors.textHint,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(opt.text,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: correct ? AppColors.success : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                if (correct)
                                  const Icon(Icons.check_circle_rounded,
                                    color: AppColors.success, size: 14),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
