import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../models/sign_model.dart';

final signDetailProvider = FutureProvider.family<RoadSignModel, int>((ref, id) async {
  final res = await ApiClient.instance.getSignDetail(id);
  return RoadSignModel.fromJson(res['data']);
});

class SignDetailScreen extends ConsumerWidget {
  final int signId;
  const SignDetailScreen({super.key, required this.signId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signAsync = ref.watch(signDetailProvider(signId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Belgi ma\'lumoti')),
      body: signAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Xatolik: $e')),
        data: (sign) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Sign image
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.divider),
                ),
                child: sign.image != null
                    ? Image.network(sign.image!, height: 160, fit: BoxFit.contain)
                    : const Icon(Icons.sign_language_rounded, size: 100, color: AppColors.primary),
              ),
              const SizedBox(height: 16),

              // Info
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(sign.code,
                            style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        if (sign.group != null) ...[
                          const SizedBox(width: 8),
                          Text(sign.group!.name,
                            style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(sign.name,
                      style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (sign.description != null) ...[
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),
                      const Text('Tavsif',
                        style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(sign.description!,
                        style: const TextStyle(
                          fontSize: 14, color: AppColors.textPrimary,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
