// lib/features/courses/courses_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_provider.dart';
import '../../core/widgets/course_card.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  List<Course> _courses = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 1;
  String _search = '';
  String? _selectedCategory;

  final List<String> _categories = [
    'All', 'Math', 'Science', 'English', 'History', 'Art', 'Technology',
  ];

  @override
  void initState() {
    super.initState();
    _load();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load({bool refresh = false}) async {
    if (refresh) {
      setState(() { _loading = true; _page = 1; _courses = []; _hasMore = true; });
    }
    try {
      final api = context.read<AuthProvider>().apiService;
      final result = await api.getCourses(
        page: _page,
        search: _search.isEmpty ? null : _search,
        category: _selectedCategory == 'All' || _selectedCategory == null
            ? null : _selectedCategory,
      );
      if (mounted) {
        setState(() {
          _courses = refresh ? result.results : [..._courses, ...result.results];
          _hasMore = result.hasMore;
          _loading = false;
          _loadingMore = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _loading = false; _loadingMore = false; });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() { _loadingMore = true; _page++; });
    await _load();
  }

  void _onSearch(String value) {
    setState(() { _search = value; _page = 1; });
    _load(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () => _load(refresh: true),
        color: AppColors.primary,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverAppBar(
              floating: true,
              backgroundColor: AppColors.background,
              elevation: 0,
              titleSpacing: 20,
              expandedHeight: 130,
              flexibleSpace: FlexibleSpaceBar(
                background: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hello, ${user?.displayName.split(' ').first ?? 'Learner'} 👋',
                                  style: Theme.of(context).textTheme.headlineLarge,
                                ),
                                Text('What will you learn today?',
                                  style: Theme.of(context).textTheme.bodyMedium),
                              ],
                            ),
                          ),
                          if (user?.isFacilitator == true)
                            IconButton(
                              onPressed: () => _showCreateCourse(context),
                              icon: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.add, color: Colors.white, size: 18),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  children: [
                    // Search bar
                    TextField(
                      controller: _searchController,
                      onChanged: _onSearch,
                      decoration: InputDecoration(
                        hintText: 'Search courses...',
                        prefixIcon: const Icon(Icons.search_rounded,
                          color: AppColors.textHint, size: 20),
                        suffixIcon: _search.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  _onSearch('');
                                })
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Category chips
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final cat = _categories[i];
                          final selected = _selectedCategory == cat ||
                              (cat == 'All' && _selectedCategory == null);
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedCategory = cat == 'All' ? null : cat;
                                _page = 1;
                              });
                              _load(refresh: true);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : const Color(0xFFDDE8E5),
                                ),
                              ),
                              child: Text(
                                cat,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            if (_loading)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const _CourseCardSkeleton(),
                    childCount: 6,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    childAspectRatio: 2.2,
                    mainAxisSpacing: 12,
                  ),
                ),
              )
            else if (_courses.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.school_outlined,
                  title: 'No courses yet',
                  subtitle: _search.isNotEmpty
                      ? 'Try a different search term'
                      : 'Courses will appear here once added',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      if (i == _courses.length) {
                        return _loadingMore
                            ? const Padding(
                                padding: EdgeInsets.all(20),
                                child: Center(
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            : const SizedBox(height: 80);
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: CourseCard(
                          course: _courses[i],
                          onTap: () => context.go('/courses/${_courses[i].id}'),
                        ),
                      );
                    },
                    childCount: _courses.length + 1,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showCreateCourse(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final catCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24,
          MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36, height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text('Create Course', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 20),
            TextField(controller: titleCtrl,
              decoration: const InputDecoration(hintText: 'Course title')),
            const SizedBox(height: 12),
            TextField(controller: descCtrl, maxLines: 3,
              decoration: const InputDecoration(hintText: 'Description')),
            const SizedBox(height: 12),
            TextField(controller: catCtrl,
              decoration: const InputDecoration(hintText: 'Category (e.g. Math)')),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final api = context.read<AuthProvider>().apiService;
                  await api.createCourse({
                    'title': titleCtrl.text,
                    'description': descCtrl.text,
                    'category': catCtrl.text,
                  });
                  if (context.mounted) Navigator.pop(context);
                  _load(refresh: true);
                },
                child: const Text('Create'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseCardSkeleton extends StatelessWidget {
  const _CourseCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8F0EE)),
      ),
      child: Column(
        children: [
          Container(height: 6,
            decoration: const BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
            )),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const LoadingShimmer(height: 12, width: 60),
                const SizedBox(height: 12),
                const LoadingShimmer(height: 16, width: double.infinity),
                const SizedBox(height: 8),
                const LoadingShimmer(height: 12, width: 200),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
