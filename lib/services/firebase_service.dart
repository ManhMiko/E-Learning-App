import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDcfgBLR_JwAk5ExL0sF-prNHR5RWBOE4Q',
    appId: '1:55793115179:android:e28514d2a9f665bd9a8a6e',
    messagingSenderId: '55793115179',
    projectId: 'app-e-learning-efbe4',
    authDomain: 'app-e-learning-efbe4.firebaseapp.com',
    storageBucket: 'app-e-learning-efbe4.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDcfgBLR_JwAk5ExL0sF-prNHR5RWBOE4Q',
    appId: '1:55793115179:android:e28514d2a9f665bd9a8a6e',
    messagingSenderId: '55793115179',
    projectId: 'app-e-learning-efbe4',
    storageBucket: 'app-e-learning-efbe4.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDcfgBLR_JwAk5ExL0sF-prNHR5RWBOE4Q',
    appId: '1:55793115179:android:e28514d2a9f665bd9a8a6e',
    messagingSenderId: '55793115179',
    projectId: 'app-e-learning-efbe4',
    storageBucket: 'app-e-learning-efbe4.appspot.com',
    iosBundleId: 'com.example.elearningApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDcfgBLR_JwAk5ExL0sF-prNHR5RWBOE4Q',
    appId: '1:55793115179:android:e28514d2a9f665bd9a8a6e',
    messagingSenderId: '55793115179',
    projectId: 'app-e-learning-efbe4',
    storageBucket: 'app-e-learning-efbe4.appspot.com',
    iosBundleId: 'com.example.elearningApp.RunnerTests',
  );
}
