// lib/core/widgets/course_card.dart
import 'package:flutter/material.dart';
import '../constants/app_theme.dart';
import '../models/models.dart';

class CourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback? onTap;

  const CourseCard({super.key, required this.course, this.onTap});

  Color get _categoryColor {
    final cat = course.category?.toLowerCase() ?? '';
    if (cat.contains('math')) return const Color(0xFF3B82F6);
    if (cat.contains('science')) return const Color(0xFF10B981);
    if (cat.contains('language') || cat.contains('english')) return const Color(0xFF8B5CF6);
    if (cat.contains('art') || cat.contains('music')) return const Color(0xFFEC4899);
    if (cat.contains('history') || cat.contains('social')) return const Color(0xFFEF4444);
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8F0EE)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header band
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: _categoryColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _categoryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          course.category ?? 'General',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _categoryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    course.title,
                    style: AppTextStyles.cardTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (course.description != null && course.description!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      course.description!,
                      style: AppTextStyles.cardSubtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.menu_book_rounded,
                        size: 14, color: AppColors.textHint),
                      const SizedBox(width: 4),
                      Text(
                        '${course.lessonCount} lessons',
                        style: AppTextStyles.cardSubtitle,
                      ),
                      const Spacer(),
                      const Icon(Icons.arrow_forward_rounded,
                        size: 16, color: AppColors.primary),
                    ],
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

class LessonTile extends StatelessWidget {
  final Lesson lesson;
  final int index;
  final VoidCallback? onTap;
  final bool isDownloaded;

  const LessonTile({
    super.key,
    required this.lesson,
    required this.index,
    this.onTap,
    this.isDownloaded = false,
  });

  Color get _typeColor {
    switch (lesson.contentType) {
      case ContentType.video: return AppColors.video;
      case ContentType.audio: return AppColors.audio;
      case ContentType.text: return AppColors.text;
    }
  }

  IconData get _typeIcon {
    switch (lesson.contentType) {
      case ContentType.video: return Icons.play_circle_filled_rounded;
      case ContentType.audio: return Icons.headphones_rounded;
      case ContentType.text: return Icons.article_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE8F0EE)),
        ),
        child: Row(
          children: [
            // Index + type
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _typeColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_typeIcon, color: _typeColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lesson.title, style: AppTextStyles.cardTitle, maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(
                        lesson.contentType.value.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: _typeColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                      if (lesson.durationLabel.isNotEmpty) ...[
                        const Text(' · ', style: TextStyle(color: AppColors.textHint)),
                        Text(lesson.durationLabel, style: AppTextStyles.cardSubtitle),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (isDownloaded)
              const Icon(Icons.download_done_rounded,
                color: AppColors.success, size: 18),
          ],
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 12),
          Text(value, style: AppTextStyles.statsValue.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.statsLabel),
        ],
      ),
    );
  }
}

class RoleBadge extends StatelessWidget {
  final String role;
  const RoleBadge({super.key, required this.role});

  Color get _color {
    switch (role) {
      case 'facilitator': return AppColors.facilitator;
      case 'admin': return AppColors.admin;
      case 'system_admin': return AppColors.systemAdmin;
      default: return AppColors.student;
    }
  }

  String get _label {
    switch (role) {
      case 'facilitator': return 'Facilitator';
      case 'admin': return 'Camp Admin';
      case 'system_admin': return 'System Admin';
      default: return 'Student';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        _label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: _color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: AppTextStyles.sectionTitle),
        const Spacer(),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action!,
              style: const TextStyle(
                fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

class LoadingShimmer extends StatelessWidget {
  final double height;
  final double? width;
  final double radius;

  const LoadingShimmer({
    super.key,
    this.height = 16,
    this.width,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: AppColors.textHint),
            ),
            const SizedBox(height: 20),
            Text(title,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(subtitle!,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
