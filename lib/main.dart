import 'dart:async';
import 'package:flutter/services.dart';
import 'package:tayer_delivery/features/auth/controllers/auth_controller.dart';
import 'package:tayer_delivery/features/language/controllers/language_controller.dart';
import 'package:tayer_delivery/features/splash/controllers/splash_controller.dart';
import 'package:tayer_delivery/common/controllers/theme_controller.dart';
import 'package:tayer_delivery/features/notification/domain/models/notification_body_model.dart';
import 'package:tayer_delivery/firebase_options.dart';
import 'package:tayer_delivery/helper/notification_helper.dart';
import 'package:tayer_delivery/helper/route_helper.dart';
import 'package:tayer_delivery/theme/dark_theme.dart';
import 'package:tayer_delivery/theme/light_theme.dart';
import 'package:tayer_delivery/util/app_constants.dart';
import 'package:tayer_delivery/util/messages.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:url_strategy/url_strategy.dart';
import 'helper/get_di.dart' as di;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  setPathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();

  Map<String, Map<String, String>> languages = await di.init();

  final Future<NotificationBodyModel?> mobileServices =
      _initializeMobileServices();
  NotificationBodyModel? body;
  if (GetPlatform.isWeb) {
    try {
      body = await mobileServices.timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  runApp(MyApp(languages: languages, body: body));

  if (body == null) {
    unawaited(
      mobileServices
          .then((NotificationBodyModel? lateBody) async {
            if (lateBody == null) return;
            await Future<void>.delayed(const Duration(milliseconds: 800));
            NotificationHelper.routeNotification(lateBody);
          })
          .catchError((Object _) => null),
    );
  }
}

Future<NotificationBodyModel?> _initializeMobileServices() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (!GetPlatform.isMobile) return null;

  FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);
  await NotificationHelper.initialize(flutterLocalNotificationsPlugin);
  final RemoteMessage? remoteMessage = await FirebaseMessaging.instance
      .getInitialMessage();
  return remoteMessage == null
      ? null
      : NotificationHelper.convertNotification(remoteMessage.data);
}

class MyApp extends StatelessWidget {
  final Map<String, Map<String, String>>? languages;
  final NotificationBodyModel? body;
  const MyApp({super.key, required this.languages, this.body});

  void _route() {
    Get.find<SplashController>().getConfigData().then((bool isSuccess) async {
      if (isSuccess) {
        if (Get.find<AuthController>().isLoggedIn()) {
          Get.find<AuthController>().updateToken();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (GetPlatform.isWeb) {
      Get.find<SplashController>().initSharedData();
      _route();
    }

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.black,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    return GetBuilder<ThemeController>(
      builder: (themeController) {
        return GetBuilder<LocalizationController>(
          builder: (localizeController) {
            return GetBuilder<SplashController>(
              builder: (splashController) {
                return (GetPlatform.isWeb &&
                        splashController.configModel == null)
                    ? const SizedBox()
                    : GetMaterialApp(
                        title: AppConstants.appName,
                        debugShowCheckedModeBanner: false,
                        navigatorKey: Get.key,
                        theme: themeController.darkTheme ? dark : light,
                        locale: const Locale('ar', 'SA'),
                        translations: Messages(languages: languages),
                        fallbackLocale: const Locale('ar', 'SA'),
                        initialRoute: RouteHelper.getSplashRoute(body),
                        getPages: RouteHelper.routes,
                        defaultTransition: Transition.topLevel,
                        transitionDuration: const Duration(milliseconds: 500),
                        builder: (BuildContext context, widget) {
                          return MediaQuery(
                            data: MediaQuery.of(
                              context,
                            ).copyWith(textScaler: const TextScaler.linear(1)),
                            child: widget!,
                          );
                        },
                      );
              },
            );
          },
        );
      },
    );
  }
}
