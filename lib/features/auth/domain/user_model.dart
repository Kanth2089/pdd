class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? password;
  final String selectedGoal;
  final int studyStreak;
  final double accuracyPercentage;
  final int totalExamsAttempted;
  final List<String> weakSubjects;
  final List<String> strongSubjects;
  final List<double> weeklyPerformance; // Stores study hours or test scores for 7 days
  final List<int> testMarks; // History of test marks

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.password,
    required this.selectedGoal,
    this.studyStreak = 0,
    this.accuracyPercentage = 0.0,
    this.totalExamsAttempted = 0,
    this.weakSubjects = const [],
    this.strongSubjects = const [],
    this.weeklyPerformance = const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
    this.testMarks = const [],
  });

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? password,
    String? selectedGoal,
    int? studyStreak,
    double? accuracyPercentage,
    int? totalExamsAttempted,
    List<String>? weakSubjects,
    List<String>? strongSubjects,
    List<double>? weeklyPerformance,
    List<int>? testMarks,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      selectedGoal: selectedGoal ?? this.selectedGoal,
      studyStreak: studyStreak ?? this.studyStreak,
      accuracyPercentage: accuracyPercentage ?? this.accuracyPercentage,
      totalExamsAttempted: totalExamsAttempted ?? this.totalExamsAttempted,
      weakSubjects: weakSubjects ?? this.weakSubjects,
      strongSubjects: strongSubjects ?? this.strongSubjects,
      weeklyPerformance: weeklyPerformance ?? this.weeklyPerformance,
      testMarks: testMarks ?? this.testMarks,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'password': password,
      'selectedGoal': selectedGoal,
      'studyStreak': studyStreak,
      'accuracyPercentage': accuracyPercentage,
      'totalExamsAttempted': totalExamsAttempted,
      'weakSubjects': weakSubjects,
      'strongSubjects': strongSubjects,
      'weeklyPerformance': weeklyPerformance,
      'testMarks': testMarks,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      password: map['password']?.toString(),
      selectedGoal: map['selectedGoal']?.toString() ?? '',
      studyStreak: int.tryParse(map['studyStreak']?.toString() ?? '') ?? 0,
      accuracyPercentage: double.tryParse(map['accuracyPercentage']?.toString() ?? '') ?? 0.0,
      totalExamsAttempted: int.tryParse(map['totalExamsAttempted']?.toString() ?? '') ?? 0,
      weakSubjects: (map['weakSubjects'] as List?)?.map((e) => e.toString()).toList() ?? [],
      strongSubjects: (map['strongSubjects'] as List?)?.map((e) => e.toString()).toList() ?? [],
      weeklyPerformance: (map['weeklyPerformance'] as List?)
          ?.map((e) => double.tryParse(e.toString()) ?? 0.0)
          .toList() ?? [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
      testMarks: (map['testMarks'] as List?)
          ?.map((e) => int.tryParse(e.toString()) ?? 0)
          .toList() ?? [],
    );
  }
}
