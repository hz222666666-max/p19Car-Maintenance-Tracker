
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
//platform info : web or android or ios
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

//class feh project setting
class DefaultFirebaseOptions {
  //give the settings of system we run on
  static FirebaseOptions get currentPlatform {
    //web not ready , stop with message
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
            'you can reconfigure this by running the FlutterFire CLI again.',
      );
    }
    //check which system
    switch (defaultTargetPlatform) {
    //android : use android settings
      case TargetPlatform.android:
        return android;
    //ios not ready , stop with message
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );
    //macos not ready , stop with message
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );
    //windows not ready , stop with message
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );
    //linux not ready , stop with message
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );
    //any other platform stop
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  //settings of android , project car-maintenance-hb
  static const FirebaseOptions android = FirebaseOptions(
    //key of the project
    apiKey: 'AIzaSyAY5ybrzj6tE9aANiYPlZZlnlFRghfCurU',
    //app id inside firebase
    appId: '1:720924416388:android:8f77a1aa7f0e9a8033a5d1',
    //sender id for messages
    messagingSenderId: '720924416388',
    //project name
    projectId: 'car-maintenance-hb',
    //place of files
    storageBucket: 'car-maintenance-hb.firebasestorage.app',
  );
}
