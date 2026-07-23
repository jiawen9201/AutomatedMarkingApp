// main.dart
// This file initializes the Flutter app, configures Firebase, injects dependencies using GetX,
// and launches the SplashScreen.

import 'package:automark/src/features/authentication/screens/splash/splash_screen.dart';
import 'package:automark/src/features/core/controllers/network_controller.dart';
import 'package:automark/src/repository/answer_sheet_repository/answer_sheet_repository.dart';
import 'package:automark/src/repository/quiz_repository/quiz_repository.dart';
import 'package:automark/src/repository/storage_repository/storage_repository.dart';
import 'package:automark/src/services/download/download_service.dart';
import 'package:automark/src/services/file_upload/file_upload_service.dart';
import 'package:automark/src/services/theme/theme_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:automark/src/repository/authentication_repository/authentication_repository.dart';
import 'package:automark/src/repository/user_repository/user_repository.dart';
import 'package:automark/src/utils/theme/theme.dart';
import 'firebase_options.dart';

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Register dependencies
  Get.put(NetworkController());
  Get.put(UserRepository());
  Get.put(AuthenticationRepository());
  Get.put(QuizRepository());
  Get.put(AnswerSheetRepository());
  Get.put(StorageRepository());
  Get.put(ThemeService());
  Get.put(DownloadService());
  Get.put(FileUploadService());
  Get.put(routeObserver);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: GetMaterialApp(
        navigatorObservers: [routeObserver],
        debugShowCheckedModeBanner: false,
        title: 'Automark',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: Get.find<ThemeService>().theme,
        home: const SplashScreen(),
      ),
    );
  }
}
