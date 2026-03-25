// lib/features/courses/course_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_provider.dart';
import '../../core/widgets/cl_button.dart';
import '../../core/widgets/course_card.dart';

class CourseDetailScreen extends StatefulWidget {
  final String courseId;
  const CourseDetailScreen({super.key, required this.courseId});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  CourseDetail? _course;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = context.read<AuthProvider>().apiService;
      final course = await api.getCourse(widget.courseId);
      if (mounted) setState(() { _course = course; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = 'Failed to load course'; _loading = false; });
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

    if (_error != null || _course == null) {
      return Scaffold(
        appBar: AppBar(leading: BackButton()),
        body: Center(child: Text(_error ?? 'Course not found')),
      );
    }

    final course = _course!;
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_rounded, size: 18,
                  color: AppColors.textPrimary),
              ),
              onPressed: () => context.pop(),
            ),
            actions: [
              if (user?.isFacilitator == true)
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add_rounded, size: 18,
                      color: AppColors.textPrimary),
                  ),
                  onPressed: () => _showAddLesson(context),
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryDark, AppColors.primary],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (course.category != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(course.category!,
                              style: const TextStyle(color: Colors.white,
                                fontSize: 11, fontWeight: FontWeight.w600)),
                          ),
                        const SizedBox(height: 8),
                        Text(course.title,
                          style: const TextStyle(color: Colors.white,
                            fontSize: 22, fontWeight: FontWeight.w700,
                            letterSpacing: -0.3)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.menu_book_rounded,
                              color: Colors.white70, size: 14),
                            const SizedBox(width: 4),
                            Text('${course.lessonCount} lessons',
                              style: const TextStyle(color: Colors.white70,
                                fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (course.description != null && course.description!.isNotEmpty) ...[
                    Text('About', style: AppTextStyles.sectionTitle),
                    const SizedBox(height: 10),
                    Text(course.description!,
                      style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 24),
                  ],
                  SectionHeader(
                    title: 'Lessons',
                    action: '${course.lessons.length}',
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          if (course.lessons.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.book_outlined,
                title: 'No lessons yet',
                subtitle: user?.isFacilitator == true
                    ? 'Tap + to add the first lesson'
                    : 'Lessons will appear here',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    if (i == course.lessons.length) {
                      return const SizedBox(height: 80);
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LessonTile(
                        lesson: course.lessons[i],
                        index: i + 1,
                        onTap: () => context.go(
                          '/courses/${widget.courseId}/lessons/${course.lessons[i].id}',
                        ),
                      ),
                    );
                  },
                  childCount: course.lessons.length + 1,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showAddLesson(BuildContext context) {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    ContentType selectedType = ContentType.text;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24,
            MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add Lesson', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 20),
              TextField(controller: titleCtrl,
                decoration: const InputDecoration(hintText: 'Lesson title')),
              const SizedBox(height: 12),
              // Content type
              Row(
                children: ContentType.values.map((type) {
                  final sel = selectedType == type;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setModalState(() => selectedType = type),
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.primary : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(type.value,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: sel ? Colors.white : AppColors.textSecondary,
                          )),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(controller: contentCtrl, maxLines: 4,
                decoration: InputDecoration(
                  hintText: selectedType == ContentType.text
                      ? 'Lesson content...'
                      : 'Content URL (http://...)',
                )),
              const SizedBox(height: 20),
              CLButton(
                label: 'Add Lesson',
                fullWidth: true,
                onPressed: () async {
                  final api = context.read<AuthProvider>().apiService;
                  await api.createLesson(widget.courseId, {
                    'title': titleCtrl.text,
                    'content_type': selectedType.value,
                    if (selectedType == ContentType.text)
                      'content_text': contentCtrl.text
                    else
                      'content_url': contentCtrl.text,
                    'order': _course!.lessons.length + 1,
                  });
                  if (context.mounted) Navigator.pop(context);
                  _load();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
