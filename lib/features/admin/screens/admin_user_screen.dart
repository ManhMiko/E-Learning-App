import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/common/loading_state.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminUserScreen extends ConsumerWidget {
  const AdminUserScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý Người dùng')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingState();
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('Chưa có người dùng'));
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
                    backgroundColor: AppColors.success.withValues(alpha: 0.1),
                    backgroundImage: doc['photoUrl'] != null ? NetworkImage(doc['photoUrl']) : null,
                    child: doc['photoUrl'] == null ? Text((doc['displayName'] ?? 'U')[0].toUpperCase(), style: const TextStyle(color: AppColors.success)) : null,
                  ),
                  title: Text(doc['displayName'] ?? 'User', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doc['email'] ?? '', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      Text('XP: ${doc['xp'] ?? 0} • Level: ${doc['level'] ?? 1}', style: TextStyle(color: AppColors.xpGold, fontSize: 11)),
                    ],
                  ),
                  trailing: doc['isAdmin'] == true
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                          child: const Text('Admin', style: TextStyle(fontSize: 10, color: AppColors.primary)),
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
