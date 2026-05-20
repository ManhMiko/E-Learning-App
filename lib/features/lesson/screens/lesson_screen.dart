import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/common/loading_state.dart';
import '../../course/models/lesson_model.dart';
import '../../course/providers/bookmark_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/note_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LessonScreen extends ConsumerStatefulWidget {
  final String courseId;
  final String lessonId;

  const LessonScreen({super.key, required this.courseId, required this.lessonId});

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  Lesson? _lesson;
  bool _isLoading = true;
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    _loadLesson();
  }

  Future<void> _loadLesson() async {
    if (widget.lessonId == 'first') {
      final snapshot = await FirebaseFirestore.instance
          .collection('lessons')
          .where('courseId', isEqualTo: widget.courseId)
          .orderBy('order')
          .limit(1)
          .get();
      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        setState(() {
          _lesson = Lesson.fromFirestore(doc.id, doc.data());
          _isLoading = false;
        });
        _initVideo();
      }
    } else {
      final doc = await FirebaseFirestore.instance.collection('lessons').doc(widget.lessonId).get();
      if (doc.exists) {
        setState(() {
          _lesson = Lesson.fromFirestore(doc.id, doc.data()!);
          _isLoading = false;
        });
        _initVideo();
      }
    }
  }

  Future<void> _initVideo() async {
    if (_lesson?.type == LessonType.video && _lesson!.contentUrl.isNotEmpty) {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(_lesson!.contentUrl));
      await _videoController!.initialize();
      setState(() => _isVideoInitialized = true);
    }
  }

  Future<void> _markComplete() async {
    if (_lesson == null) return;
    final user = ref.read(currentUserProvider);
    final userId = user?.id ?? 'unknown_user';
    await FirebaseFirestore.instance
        .collection('user_progress')
        .doc(userId)
        .collection('completed_lessons')
        .doc(_lesson!.id)
        .set({
          'completedAt': DateTime.now(),
          'courseId': widget.courseId,
        });

    await ref.read(authStateProvider.notifier).addCompletedLesson(_lesson!.id);
    await ref.read(authStateProvider.notifier).updateUserXP(_lesson!.xpReward);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('+${_lesson!.xpReward} XP'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _showNoteDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ghi chú'),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(hintText: 'Nhập ghi chú của bạn...', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref.read(notesNotifierProvider.notifier).saveNote(_lesson!.id, controller.text.trim());
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã lưu ghi chú'), backgroundColor: AppColors.success),
                );
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: LoadingState());
    if (_lesson == null) return Scaffold(appBar: AppBar(), body: const Center(child: Text('Không tìm thấy bài học')));

    return Scaffold(
      appBar: AppBar(
        title: Text(_lesson!.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.note_add_outlined),
            onPressed: () => _showNoteDialog(context),
            tooltip: 'Ghi chú',
          ),
          _BookmarkLessonButton(lessonId: _lesson!.id),
          if (_lesson!.hasQuiz)
            TextButton.icon(
              onPressed: () => context.push('/quiz/${_lesson!.id}'),
              icon: const Icon(Icons.quiz),
              label: const Text('Quiz'),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildContent(),
                  const SizedBox(height: 24),
                  Text(_lesson!.description, style: TextStyle(color: AppColors.textSecondary, height: 1.5)),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, color: AppColors.xpGold),
                        const SizedBox(width: 8),
                        Text('+${_lesson!.xpReward} XP khi hoàn thành', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
            ),
            child: SafeArea(
              child: AppButton(
                text: 'Hoàn thành bài học',
                onPressed: () {
                  _markComplete();
                  context.pop();
                },
                isFullWidth: true,
                size: AppButtonSize.large,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (_lesson!.type) {
      case LessonType.video:
        return _buildVideoPlayer();
      case LessonType.pdf:
        return _buildPdfViewer();
      case LessonType.text:
        return _buildTextContent();
      case LessonType.quiz:
        return _buildQuizPreview();
    }
  }

  Widget _buildVideoPlayer() {
    if (!_isVideoInitialized || _videoController == null) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      children: [
        AspectRatio(
          aspectRatio: _videoController!.value.aspectRatio,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: VideoPlayer(_videoController!),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(_videoController!.value.isPlaying ? Icons.pause : Icons.play_arrow),
              onPressed: () => setState(() => _videoController!.value.isPlaying ? _videoController!.pause() : _videoController!.play()),
            ),
            Text('${_videoController!.value.position.inMinutes}:${(_videoController!.value.position.inSeconds % 60).toString().padLeft(2, '0')} / ${_videoController!.value.duration.inMinutes}:${(_videoController!.value.duration.inSeconds % 60).toString().padLeft(2, '0')}'),
          ],
        ),
      ],
    );
  }

  Widget _buildPdfViewer() {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.picture_as_pdf, size: 80, color: AppColors.primary),
            const SizedBox(height: 16),
            Text('PDF Viewer', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Nhấn để mở tài liệu', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildTextContent() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Text(
        _lesson!.contentUrl.isNotEmpty ? _lesson!.contentUrl : 'Nội dung bài học đang được cập nhật...',
        style: const TextStyle(height: 1.8),
      ),
    );
  }

  Widget _buildQuizPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.quiz, size: 48, color: AppColors.warning),
          const SizedBox(height: 12),
          const Text('Bài Quiz', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 8),
          Text('Làm quiz để kiểm tra kiến thức', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          AppButton(
            text: 'Bắt đầu Quiz',
            onPressed: () => context.push('/quiz/${_lesson!.id}'),
            variant: AppButtonVariant.outline,
          ),
        ],
      ),
    );
  }
}

class _BookmarkLessonButton extends ConsumerWidget {
  final String lessonId;
  const _BookmarkLessonButton({required this.lessonId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBookmarkedAsync = ref.watch(isBookmarkedProvider(lessonId));
    return isBookmarkedAsync.when(
      data: (isBookmarked) => IconButton(
        icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border),
        onPressed: () async {
          final bookmarked = await ref.read(bookmarkNotifierProvider.notifier).toggleBookmark(lessonId);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(bookmarked ? 'Đã lưu bài học' : 'Đã bỏ lưu'), backgroundColor: AppColors.primary),
            );
          }
        },
        tooltip: 'Bookmark',
      ),
      loading: () => const SizedBox(width: 48),
      error: (_, __) => const SizedBox(width: 48),
    );
  }
}
