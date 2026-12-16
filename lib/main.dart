import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/api_constants.dart';
import 'features/students/data/models/student_model.dart';
import 'features/students/presentation/screens/student_detail_screen.dart';
import 'features/students/presentation/screens/student_form_screen.dart';
import 'features/students/presentation/screens/student_list_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'services/api_service.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/students',
      builder: (context, state) => const StudentListScreen(),
    ),
    GoRoute(
      path: '/students/create',
      builder: (context, state) => const StudentFormScreen(),
    ),
    GoRoute(
      path: '/students/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return StudentDetailScreen(studentId: id);
      },
    ),
    GoRoute(
      path: '/students/:id/edit',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return StudentFormScreen(studentId: id);
      },
    ),
  ],
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(StudentModelAdapter());
  }
  await Hive.openBox<StudentModel>(ApiConstants.studentsCacheBox);

  ApiService.onUnauthorized = () {
    appRouter.go('/login');
  };

  runApp(
    const ProviderScope(
      child: CampusConnectApp(),
    ),
  );
}

class CampusConnectApp extends StatelessWidget {
  const CampusConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'CampusConnect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E40AF)),
        useMaterial3: true,
      ),
      routerConfig: appRouter,
    );
  }
}
