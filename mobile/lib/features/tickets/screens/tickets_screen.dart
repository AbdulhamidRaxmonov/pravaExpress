import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_widgets.dart';
import '../models/ticket_model.dart';

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final res = await ApiClient.instance.getCategories();
  return (res['data'] as List? ?? []).map((e) => CategoryModel.fromJson(e)).toList();
});

final ticketsProvider = FutureProvider.family<List<TicketModel>, int?>((ref, catId) async {
  final res = await ApiClient.instance.getTickets(categoryId: catId);
  return (res['data'] as List? ?? []).map((e) => TicketModel.fromJson(e)).toList();
});

class TicketsScreen extends ConsumerStatefulWidget {
  const TicketsScreen({super.key});

  @override
  ConsumerState<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends ConsumerState<TicketsScreen> {
  int? _selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final ticketsAsync = ref.watch(ticketsProvider(_selectedCategoryId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Imtihon biletlari'),
        actions: [
          IconButton(
            icon: const Icon(Icons.quiz_rounded),
            tooltip: 'Mock imtihon',
            onPressed: () => context.push('/exam/start?type=mock_exam'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category filter
          categoriesAsync.when(
            loading: () => const SizedBox(height: 60),
            error: (_, __) => const SizedBox(),
            data: (categories) => Container(
              color: Colors.white,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    _CategoryFilter(
                      label: 'Hammasi',
                      selected: _selectedCategoryId == null,
                      onTap: () => setState(() => _selectedCategoryId = null),
                    ),
                    ...categories.map((cat) => _CategoryFilter(
                      label: cat.code,
                      selected: _selectedCategoryId == cat.id,
                      onTap: () => setState(() => _selectedCategoryId = cat.id),
                    )),
                  ],
                ),
              ),
            ),
          ),

          // Tickets list
          Expanded(
            child: ticketsAsync.when(
              loading: () => ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: 8,
                itemBuilder: (_, __) => const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: ShimmerCard(height: 76),
                ),
              ),
              error: (err, _) => EmptyStateWidget(
                icon: Icons.error_outline,
                title: 'Xatolik yuz berdi',
                subtitle: err.toString(),
                action: ElevatedButton(
                  onPressed: () => ref.invalidate(ticketsProvider(_selectedCategoryId)),
                  child: const Text('Qayta yuklash'),
                ),
              ),
              data: (tickets) {
                if (tickets.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.library_books_outlined,
                    title: 'Biletlar topilmadi',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: tickets.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => _TicketCard(
                    ticket: tickets[i],
                    onTap: () => context.push('/tickets/${tickets[i].id}'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryFilter({
    required this.label, required this.selected, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Text(label,
          style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final TicketModel ticket;
  final VoidCallback onTap;

  const _TicketCard({required this.ticket, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final progress = ticket.progress;
    final percent = (progress?.completionPercent ?? 0) / 100;
    final isCompleted = progress?.isCompleted ?? false;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isCompleted ? const Color(0xFFC8E6C9) : AppColors.divider,
            width: isCompleted ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Number badge
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppColors.success.withOpacity(0.1)
                    : AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text('${ticket.number}',
                  style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800,
                    color: isCompleted ? AppColors.success : AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(ticket.title,
                          style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isCompleted)
                        const Icon(Icons.check_circle_rounded,
                          color: AppColors.success, size: 18),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('${ticket.questionsCount} savol',
                        style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary,
                        ),
                      ),
                      if (progress != null) ...[
                        const Text(' · ',
                          style: TextStyle(color: AppColors.textHint)),
                        Text('${progress.completionPercent.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600,
                            color: isCompleted ? AppColors.success : AppColors.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: 6),
                    LinearPercentIndicator(
                      percent: percent.clamp(0.0, 1.0),
                      lineHeight: 4,
                      backgroundColor: AppColors.divider,
                      progressColor: isCompleted ? AppColors.success : AppColors.primary,
                      padding: EdgeInsets.zero,
                      barRadius: const Radius.circular(4),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}
