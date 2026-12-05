import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

Future<void> setupFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Web stops here, before touching Analytics or Crashlytics:
  // - Analytics on web drops gtag cookies, which under GDPR need a consent
  //   banner. ponytail: mobile-only analytics instead of a banner; add a
  //   consent flow if web traffic numbers are ever needed.
  // - firebase_crashlytics ships no web implementation, so wiring its handlers
  //   there turns every Flutter error into a plugin exception on top of it.
  if (kIsWeb) {
    return;
  }

  // Not awaited: the first frame does not depend on the ping landing.
  unawaited(
    FirebaseAnalytics.instance.logAppOpen(
      callOptions: AnalyticsCallOptions(global: true),
    ),
  );

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);

    return true;
  };
}
