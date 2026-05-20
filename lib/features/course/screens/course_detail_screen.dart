import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/common/loading_state.dart';
import '../../../shared/widgets/common/empty_state.dart';
import '../providers/course_provider.dart';
import '../providers/course_search_provider.dart';
import '../providers/review_provider.dart';
import '../providers/bookmark_provider.dart';
import '../models/lesson_model.dart';
import '../models/review_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CourseDetailScreen extends ConsumerStatefulWidget {
  final String courseId;

  const CourseDetailScreen({super.key, required this.courseId});

  @override
  ConsumerState<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends ConsumerState<CourseDetailScreen> {
  bool _isEnrolling = false;

  @override
  Widget build(BuildContext context) {
    final courseAsync = ref.watch(courseByIdProvider(widget.courseId));
    final isEnrolledAsync = ref.watch(isEnrolledProvider(widget.courseId));
    final averageRatingAsync = ref.watch(courseAverageRatingProvider(widget.courseId));
    final reviewsAsync = ref.watch(courseReviewsProvider(widget.courseId));
    final userReviewAsync = ref.watch(userReviewProvider(widget.courseId));

    return Scaffold(
      body: courseAsync.when(
        data: (course) => course == null
            ? const EmptyState(title: 'Không tìm thấy khóa học')
            : CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 200,
                    pinned: true,
                    flexibleSpace: FlexibleSpaceBar(
                      background: Image.network(
                        course.imageUrl.isNotEmpty ? course.imageUrl : 'https://via.placeholder.com/400x200',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          child: const Icon(Icons.menu_book, size: 80, color: Colors.white),
                        ),
                      ),
                    ),
                    actions: [
                      _BookmarkButton(courseId: widget.courseId),
                    ],
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title & category
                          Text(course.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              CircleAvatar(radius: 16, backgroundColor: AppColors.primary, child: Text(course.instructorName[0], style: const TextStyle(color: Colors.white, fontSize: 14))),
                              const SizedBox(width: 8),
                              Text(course.instructorName, style: TextStyle(color: AppColors.textSecondary)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                                child: Text(course.category, style: const TextStyle(color: AppColors.primary, fontSize: 12)),
                              ),
                              if (course.isPremium) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: AppColors.xpGold.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.workspace_premium, size: 14, color: AppColors.xpGold),
                                      SizedBox(width: 4),
                                      Text('Pro', style: TextStyle(color: AppColors.xpGold, fontSize: 12, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Stats row
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.divider),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _StatItem(icon: Icons.book, label: '${course.totalLessons}', sub: 'bài học'),
                                _StatItem(icon: Icons.star, label: '+${course.xpReward}', sub: 'XP'),
                                _StatItem(
                                  icon: Icons.star_rate,
                                  label: averageRatingAsync.when(
                                    data: (r) => r > 0 ? r.toStringAsFixed(1) : 'Chưa có',
                                    loading: () => '...',
                                    error: (_, __) => 'Chưa có',
                                  ),
                                  sub: 'đánh giá',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Enrollment status
                          isEnrolledAsync.when(
                            data: (isEnrolled) => Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isEnrolled ? AppColors.success.withValues(alpha: 0.1) : AppColors.primary.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(isEnrolled ? Icons.check_circle : Icons.school, color: isEnrolled ? AppColors.success : AppColors.primary),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      isEnrolled ? 'Bạn đã đăng ký khóa học này' : 'Chưa đăng ký khóa học này',
                                      style: TextStyle(color: isEnrolled ? AppColors.success : AppColors.textSecondary, fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            loading: () => const SizedBox.shrink(),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                          const SizedBox(height: 24),

                          // Description
                          Text('Mô tả', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(course.description, style: TextStyle(color: AppColors.textSecondary, height: 1.5)),
                          const SizedBox(height: 24),

                          // Reviews section
                          _buildReviewsSection(context, ref, reviewsAsync, userReviewAsync),
                          const SizedBox(height: 24),

                          // Lessons
                          Text('Nội dung khóa học', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          _LessonList(courseId: widget.courseId),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
        loading: () => const LoadingState(),
        error: (e, _) => EmptyState(title: 'Lỗi: $e'),
      ),
      bottomNavigationBar: courseAsync.whenOrNull(
        data: (course) => course != null
            ? Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: isEnrolledAsync.when(
                          data: (isEnrolled) => AppButton(
                            text: isEnrolled ? 'Tiếp tục học' : 'Đăng ký khóa học',
                            onPressed: _isEnrolling
                                ? null
                                : () async {
                                    if (!isEnrolled) {
                                      setState(() => _isEnrolling = true);
                                      await ref.read(enrollmentNotifierProvider.notifier).enrollInCourse(widget.courseId);
                                      if (mounted) setState(() => _isEnrolling = false);
                                    } else {
                                      context.push('/lesson/${widget.courseId}/first');
                                    }
                                  },
                            isLoading: _isEnrolling,
                            isFullWidth: true,
                            size: AppButtonSize.large,
                          ),
                          loading: () => AppButton(text: '...', onPressed: null, isFullWidth: true, size: AppButtonSize.large),
                          error: (_, __) => AppButton(
                            text: 'Đăng ký',
                            onPressed: () => context.push('/lesson/${widget.courseId}/first'),
                            isFullWidth: true,
                            size: AppButtonSize.large,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.divider),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.bookmark_border),
                          onPressed: () async {
                            final bookmarked = await ref.read(bookmarkNotifierProvider.notifier).toggleBookmark('course_${widget.courseId}');
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(bookmarked ? 'Đã lưu khóa học' : 'Đã bỏ lưu'), backgroundColor: AppColors.primary),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildReviewsSection(BuildContext context, WidgetRef ref, AsyncValue<List<ReviewModel>> reviewsAsync, AsyncValue<ReviewModel?> userReviewAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Đánh giá', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            userReviewAsync.when(
              data: (review) => TextButton.icon(
                onPressed: () => _showReviewDialog(context, ref, review),
                icon: Icon(review != null ? Icons.edit : Icons.add, size: 18),
                label: Text(review != null ? 'Sửa đánh giá' : 'Viết đánh giá'),
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
        const SizedBox(height: 8),
        reviewsAsync.when(
          data: (reviews) {
            if (reviews.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.rate_review, size: 40, color: AppColors.textSecondary.withValues(alpha: 0.5)),
                      const SizedBox(height: 8),
                      Text('Chưa có đánh giá nào', style: TextStyle(color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text('Hãy là người đầu tiên đánh giá!', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              );
            }
            return Column(
              children: reviews.take(3).map((review) => _ReviewCard(review: review)).toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Lỗi: $e'),
        ),
      ],
    );
  }

  void _showReviewDialog(BuildContext context, WidgetRef ref, ReviewModel? existingReview) {
    int rating = existingReview?.rating ?? 5;
    final commentController = TextEditingController(text: existingReview?.comment ?? '');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Đánh giá khóa học'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Bạn cảm thấy khóa học này thế nào?'),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) => IconButton(
                    icon: Icon(i < rating ? Icons.star : Icons.star_border, color: AppColors.xpGold, size: 36),
                    onPressed: () => setDialogState(() => rating = i + 1),
                  )),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: commentController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Viết nhận xét của bạn (tùy chọn)...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () async {
                await ref.read(reviewNotifierProvider.notifier).submitReview(widget.courseId, rating, commentController.text.trim().isEmpty ? null : commentController.text.trim());
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cảm ơn bạn đã đánh giá!'), backgroundColor: AppColors.success));
                }
              },
              child: const Text('Gửi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookmarkButton extends ConsumerWidget {
  final String courseId;
  const _BookmarkButton({required this.courseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBookmarkedAsync = ref.watch(isBookmarkedProvider('course_$courseId'));
    return isBookmarkedAsync.when(
      data: (isBookmarked) => IconButton(
        icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border),
        onPressed: () async {
          await ref.read(bookmarkNotifierProvider.notifier).toggleBookmark('course_$courseId');
        },
      ),
      loading: () => const SizedBox(width: 48),
      error: (_, __) => const SizedBox(width: 48),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;

  const _StatItem({required this.icon, required this.label, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(sub, style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(radius: 16, backgroundColor: AppColors.primary, child: Text(review.oderId[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12))),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Người dùng', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(_formatDate(review.createdAt), style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  ],
                ),
              ),
              Row(
                children: List.generate(5, (i) => Icon(i < review.rating ? Icons.star : Icons.star_border, color: AppColors.xpGold, size: 14)),
              ),
            ],
          ),
          if (review.comment != null && review.comment!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(review.comment!, style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4)),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

class _LessonList extends StatelessWidget {
  final String courseId;
  const _LessonList({required this.courseId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('lessons')
          .where('courseId', isEqualTo: courseId)
          .orderBy('order')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const EmptyState(title: 'Chưa có bài học', subtitle: 'Bài học đang được cập nhật');
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            final lesson = Lesson.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
            return _LessonTile(lesson: lesson, courseId: courseId);
          },
        );
      },
    );
  }
}

class _LessonTile extends StatelessWidget {
  final Lesson lesson;
  final String courseId;
  const _LessonTile({required this.lesson, required this.courseId});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: lesson.isCompleted ? AppColors.success.withValues(alpha: 0.1) : AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(child: lesson.isCompleted ? const Icon(Icons.check, color: AppColors.success) : Text(lesson.typeIcon, style: const TextStyle(fontSize: 18))),
        ),
        title: Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text('${lesson.durationMinutes} phút • +${lesson.xpReward} XP', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        trailing: lesson.hasQuiz
            ? Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)), child: const Text('Quiz', style: TextStyle(color: AppColors.warning, fontSize: 10, fontWeight: FontWeight.bold)))
            : null,
        onTap: () => context.push('/lesson/$courseId/${lesson.id}'),
      ),
    );
  }
}
