// lib/features/quizzes/quiz_result_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';

class QuizResultScreen extends StatelessWidget {
  final dynamic result;
  const QuizResultScreen({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    final quizResult = result is QuizResult ? result as QuizResult : null;
    final percentage = quizResult?.percentageDouble ?? 0.0;
    final passed = percentage >= 60;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              // Result illustration
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: 120, height: 120,
                decoration: BoxDecoration(
                  color: (passed ? AppColors.success : AppColors.error).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  passed ? Icons.emoji_events_rounded : Icons.replay_rounded,
                  size: 60,
                  color: passed ? AppColors.success : AppColors.error,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                passed ? '🎉 Well done!' : 'Keep trying!',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 8),
              Text(
                passed
                    ? 'You passed the quiz successfully'
                    : 'Review the lesson and try again',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Score card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE8F0EE)),
                ),
                child: Column(
                  children: [
                    // Circular score
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 120, height: 120,
                          child: CircularProgressIndicator(
                            value: percentage / 100,
                            strokeWidth: 10,
                            backgroundColor: AppColors.surfaceVariant,
                            valueColor: AlwaysStoppedAnimation(
                              passed ? AppColors.success : AppColors.error,
                            ),
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              quizResult?.percentage ?? '${percentage.toInt()}%',
                              style: const TextStyle(
                                fontSize: 28, fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const Text('Score',
                              style: TextStyle(fontSize: 12,
                                color: AppColors.textSecondary)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _ResultStat(
                          value: '${quizResult?.score ?? 0}',
                          label: 'Correct',
                          color: AppColors.success,
                        ),
                        Container(width: 1, height: 40, color: const Color(0xFFE8F0EE)),
                        _ResultStat(
                          value: '${(quizResult?.total ?? 0) - (quizResult?.score ?? 0)}',
                          label: 'Incorrect',
                          color: AppColors.error,
                        ),
                        Container(width: 1, height: 40, color: const Color(0xFFE8F0EE)),
                        _ResultStat(
                          value: '${quizResult?.total ?? 0}',
                          label: 'Total',
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),

              // Actions
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/courses'),
                  child: const Text('Back to Courses'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Retry Quiz'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _ResultStat({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
          style: TextStyle(
            fontSize: 22, fontWeight: FontWeight.w800, color: color,
          )),
        const SizedBox(height: 4),
        Text(label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
