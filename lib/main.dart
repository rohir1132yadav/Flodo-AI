import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'providers/task_provider.dart';
import 'screens/home_screen.dart';
import 'services/draft_service.dart';
import 'services/task_storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final taskService = TaskStorageService();
  final draftService = DraftService();

  await Future.wait([
    taskService.init(),
    draftService.init(),
  ]);

  runApp(FlodoTaskApp(
    taskService: taskService,
    draftService: draftService,
  ));
}

class FlodoTaskApp extends StatelessWidget {
  const FlodoTaskApp({
    super.key,
    required this.taskService,
    required this.draftService,
  });

  final TaskStorageService taskService;
  final DraftService draftService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TaskProvider(
            taskService: taskService,
            draftService: draftService,
          )..initialize(),
        ),
      ],
      child: MaterialApp(
        title: 'Flodo Tasks',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
