import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_widgets.dart';
import '../models/ticket_model.dart';

final ticketDetailProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, id) async {
  final res = await ApiClient.instance.getTicketQuestions(id);
  return res['data'] ?? {};
});

class TicketDetailScreen extends ConsumerWidget {
  final int ticketId;
  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(ticketDetailProvider(ticketId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: dataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Xatolik: $e')),
        data: (data) {
          final ticket = data['ticket'] as Map<String, dynamic>? ?? {};
          final questions = (data['questions'] as List? ?? [])
              .map((q) => QuestionModel.fromJson(q))
              .toList();
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 100,
                pinned: true,
                backgroundColor: AppColors.primary,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text("Bilet #${ticket['number'] ?? ''} - ${ticket['title'] ?? ''}",
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton.icon(
                    icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                    label: const Text("Boshlash", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    onPressed: () => context.push('/exam/start?type=practice&ticket_id=$ticketId'),
                  ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _QuestionPreviewCard(
                      question: questions[i],
                      index: i,
                    ),
                    childCount: questions.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuestionPreviewCard extends StatelessWidget {
  final QuestionModel question;
  final int index;
  const _QuestionPreviewCard({required this.question, required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text('${index + 1}',
                    style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(question.question,
                  style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary, height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          if (question.image != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                question.image!,
                height: 140, width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
          const SizedBox(height: 12),
          ...question.options.asMap().entries.map((entry) {
            final i = entry.key;
            final opt = entry.value;
            final isCorrect = opt.isCorrect ?? false;
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isCorrect
                    ? AppColors.success.withOpacity(0.08)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isCorrect ? AppColors.success : AppColors.divider,
                ),
              ),
              child: Row(
                children: [
                  Text('${String.fromCharCode(65 + i)}.',
                    style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700,
                      color: isCorrect ? AppColors.success : AppColors.textHint,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(opt.text,
                      style: TextStyle(
                        fontSize: 13,
                        color: isCorrect ? AppColors.success : AppColors.textPrimary,
                        fontWeight: isCorrect ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                  if (isCorrect) const Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 16),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
