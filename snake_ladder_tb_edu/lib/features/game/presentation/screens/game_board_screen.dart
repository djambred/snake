import 'package:flutter/material.dart';
import 'dart:async';
import '../../../../data/models/tb_question_model.dart';
import '../../../../core/themes/colors.dart';
import '../../../../core/themes/text_styles.dart';
import '../../../../core/widgets/custom_button.dart';

class TBQuestionDialog extends StatefulWidget {
  final TBQuestionModel question;
  final Function(String answer, int? optionIndex, int timeTaken) onAnswer;
  final VoidCallback? onTimeout;

  const TBQuestionDialog({
    super.key,
    required this.question,
    required this.onAnswer,
    this.onTimeout,
  });

  @override
  State<TBQuestionDialog> createState() => _TBQuestionDialogState();
}

class _TBQuestionDialogState extends State<TBQuestionDialog> {
  int? _selectedOptionIndex;
  late Timer _timer;
  late int _remainingTime;
  final DateTime _startTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _remainingTime = widget.question.timeLimit;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _remainingTime--;
          if (_remainingTime <= 0) {
            _timer.cancel();
            widget.onTimeout?.call();
            Navigator.of(context).pop();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _submitAnswer() {
    if (_selectedOptionIndex == null) return;

    final timeTaken = DateTime.now().difference(_startTime).inSeconds;
    final answer = widget.question.options[_selectedOptionIndex!];

    _timer.cancel();
    widget.onAnswer(answer, _selectedOptionIndex, timeTaken);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timer
            _buildTimer(),
            const SizedBox(height: 16),

            // Category badge
            _buildCategoryBadge(),
            const SizedBox(height: 16),

            // Question
            Text(
              widget.question.questionText,
              style: AppTextStyles.questionText,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Image if available
            if (widget.question.hasImage) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  widget.question.imageUrl!,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox.shrink();
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Options
            ...List.generate(
              widget.question.options.length,
              (index) => _buildOption(index),
            ),
            const SizedBox(height: 24),

            // Submit button
            CustomButton(
              text: 'Submit Answer',
              onPressed: _selectedOptionIndex != null ? _submitAnswer : null,
              isFullWidth: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimer() {
    final percentage = _remainingTime / widget.question.timeLimit;
    final isLowTime = _remainingTime <= 10;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isLowTime ? AppColors.error.withOpacity(0.1) : AppColors.info.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(
            Icons.timer,
            color: isLowTime ? AppColors.error : AppColors.info,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: percentage,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isLowTime ? AppColors.error : AppColors.info,
                ),
                minHeight: 8,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${_remainingTime}s',
            style: AppTextStyles.timerText.copyWith(
              color: isLowTime ? AppColors.error : AppColors.info,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBadge() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getCategoryIcon(),
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                widget.question.category.toUpperCase(),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _getDifficultyColor().withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _getDifficultyColor()),
          ),
          child: Text(
            widget.question.difficulty.toUpperCase(),
            style: AppTextStyles.caption.copyWith(
              color: _getDifficultyColor(),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOption(int index) {
    final isSelected = _selectedOptionIndex == index;
    final option = widget.question.options[index];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedOptionIndex = index;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  option,
                  style: AppTextStyles.optionText.copyWith(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textPrimary,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon() {
    switch (widget.question.category.toLowerCase()) {
      case 'symptoms':
        return Icons.medical_services;
      case 'prevention':
        return Icons.shield;
      case 'treatment':
        return Icons.medication;
      case 'transmission':
        return Icons.people;
      default:
        return Icons.help;
    }
  }

  Color _getDifficultyColor() {
    switch (widget.question.difficulty.toLowerCase()) {
      case 'easy':
        return AppColors.success;
      case 'medium':
        return AppColors.warning;
      case 'hard':
        return AppColors.error;
      default:
        return AppColors.info;
    }
  }
}

// Answer Result Dialog
class AnswerResultDialog extends StatelessWidget {
  final bool isCorrect;
  final int pointsEarned;
  final int healthChange;
  final String? explanation;
  final VoidCallback onContinue;

  const AnswerResultDialog({
    super.key,
    required this.isCorrect,
    required this.pointsEarned,
    required this.healthChange,
    this.explanation,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCorrect ? Icons.check_circle : Icons.cancel,
              color: isCorrect ? AppColors.success : AppColors.error,
              size: 80,
            ),
            const SizedBox(height: 16),
            Text(
              isCorrect ? 'Correct!' : 'Incorrect',
              style: AppTextStyles.h3.copyWith(
                color: isCorrect ? AppColors.success : AppColors.error,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStat(
                  Icons.star,
                  'Points',
                  pointsEarned > 0 ? '+$pointsEarned' : '$pointsEarned',
                  pointsEarned > 0 ? AppColors.success : AppColors.error,
                ),
                _buildStat(
                  Icons.favorite,
                  'Health',
                  healthChange > 0 ? '+$healthChange' : '$healthChange',
                  healthChange > 0 ? AppColors.success : AppColors.error,
                ),
              ],
            ),
            if (explanation != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.info,
                          color: AppColors.info,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Explanation',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.info,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      explanation!,
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            CustomButton(
              text: 'Continue',
              onPressed: onContinue,
              isFullWidth: true,
              backgroundColor: isCorrect ? AppColors.success : AppColors.error,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 4),
        Text(label, style: AppTextStyles.caption),
        Text(
          value,
          style: AppTextStyles.h4.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}