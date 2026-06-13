import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_widgets.dart';
import '../models/sign_model.dart';

final signGroupsProvider = FutureProvider<List<SignGroupModel>>((ref) async {
  final res = await ApiClient.instance.getSignGroups();
  return (res['data'] as List? ?? []).map((e) => SignGroupModel.fromJson(e)).toList();
});

class SignsScreen extends ConsumerStatefulWidget {
  const SignsScreen({super.key});

  @override
  ConsumerState<SignsScreen> createState() => _SignsScreenState();
}

class _SignsScreenState extends ConsumerState<SignsScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groupsAsync = ref.watch(signGroupsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Yo'l belgilari"),
      ),
      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: "Belgi qidirish (nom yoki kod)...",
                prefixIcon: const Icon(Icons.search, color: AppColors.primary, size: 22),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              ),
            ),
          ),

          Expanded(
            child: groupsAsync.when(
              loading: () => ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 6,
                itemBuilder: (_, __) => const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: ShimmerCard(height: 80),
                ),
              ),
              error: (e, _) => EmptyStateWidget(
                icon: Icons.error_outline,
                title: 'Xatolik',
                subtitle: e.toString(),
                action: ElevatedButton(
                  onPressed: () => ref.invalidate(signGroupsProvider),
                  child: const Text('Qayta yuklash'),
                ),
              ),
              data: (groups) => ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: groups.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) => _SignGroupCard(
                  group: groups[i],
                  onTap: () => context.push(
                    '/signs/group/${groups[i].id}?name=${Uri.encodeComponent(groups[i].name)}&color=${groups[i].color ?? 'FF1565C0'}',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignGroupCard extends StatelessWidget {
  final SignGroupModel group;
  final VoidCallback onTap;

  const _SignGroupCard({required this.group, required this.onTap});

  Color get _color {
    if (group.color == null) return AppColors.primary;
    try {
      return Color(int.parse('FF${group.color!.replaceAll('#', '')}', radix: 16));
    } catch (_) {
      return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: _color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.sign_language_rounded, color: _color, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(group.name,
                    style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text('${group.signsCount} ta belgi',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('${group.signsCount}',
                style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: _color,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: _color),
          ],
        ),
      ),
    );
  }
}
