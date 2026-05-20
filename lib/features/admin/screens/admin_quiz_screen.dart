import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/common/empty_state.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminQuizScreen extends ConsumerWidget {
  const AdminQuizScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý Quiz')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddQuizDialog(context),
        backgroundColor: AppColors.warning,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('quizzes').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const EmptyState(title: 'Chưa có quiz nào');
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final questions = doc['questions'] as List? ?? [];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.warning.withValues(alpha: 0.1),
                    child: const Icon(Icons.quiz, color: AppColors.warning),
                  ),
                  title: Text(doc['title'] ?? 'Quiz', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${questions.length} câu hỏi', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () {}),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showAddQuizDialog(BuildContext context) {
    final titleController = TextEditingController();
    final lessonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm Quiz mới'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Tiêu đề quiz')),
              const SizedBox(height: 12),
              TextField(controller: lessonController, decoration: const InputDecoration(labelText: 'Lesson ID')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('quizzes').add({
                'title': titleController.text,
                'lessonId': lessonController.text,
                'questions': [],
                'passingScore': 70,
                'xpReward': 30,
                'createdAt': DateTime.now().toIso8601String(),
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }
}
