import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'config/firebase_config.dart';
import 'config/constants.dart';
import 'providers/auth_provider.dart';
import 'providers/challenge_provider.dart';
import 'providers/submission_provider.dart';
import 'providers/group_provider.dart';
import 'providers/competition_provider.dart';
import 'providers/leaderboard_provider.dart';
import 'providers/user_provider.dart';
import 'providers/live_quiz_provider.dart';
import 'providers/question_provider.dart';
import 'screens/auth/role_selection_screen.dart';
import 'screens/auth/student_login_screen.dart';
import 'screens/auth/admin_login_screen.dart';
import 'screens/home/dashboard_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'utils/colors.dart';

const String appRole = String.fromEnvironment('APP_ROLE', defaultValue: '');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseConfig.initialize();
  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ChallengeProvider()),
        ChangeNotifierProvider(create: (_) => SubmissionProvider()),
        ChangeNotifierProvider(create: (_) => GroupProvider()),
        ChangeNotifierProvider(create: (_) => CompetitionProvider()),
        ChangeNotifierProvider(create: (_) => LeaderboardProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => LiveQuizProvider()),
        ChangeNotifierProvider(create: (_) => QuestionProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: AppColors.background,
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
          ),
        ),
        home: const AppWrapper(),
      ),
    );
  }
}

class AppWrapper extends StatefulWidget {
  const AppWrapper({Key? key}) : super(key: key);

  @override
  State<AppWrapper> createState() => _AppWrapperState();
}

class _AppWrapperState extends State<AppWrapper> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => context.read<AuthProvider>().checkAuthStatus(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.isInitializing) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        if (authProvider.isLoggedIn) {
          final userRole = authProvider.currentUser?.role ?? 'student';
          if (userRole == 'teacher' || userRole == 'admin') {
            return const AdminDashboardScreen();
          } else {
            return const DashboardScreen();
          }
        } else {
          if (appRole == 'admin') {
            return const AdminLoginScreen();
          } else if (appRole == 'student') {
            return const StudentLoginScreen();
          }
          return const RoleSelectionScreen();
        }
      },
    );
  }
}
