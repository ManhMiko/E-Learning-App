import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/note_model.dart';
import '../../auth/providers/auth_provider.dart';

final notesProvider = StreamProvider.family<List<NoteModel>, String>((ref, lessonId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return FirebaseFirestore.instance
      .collection('user_notes')
      .doc(user.id)
      .collection('notes')
      .where('lessonId', isEqualTo: lessonId)
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((doc) => NoteModel.fromFirestore(doc.id, doc.data())).toList());
});

final allNotesProvider = StreamProvider<List<NoteModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return FirebaseFirestore.instance
      .collection('user_notes')
      .doc(user.id)
      .collection('notes')
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((doc) => NoteModel.fromFirestore(doc.id, doc.data())).toList());
});

class NotesNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  NotesNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<void> saveNote(String lessonId, String content) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) throw Exception('Not logged in');
      final now = DateTime.now();
      final docRef = FirebaseFirestore.instance
          .collection('user_notes')
          .doc(user.id)
          .collection('notes')
          .doc();
      final note = NoteModel(
        id: docRef.id,
        oderId: user.id,
        lessonId: lessonId,
        content: content,
        createdAt: now,
        updatedAt: now,
      );
      await docRef.set(note.toFirestore());
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateNote(String noteId, String content) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) throw Exception('Not logged in');
      await FirebaseFirestore.instance
          .collection('user_notes')
          .doc(user.id)
          .collection('notes')
          .doc(noteId)
          .update({
        'content': content,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteNote(String noteId) async {
    state = const AsyncValue.loading();
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) throw Exception('Not logged in');
      await FirebaseFirestore.instance
          .collection('user_notes')
          .doc(user.id)
          .collection('notes')
          .doc(noteId)
          .delete();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final notesNotifierProvider = StateNotifierProvider<NotesNotifier, AsyncValue<void>>((ref) {
  return NotesNotifier(ref);
});
