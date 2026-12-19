import 'package:eufl/repositories/chat_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'blocs/chat/chat_cubit.dart';
import 'repositories/auth_repository.dart';
import 'repositories/photo_repository.dart';
import 'repositories/feed_repository.dart';
import 'blocs/auth/auth_bloc.dart';
import 'blocs/photo/photo_bloc.dart';
import 'blocs/feed/feed_bloc.dart';
import 'app.dart';
import 'services/connectivity_service.dart';
// Video ads disabled for launch (unlimited chat):
// import 'services/ad_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("📩 Background message: ${message.notification?.title}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  ConnectivityService().startMonitoring();
  // Video ads disabled for launch (unlimited chat):
  // await AdService.init();

  // ✅ Background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // ✅ Request permission (Android 13+ / iOS)
  await FirebaseMessaging.instance.requestPermission();
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  // ✅ Get FCM token (for debug)
  String? token = await FirebaseMessaging.instance.getToken();
  print("🔥 FCM TOKEN (APP START): $token");

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(AuthRepository())),
        BlocProvider(create: (_) => PhotoBloc(PhotoRepository())),
        BlocProvider(create: (_) => FeedBloc(FeedRepository())),
        BlocProvider(create: (_) => ChatCubit(ChatRepository())),
      ],
      child: MyApp(),
    ),
  );
}

// void main()  async{
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp();
//   runApp(MultiBlocProvider(providers: [
//     BlocProvider(create: (_) => AuthBloc(AuthRepository())),
//     BlocProvider(create: (_) => PhotoBloc(PhotoRepository())),
//     BlocProvider(create: (_) => FeedBloc(FeedRepository())),
//     // ✅ ADD THIS
//     BlocProvider(create: (_) => ChatCubit(ChatRepository())),
//
//   ], child: MyApp()));
// }
