import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_widgets.dart';
import '../models/sign_model.dart';

final signsByGroupProvider = FutureProvider.family<List<RoadSignModel>, int>((ref, groupId) async {
  final res = await ApiClient.instance.getSignsByGroup(groupId);
  return (res['data']['signs'] as List? ?? []).map((e) => RoadSignModel.fromJson(e)).toList();
});

class SignGroupScreen extends ConsumerWidget {
  final int groupId;
  final String groupName;
  final String? groupColor;

  const SignGroupScreen({
    super.key,
    required this.groupId,
    required this.groupName,
    this.groupColor,
  });

  Color get _color {
    if (groupColor == null) return AppColors.primary;
    try {
      return Color(int.parse('FF${groupColor!.replaceAll('#', '')}', radix: 16));
    } catch (_) {
      return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signsAsync = ref.watch(signsByGroupProvider(groupId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(groupName),
        backgroundColor: _color,
        foregroundColor: Colors.white,
      ),
      body: signsAsync.when(
        loading: () => GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10,
            childAspectRatio: 0.8,
          ),
          itemCount: 9,
          itemBuilder: (_, __) => const ShimmerCard(height: 100),
        ),
        error: (e, _) => EmptyStateWidget(
          icon: Icons.error_outline, title: 'Xatolik', subtitle: e.toString(),
        ),
        data: (signs) => signs.isEmpty
            ? const EmptyStateWidget(
                icon: Icons.sign_language_outlined,
                title: 'Belgilar topilmadi',
              )
            : GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.82,
                ),
                itemCount: signs.length,
                itemBuilder: (context, i) => _SignCard(
                  sign: signs[i],
                  color: _color,
                  onTap: () => context.push('/signs/detail/${signs[i].id}'),
                ),
              ),
      ),
    );
  }
}

class _SignCard extends StatelessWidget {
  final RoadSignModel sign;
  final Color color;
  final VoidCallback onTap;

  const _SignCard({required this.sign, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: sign.image != null
                    ? Image.network(
                        sign.image!,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.sign_language_rounded, color: color, size: 36,
                        ),
                      )
                    : Icon(Icons.sign_language_rounded, color: color, size: 36),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.05),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: Column(
                children: [
                  Text(sign.code,
                    style: TextStyle(
                      fontSize: 10, fontWeight: FontWeight.w700, color: color,
                    ),
                  ),
                  Text(
                    sign.name,
                    style: const TextStyle(fontSize: 9, color: AppColors.textSecondary),
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
