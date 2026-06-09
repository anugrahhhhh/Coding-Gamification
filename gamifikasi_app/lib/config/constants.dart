class AppConstants {
  static const String appName = 'Gamifikasi Coding';
  static const String appVersion = '1.0.0';

  static const int minPasswordLength = 8;
  static const int maxGroupSize = 5;
  static const int minGroupSize = 3;
  static const double aiScoreThreshold = 0.80;

  static const Map<int, String> groupSizeLabels = {
    3: '3 Orang',
    4: '4 Orang',
    5: '5 Orang',
  };

  static const List<String> userRoles = ['student', 'teacher', 'admin'];
  static const String roleStudent = 'student';
  static const String roleTeacher = 'teacher';
  static const String roleAdmin = 'admin';

  static const Duration sessionTimeout = Duration(minutes: 30);
  static const int maxSubmissionsPerChallenge = 5;
}

class FirebaseCollections {
  static const String users = 'users';
  static const String courses = 'courses';
  static const String challenges = 'challenges';
  static const String submissions = 'submissions';
  static const String groups = 'groups';
  static const String groupMembers = 'group_members';
  static const String competitions = 'competitions';
  static const String competitionRegistrations = 'competition_registrations';
  static const String scores = 'scores';
  static const String leaderboards = 'leaderboards';
  static const String liveQuizzes = 'live_quizzes';
  static const String liveQuizResponses = 'live_quiz_responses';
  static const String liveQuizParticipants = 'live_quiz_participants';
  static const String questions = 'questions';
}

class ErrorMessages {
  static const String networkError = 'Tidak ada koneksi internet';
  static const String authError = 'Autentikasi gagal';
  static const String firebaseError = 'Kesalahan database';
  static const String validationError = 'Validasi gagal';
  static const String notFound = 'Data tidak ditemukan';
  static const String permissionDenied = 'Akses ditolak';
}
