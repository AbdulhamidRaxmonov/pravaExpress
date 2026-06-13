import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../providers/exam_provider.dart';
import '../../../features/tickets/models/ticket_model.dart';

class ExamScreen extends ConsumerStatefulWidget {
  final String examType;
  final int? ticketId;

  const ExamScreen({super.key, required this.examType, this.ticketId});

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen> {
  Timer? _timer;
  final _pageCtrl = PageController();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startExam());
  }

  Future<void> _startExam() async {
    final success = await ref.read(examProvider.notifier).startExam(
      examType: widget.examType,
      ticketId: widget.ticketId,
    );
    if (!success || !mounted) return;

    final session = ref.read(examProvider).session;
    if (session?.timeLimit != null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        ref.read(examProvider.notifier).incrementTime();
        final elapsed = ref.read(examProvider).secondsElapsed;
        if (elapsed >= session!.timeLimit!) {
          _timer?.cancel();
          _submitExam();
        }
      });
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        ref.read(examProvider.notifier).incrementTime();
      });
    }
    setState(() => _initialized = true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitExam() async {
    _timer?.cancel();
    final result = await ref.read(examProvider.notifier).submitExam();
    if (result != null && mounted) {
      context.pushReplacement('/exam/result');
    }
  }

  @override
  Widget build(BuildContext context) {
    final examState = ref.watch(examProvider);

    if (!_initialized || examState.isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("Imtihon yuklanmoqda..."),
            ],
          ),
        ),
      );
    }

    if (examState.session == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: 16),
              Text(examState.error ?? 'Xatolik'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('Orqaga'),
              ),
            ],
          ),
        ),
      );
    }

    final session = examState.session!;
    final timeLimit = session.timeLimit;
    final elapsed = examState.secondsElapsed;
    final remaining = timeLimit != null ? (timeLimit - elapsed).clamp(0, timeLimit) : null;

    return WillPopScope(
      onWillPop: () async {
        return await _showExitDialog();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () async {
              if (await _showExitDialog()) {
                if (mounted) context.pop();
              }
            },
          ),
          title: Column(
            children: [
              Text(_getExamTitle(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
              Text(
                '${examState.currentIndex + 1}/${session.totalQuestions} savol',
                style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.8)),
              ),
            ],
          ),
          actions: [
            if (remaining != null)
              _TimerWidget(remaining: remaining),
          ],
        ),
        body: Column(
          children: [
            // Progress bar
            Container(
              height: 4,
              color: Colors.white,
              child: LinearProgressIndicator(
                value: (examState.currentIndex + 1) / session.totalQuestions,
                backgroundColor: AppColors.divider,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),

            // Questions
            Expanded(
              child: PageView.builder(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: session.questions.length,
                itemBuilder: (context, i) {
                  final question = session.questions[i];
                  return _QuestionCard(
                    question: question,
                    selectedOption: examState.answers[question.id],
                    onSelect: (optIdx) {
                      ref.read(examProvider.notifier).selectAnswer(question.id, optIdx);
                    },
                  );
                },
              ),
            ),

            // Navigation
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Row(
                children: [
                  // Question dots
                  Expanded(
                    child: SizedBox(
                      height: 36,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: session.questions.length,
                        itemBuilder: (context, i) {
                          final q = session.questions[i];
                          final answered = examState.answers.containsKey(q.id);
                          final current = i == examState.currentIndex;
                          return GestureDetector(
                            onTap: () {
                              ref.read(examProvider.notifier).goToQuestion(i);
                              _pageCtrl.animateToPage(i,
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeInOut);
                            },
                            child: Container(
                              width: 28, height: 28,
                              margin: const EdgeInsets.only(right: 4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: current
                                    ? AppColors.primary
                                    : answered
                                        ? AppColors.success.withOpacity(0.2)
                                        : AppColors.divider,
                                border: current
                                    ? null
                                    : Border.all(
                                        color: answered ? AppColors.success : Colors.transparent,
                                      ),
                              ),
                              child: Center(
                                child: Text('${i + 1}',
                                  style: TextStyle(
                                    fontSize: 10, fontWeight: FontWeight.w700,
                                    color: current
                                        ? Colors.white
                                        : answered ? AppColors.success : AppColors.textHint,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Nav buttons
                  if (!examState.isLastQuestion)
                    GradientButton(
                      text: 'Keyingi',
                      onPressed: () {
                        ref.read(examProvider.notifier).goToNext();
                        _pageCtrl.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      icon: Icons.arrow_forward_rounded,
                    )
                  else
                    GradientButton(
                      text: 'Tugatish',
                      onPressed: examState.isSubmitting ? null : _submitExam,
                      isLoading: examState.isSubmitting,
                      icon: Icons.check_rounded,
                      color: AppColors.success,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _showExitDialog() async {
    return await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Imtihondan chiqish"),
        content: const Text("Imtihondan chiqsangiz natija saqlanmaydi. Davom etasizmi?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Yo'q"),
          ),
          ElevatedButton(
            onPressed: () {
              _timer?.cancel();
              ref.read(examProvider.notifier).reset();
              Navigator.pop(context, true);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text("Chiqish"),
          ),
        ],
      ),
    ) ?? false;
  }

  String _getExamTitle() {
    switch (widget.examType) {
      case 'mock_exam': return 'Mock imtihon';
      case 'marathon': return 'Marathon';
      default: return 'Mashq';
    }
  }
}

class _QuestionCard extends StatelessWidget {
  final QuestionModel question;
  final int? selectedOption;
  final ValueChanged<int> onSelect;

  const _QuestionCard({
    required this.question,
    required this.selectedOption,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question text
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Text(question.question,
              style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600,
                color: AppColors.textPrimary, height: 1.5,
              ),
            ),
          ),

          // Image
          if (question.image != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                question.image!,
                width: double.infinity, height: 200,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox(),
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Options
          ...question.options.asMap().entries.map((entry) {
            final i = entry.key;
            final opt = entry.value;
            final isSelected = selectedOption == i;

            return GestureDetector(
              onTap: () => onSelect(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withOpacity(0.06)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.divider,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? AppColors.primary : Colors.transparent,
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.divider,
                          width: 2,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(Icons.check_rounded,
                              size: 16, color: Colors.white)
                          : Center(
                              child: Text(String.fromCharCode(65 + i),
                                style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w700,
                                  color: AppColors.textHint,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(opt.text,
                        style: TextStyle(
                          fontSize: 14,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _TimerWidget extends StatelessWidget {
  final int remaining;
  const _TimerWidget({required this.remaining});

  @override
  Widget build(BuildContext context) {
    final mins = remaining ~/ 60;
    final secs = remaining % 60;
    final isLow = remaining <= 60;

    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isLow
            ? AppColors.error.withOpacity(0.2)
            : Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_rounded,
            size: 14,
            color: isLow ? AppColors.error : Colors.white),
          const SizedBox(width: 4),
          Text(
            '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}',
            style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700,
              color: isLow ? AppColors.error : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
