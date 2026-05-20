import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/common/empty_state.dart';
import '../../../shared/widgets/common/loading_state.dart';
import '../providers/course_search_provider.dart';
import '../providers/course_provider.dart';
import '../models/course_model.dart';

class CourseListScreen extends ConsumerStatefulWidget {
  const CourseListScreen({super.key});

  @override
  ConsumerState<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends ConsumerState<CourseListScreen> {
  final _searchController = TextEditingController();
  bool _showFilters = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredCourses = ref.watch(filteredCoursesProvider);
    final categories = ref.watch(availableCategoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final selectedPrice = ref.watch(priceFilterProvider);
    final selectedSort = ref.watch(sortByProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Khóa học'),
        actions: [
          IconButton(
            icon: Icon(_showFilters ? Icons.filter_list_off : Icons.filter_list),
            onPressed: () => setState(() => _showFilters = !_showFilters),
            tooltip: 'Bộ lọc',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Tìm kiếm khóa học...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(searchQueryProvider.notifier).state = '';
                        },
                      )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (value) => ref.read(searchQueryProvider.notifier).state = value,
            ),
          ),

          // Filters panel
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: _showFilters ? null : 0,
            child: _showFilters
                ? Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Categories
                        const Text('Danh mục', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _FilterChip(
                              label: 'Tất cả',
                              isSelected: selectedCategory == null,
                              onTap: () => ref.read(selectedCategoryProvider.notifier).state = null,
                            ),
                            ...categories.map((cat) => _FilterChip(
                                  label: cat,
                                  isSelected: selectedCategory == cat,
                                  onTap: () => ref.read(selectedCategoryProvider.notifier).state = cat,
                                )),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Price filter
                        const Text('Giá', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            _FilterChip(label: 'Tất cả', isSelected: selectedPrice == null,
                                onTap: () => ref.read(priceFilterProvider.notifier).state = null),
                            _FilterChip(label: 'Miễn phí', isSelected: selectedPrice == 'free',
                                onTap: () => ref.read(priceFilterProvider.notifier).state = 'free'),
                            _FilterChip(label: 'Trả phí', isSelected: selectedPrice == 'premium',
                                onTap: () => ref.read(priceFilterProvider.notifier).state = 'premium'),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Sort
                        const Text('Sắp xếp', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            _FilterChip(label: 'Phổ biến', isSelected: selectedSort == 'popular',
                                onTap: () => ref.read(sortByProvider.notifier).state = 'popular'),
                            _FilterChip(label: 'Mới nhất', isSelected: selectedSort == 'newest',
                                onTap: () => ref.read(sortByProvider.notifier).state = 'newest'),
                            _FilterChip(label: 'Nhiều XP', isSelected: selectedSort == 'xp',
                                onTap: () => ref.read(sortByProvider.notifier).state = 'xp'),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          // Active filters summary
          if (selectedCategory != null || selectedPrice != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.filter_alt, size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      [
                        if (selectedCategory != null) selectedCategory,
                        if (selectedPrice == 'free') 'Miễn phí',
                        if (selectedPrice == 'premium') 'Trả phí',
                      ].join(' • '),
                      style: TextStyle(color: AppColors.primary, fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      ref.read(selectedCategoryProvider.notifier).state = null;
                      ref.read(priceFilterProvider.notifier).state = null;
                    },
                    child: const Text('Xóa lọc', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),

          // Course list
          Expanded(
            child: filteredCourses.when(
              data: (courses) {
                if (courses.isEmpty) {
                  return EmptyState(
                    title: 'Không tìm thấy khóa học',
                    subtitle: 'Thử thay đổi từ khóa tìm kiếm hoặc bộ lọc',
                    icon: Icons.search_off,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(coursesProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: courses.length,
                    itemBuilder: (context, index) => _CourseListTile(course: courses[index]),
                  ),
                );
              },
              loading: () => const LoadingState(),
              error: (e, _) => Center(child: Text('Lỗi: $e')),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.primary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _CourseListTile extends ConsumerWidget {
  final Course course;

  const _CourseListTile({required this.course});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => context.push('/course/${course.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
              child: Image.network(
                course.imageUrl.isNotEmpty ? course.imageUrl : 'https://via.placeholder.com/100',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 100,
                  height: 100,
                  color: AppColors.primary.withValues(alpha: 0.1),
                  child: const Icon(Icons.menu_book, color: AppColors.primary),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(course.title, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                        ),
                        if (course.isPremium)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.xpGold.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.workspace_premium, size: 12, color: AppColors.xpGold),
                                SizedBox(width: 2),
                                Text('Pro', style: TextStyle(fontSize: 10, color: AppColors.xpGold, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(course.instructorName, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                          child: Text(course.category, style: const TextStyle(fontSize: 10, color: AppColors.primary)),
                        ),
                        const SizedBox(width: 8),
                        Text('${course.totalLessons} bài', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        const Spacer(),
                        const Icon(Icons.star, size: 12, color: AppColors.xpGold),
                        const SizedBox(width: 2),
                        Text('+${course.xpReward} XP', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.xpGold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
