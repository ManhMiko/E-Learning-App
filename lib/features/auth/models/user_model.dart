import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final int xp;
  final int level;
  final int streak;
  final DateTime lastActiveDate;
  final List<String> badges;
  final List<String> completedCourses;
  final List<String> completedLessons;
  final bool isAdmin;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.xp = 0,
    this.level = 1,
    this.streak = 0,
    required this.lastActiveDate,
    this.badges = const [],
    this.completedCourses = const [],
    this.completedLessons = const [],
    this.isAdmin = false,
    required this.createdAt,
  });

  factory UserModel.fromFirestore(String id, Map<String, dynamic> data) {
    return UserModel(
      id: id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? 'User',
      photoUrl: data['photoUrl'],
      xp: data['xp'] ?? 0,
      level: data['level'] ?? 1,
      streak: data['streak'] ?? 0,
      lastActiveDate: data['lastActiveDate'] != null
          ? DateTime.parse(data['lastActiveDate'])
          : DateTime.now(),
      badges: List<String>.from(data['badges'] ?? []),
      completedCourses: List<String>.from(data['completedCourses'] ?? []),
      completedLessons: List<String>.from(data['completedLessons'] ?? []),
      isAdmin: data['isAdmin'] ?? false,
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'xp': xp,
      'level': level,
      'streak': streak,
      'lastActiveDate': lastActiveDate.toIso8601String(),
      'badges': badges,
      'completedCourses': completedCourses,
      'completedLessons': completedLessons,
      'isAdmin': isAdmin,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    int? xp,
    int? level,
    int? streak,
    DateTime? lastActiveDate,
    List<String>? badges,
    List<String>? completedCourses,
    List<String>? completedLessons,
    bool? isAdmin,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      streak: streak ?? this.streak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      badges: badges ?? this.badges,
      completedCourses: completedCourses ?? this.completedCourses,
      completedLessons: completedLessons ?? this.completedLessons,
      isAdmin: isAdmin ?? this.isAdmin,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id, email, displayName, photoUrl, xp, level, streak,
        lastActiveDate, badges, completedCourses, completedLessons,
        isAdmin, createdAt,
      ];
}
