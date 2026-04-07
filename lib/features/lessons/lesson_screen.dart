// lib/features/lessons/lesson_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_provider.dart';
import '../../core/widgets/cl_button.dart';

class LessonScreen extends StatefulWidget {
  final String lessonId;
  final String courseId;
  const LessonScreen({super.key, required this.lessonId, required this.courseId});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  Lesson? _lesson;
  bool _loading = true;
  bool _isDownloading = false;
  bool _isDownloaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = context.read<AuthProvider>().apiService;
      final lesson = await api.getLesson(widget.lessonId);
      if (mounted) setState(() { _lesson = lesson; _loading = false; });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _download() async {
    setState(() => _isDownloading = true);
    try {
      final api = context.read<AuthProvider>().apiService;
      await api.downloadLesson(widget.lessonId);
      if (mounted) {
        setState(() { _isDownloaded = true; _isDownloading = false; });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lesson downloaded for offline use'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(leading: BackButton()),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_lesson == null) {
      return Scaffold(
        appBar: AppBar(leading: BackButton()),
        body: const Center(child: Text('Lesson not found')),
      );
    }

    final lesson = _lesson!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(lesson.title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (!_isDownloaded)
            IconButton(
              icon: _isDownloading
                  ? const SizedBox(width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.download_outlined),
              onPressed: _isDownloading ? null : _download,
              tooltip: 'Download for offline',
            ),
          if (_isDownloaded)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Icon(Icons.download_done_rounded, color: AppColors.success),
            ),
        ],
      ),
      body: Column(
        children: [
          // Content type banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: _typeColor(lesson.contentType).withValues(alpha: 0.08),
            child: Row(
              children: [
                Icon(_typeIcon(lesson.contentType),
                  color: _typeColor(lesson.contentType), size: 16),
                const SizedBox(width: 6),
                Text(
                  lesson.contentType.value.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w700,
                    color: _typeColor(lesson.contentType),
                    letterSpacing: 0.5,
                  ),
                ),
                if (lesson.durationLabel.isNotEmpty) ...[
                  const Text(' · ', style: TextStyle(color: AppColors.textHint)),
                  Text(lesson.durationLabel,
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),

          // Content area
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _buildContent(lesson),
            ),
          ),

          // Quiz button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: const Border(top: BorderSide(color: Color(0xFFE8F0EE))),
            ),
            child: CLButton(
              label: 'Take Quiz',
              icon: Icons.quiz_rounded,
              fullWidth: true,
              onPressed: () => context.go(
                '/courses/${widget.courseId}/lessons/${widget.lessonId}/quiz',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(Lesson lesson) {
    switch (lesson.contentType) {
      case ContentType.text:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lesson.title,
              style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 16),
            if (lesson.contentText != null)
              Text(lesson.contentText!,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.7))
            else
              const Text('No content available for this lesson.',
                style: TextStyle(color: AppColors.textHint)),
          ],
        );

      case ContentType.video:
        return Column(
          children: [
            // Video placeholder
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (lesson.contentUrl != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Container(color: Colors.black54),
                      ),
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow_rounded,
                        color: Colors.white, size: 36),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(lesson.title, style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 12),
            if (lesson.contentUrl != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.link_rounded,
                      size: 16, color: AppColors.textHint),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(lesson.contentUrl!,
                        style: const TextStyle(
                          fontSize: 12, color: AppColors.primary,
                          decoration: TextDecoration.underline,
                        ),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );

      case ContentType.audio:
        return Column(
          children: [
            Container(
              height: 180,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.audio.withValues(alpha: 0.2), AppColors.audio.withValues(alpha: 0.05)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 72, height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.audio,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow_rounded,
                        color: Colors.white, size: 40),
                    ),
                    const SizedBox(height: 12),
                    const Text('Audio Lesson',
                      style: TextStyle(color: AppColors.audio,
                        fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(lesson.title, style: Theme.of(context).textTheme.headlineLarge),
          ],
        );
    }
  }

  Color _typeColor(ContentType type) {
    switch (type) {
      case ContentType.video: return AppColors.video;
      case ContentType.audio: return AppColors.audio;
      case ContentType.text: return AppColors.text;
    }
  }

  IconData _typeIcon(ContentType type) {
    switch (type) {
      case ContentType.video: return Icons.play_circle_outline_rounded;
      case ContentType.audio: return Icons.headphones_rounded;
      case ContentType.text: return Icons.article_rounded;
    }
  }
}
