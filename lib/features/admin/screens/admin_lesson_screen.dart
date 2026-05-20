import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/common/empty_state.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminLessonScreen extends ConsumerWidget {
  const AdminLessonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý Bài học')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddLessonDialog(context),
        backgroundColor: AppColors.secondary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('lessons').orderBy('order').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const EmptyState(title: 'Chưa có bài học nào');
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.secondary.withValues(alpha: 0.1),
                    child: Text('${index + 1}', style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(doc['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Khóa: ${doc['courseId']}', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () {}),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showAddLessonDialog(BuildContext context) {
    final titleController = TextEditingController();
    final courseController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm bài học mới'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Tiêu đề')),
              const SizedBox(height: 12),
              TextField(controller: courseController, decoration: const InputDecoration(labelText: 'Course ID')),
              const SizedBox(height: 12),
              TextField(controller: descController, decoration: const InputDecoration(labelText: 'Mô tả'), maxLines: 2),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              final snapshot = await FirebaseFirestore.instance.collection('lessons').where('courseId', isEqualTo: courseController.text).get();
              await FirebaseFirestore.instance.collection('lessons').add({
                'title': titleController.text,
                'courseId': courseController.text,
                'description': descController.text,
                'contentUrl': '',
                'type': 'text',
                'order': snapshot.size + 1,
                'xpReward': 20,
                'durationMinutes': 10,
                'hasQuiz': false,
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
