import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/common/empty_state.dart';
import '../../../shared/widgets/common/loading_state.dart';
import '../providers/bookmark_provider.dart';
import '../../course/models/lesson_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarksAsync = ref.watch(bookmarksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đã lưu'),
      ),
      body: bookmarksAsync.when(
        data: (bookmarks) {
          if (bookmarks.isEmpty) {
            return const EmptyState(
              title: 'Chưa có bài học nào được lưu',
              subtitle: 'Nhấn icon bookmark trong bài học để lưu lại',
              icon: Icons.bookmark_outline,
            );
          }
          return FutureBuilder(
            future: Future.wait(bookmarks.map((b) async {
              final lessonDoc = await FirebaseFirestore.instance.collection('lessons').doc(b.lessonId).get();
              final courseDoc = lessonDoc.exists && lessonDoc.data()?['courseId'] != null
                  ? await FirebaseFirestore.instance.collection('courses').doc(lessonDoc.data()!['courseId']).get()
                  : null;
              Lesson? lesson;
              String? courseTitle;
              if (lessonDoc.exists) {
                lesson = Lesson.fromFirestore(lessonDoc.id, lessonDoc.data()!);
              }
              if (courseDoc != null && courseDoc.exists) {
                courseTitle = courseDoc.data()!['title'] as String?;
              }
              return _BookmarkItem(
                lesson: lesson,
                courseTitle: courseTitle ?? 'Khóa học',
                createdAt: b.createdAt,
                onTap: () {
                  if (lesson != null && lessonDoc.exists && lessonDoc.data()!['courseId'] != null) {
                    context.push('/lesson/${lessonDoc.data()!['courseId']}/${b.lessonId}');
                  }
                },
                onDelete: () async {
                  await ref.read(bookmarkNotifierProvider.notifier).toggleBookmark(b.lessonId);
                },
              );
            })),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const LoadingState();
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: snapshot.data!.length,
                itemBuilder: (_, index) => snapshot.data![index],
              );
            },
          );
        },
        loading: () => const LoadingState(),
        error: (e, _) => Center(child: Text('Lỗi: $e')),
      ),
    );
  }
}

class _BookmarkItem extends StatelessWidget {
  final Lesson? lesson;
  final String courseTitle;
  final DateTime createdAt;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _BookmarkItem({
    required this.lesson,
    required this.courseTitle,
    required this.createdAt,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(lesson?.id ?? createdAt.toString()),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getLessonIcon(),
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson?.title ?? 'Bài học',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.school, size: 12, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            courseTitle,
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Lưu lúc ${_formatTime(createdAt)}',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.bookmark, color: AppColors.primary),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getLessonIcon() {
    if (lesson == null) return Icons.menu_book;
    switch (lesson!.type) {
      case LessonType.video: return Icons.play_circle_outline;
      case LessonType.pdf: return Icons.picture_as_pdf;
      case LessonType.text: return Icons.article;
      case LessonType.quiz: return Icons.quiz;
    }
  }

  String _formatTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} lúc ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
