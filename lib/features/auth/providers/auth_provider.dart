import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../../../services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final UserModel? user;
  final AuthStatus status;
  final String? errorMessage;

  const AuthState({this.user, this.status = AuthStatus.initial, this.errorMessage});

  AuthState copyWith({UserModel? user, AuthStatus? status, String? errorMessage}) {
    return AuthState(
      user: user ?? this.user,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AuthState()) {
    _authService.authStateChanges.listen((firebaseUser) async {
      if (firebaseUser != null) {
        final userModel = await _loadUser(firebaseUser);
        state = state.copyWith(user: userModel, status: AuthStatus.authenticated);
      } else {
        state = state.copyWith(user: null, status: AuthStatus.unauthenticated);
      }
    });
  }

  Future<UserModel?> _loadUser(User firebaseUser) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(firebaseUser.uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc.id, doc.data()!);
      } else {
        final newUser = UserModel(
          id: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          displayName: firebaseUser.displayName ?? 'User',
          photoUrl: firebaseUser.photoURL,
          lastActiveDate: DateTime.now(),
          createdAt: DateTime.now(),
        );
        await FirebaseFirestore.instance.collection('users').doc(firebaseUser.uid).set(newUser.toFirestore());
        return newUser;
      }
    } catch (e) {
      return null;
    }
  }

  Future<void> signInWithEmail(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      await _authService.signInWithEmailPassword(email, password);
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(status: AuthStatus.error, errorMessage: _getErrorMessage(e.code));
    }
  }

  Future<void> signUpWithEmail(String email, String password, String displayName) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final user = await _authService.signUpWithEmailPassword(email, password);
      if (user != null) {
        await _authService.updateUserProfile(displayName: displayName);
        final newUser = UserModel(
          id: user.uid,
          email: email,
          displayName: displayName,
          lastActiveDate: DateTime.now(),
          createdAt: DateTime.now(),
        );
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set(newUser.toFirestore());
      }
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(status: AuthStatus.error, errorMessage: _getErrorMessage(e.code));
    }
  }

  Future<void> signInWithGoogle() async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      await _authService.signInWithGoogle();
    } catch (e) {
      state = state.copyWith(status: AuthStatus.error, errorMessage: 'Đăng nhập Google thất bại');
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    state = state.copyWith(status: AuthStatus.unauthenticated, user: null);
  }

  Future<void> sendPasswordReset(String email) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      await _authService.sendPasswordResetEmail(email);
      state = state.copyWith(status: AuthStatus.authenticated);
    } catch (e) {
      state = state.copyWith(status: AuthStatus.error, errorMessage: 'Gửi email thất bại');
    }
  }

  Future<void> updateUserXP(int xp) async {
    if (state.user == null) return;
    final newXP = state.user!.xp + xp;
    int newLevel = state.user!.level;
    while (newXP >= _xpForLevel(newLevel + 1)) {
      newLevel++;
    }
    await FirebaseFirestore.instance.collection('users').doc(state.user!.id).update({
      'xp': newXP,
      'level': newLevel,
      'lastActiveDate': DateTime.now().toIso8601String(),
    });
    state = state.copyWith(user: state.user!.copyWith(xp: newXP, level: newLevel));
  }

  Future<void> updateUserStreak(int streak) async {
    if (state.user == null) return;
    await FirebaseFirestore.instance.collection('users').doc(state.user!.id).update({
      'streak': streak,
      'lastActiveDate': DateTime.now().toIso8601String(),
    });
    state = state.copyWith(user: state.user!.copyWith(streak: streak));
  }

  Future<void> addCompletedLesson(String lessonId) async {
    if (state.user == null) return;
    final lessons = List<String>.from(state.user!.completedLessons);
    if (!lessons.contains(lessonId)) {
      lessons.add(lessonId);
      await FirebaseFirestore.instance.collection('users').doc(state.user!.id).update({
        'completedLessons': lessons,
      });
      state = state.copyWith(user: state.user!.copyWith(completedLessons: lessons));
    }
  }

  Future<void> addCompletedCourse(String courseId) async {
    if (state.user == null) return;
    final courses = List<String>.from(state.user!.completedCourses);
    if (!courses.contains(courseId)) {
      courses.add(courseId);
      await FirebaseFirestore.instance.collection('users').doc(state.user!.id).update({
        'completedCourses': courses,
      });
      state = state.copyWith(user: state.user!.copyWith(completedCourses: courses));
    }
  }

  Future<void> addBadge(String badgeId) async {
    if (state.user == null) return;
    final badges = List<String>.from(state.user!.badges);
    if (!badges.contains(badgeId)) {
      badges.add(badgeId);
      await FirebaseFirestore.instance.collection('users').doc(state.user!.id).update({
        'badges': badges,
      });
      state = state.copyWith(user: state.user!.copyWith(badges: badges));
    }
  }

  Future<void> updateDisplayName(String name) async {
    if (state.user == null) return;
    try {
      await _authService.updateUserProfile(displayName: name);
      await FirebaseFirestore.instance.collection('users').doc(state.user!.id).update({
        'displayName': name,
      });
      state = state.copyWith(user: state.user!.copyWith(displayName: name));
    } catch (_) {}
  }

  Future<void> updatePhotoUrl(String url) async {
    if (state.user == null) return;
    try {
      await _authService.updateUserProfile(photoUrl: url);
      await FirebaseFirestore.instance.collection('users').doc(state.user!.id).update({
        'photoUrl': url,
      });
      state = state.copyWith(user: state.user!.copyWith(photoUrl: url));
    } catch (_) {}
  }

  Future<bool> updateEmail(String email) async {
    try {
      return await _authService.updateEmail(email);
    } catch (_) {
      return false;
    }
  }

  Future<bool> updatePassword(String password) async {
    try {
      return await _authService.updatePassword(password);
    } catch (_) {
      return false;
    }
  }

  Future<void> deleteAccount() async {
    try {
      await _authService.deleteAccount();
      state = state.copyWith(status: AuthStatus.unauthenticated, user: null);
    } catch (_) {}
  }

  int _xpForLevel(int level) {
    if (level <= 1) return 0;
    return ((level - 1) * (level) * 50);
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found': return 'Email không tồn tại';
      case 'wrong-password': return 'Mật khẩu không đúng';
      case 'email-already-in-use': return 'Email đã được sử dụng';
      case 'weak-password': return 'Mật khẩu quá yếu';
      case 'invalid-email': return 'Email không hợp lệ';
      default: return 'Đã xảy ra lỗi';
    }
  }
}

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});

final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authStateProvider).user;
});
