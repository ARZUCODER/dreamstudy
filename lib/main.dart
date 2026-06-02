import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/config/remote_config_service.dart';
import 'core/di/dependency_injection.dart';
import 'core/services/guest_service.dart';
import 'core/services/notification_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    usePathUrlStrategy();
  }

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseDatabase.instance.databaseURL = 'https://dreamstudy-7d58f-default-rtdb.europe-west1.firebasedatabase.app';

  await Hive.initFlutter();

  if (!kIsWeb) {
    await NotificationService.init();
  }

  await GuestService.trackGuest();

  final container = ProviderContainer();

  try {
    await container.read(remoteConfigProvider).init();
    if (!kIsWeb) {
      await NotificationService.scheduleDailyStreakReminder();
    }
  } catch (e) {
    debugPrint("Init xatolik: $e");
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const DreamstudyApp(),
    ),
  );
}