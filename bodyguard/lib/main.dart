import 'dart:async';
import 'package:bodyguard/sidebar/home_screen.dart';
import 'package:bodyguard/utils/languageChangeNotifier.dart';
import 'package:bodyguard/utils/pref_key.dart';
import 'package:bodyguard/utils/prefs.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:alarm/alarm.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:bodyguard/auth/login_screen.dart';
import 'package:bodyguard/common/fade_in_image_widget.dart';
import 'package:bodyguard/common/gradient_background_widget.dart';
import 'package:bodyguard/utils/app_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:bodyguard/l10n/generated/app_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  await SharedPrefs().init();
  await Firebase.initializeApp(
      options: const FirebaseOptions(
    apiKey: "AIzaSyBY0Yq-7tlUZaQYb_YCtuxiHVwFJMVB_aY",
    appId: "1:371983264670:android:178f0a97a36bb1817e048f",
    messagingSenderId: "371983264670",
    projectId: "bodyguard-c588e",
  ));
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  await Permission.notification.isDenied.then((value) {
    if (value) {
      Permission.notification.request();
    }
  });
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.black,
    statusBarIconBrightness: Brightness.light,
  ));
  await Alarm.init(showDebugLogs: true);

  String locale = SharedPrefs().getValue(PrefKey.locale);
  String localString = locale.isEmpty ? 'en' : locale;
  runApp(
    ChangeNotifierProvider(
      create: (context) => LanguageChangeNotifier(),
      child: BodyguardApp(localString),
    ),
  );
}

class BodyguardApp extends StatelessWidget {
  String locale = 'en';

  BodyguardApp(this.locale, {super.key});

  @override
  Widget build(BuildContext context) {
    final languageNotifier = Provider.of<LanguageChangeNotifier>(context);
    languageNotifier.initLocal();
    //languageNotifier.changeLocale(Locale(locale));
    return MaterialApp(
      title: 'Bodyguard',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.transparent),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
      locale: languageNotifier.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('da'),
      ],
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    FlutterNativeSplash.remove();
    SharedPrefs().init();

    //
    Timer(const Duration(seconds: 3), () {
      if (SharedPrefs().getValue(PrefKey.isLogin) == '1') {
        Navigator.pushReplacement(
          context,
          CupertinoPageRoute(builder: (context) => const HomeScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          CupertinoPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackgroundWidget(
        width: (MediaQuery.of(context).size.width),
        height: (MediaQuery.of(context).size.height),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FadeInImageWidget(imagePath: AppImagesKey.appIcon),
            TweenAnimationBuilder<double>(
              duration: const Duration(seconds: 1),
              tween: Tween<double>(begin: 150.0, end: 0.0),
              builder: (BuildContext context, double value, Widget? child) {
                return Transform.translate(
                  offset: Offset(0, value),
                  child: Image.asset(
                    AppImagesKey.appName,
                    width: MediaQuery.of(context).size.width / 2,
                  ),
                );
              },
            ),
          ],
        ));
  }
}
