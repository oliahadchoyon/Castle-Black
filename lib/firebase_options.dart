// File generated for CastelBlack Firebase integration
// Project: castleblack-cb857
// Migrated from legacy labnote system

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyCXsaZ_7S6iR7bhifbGbOcKUkmZu8yJG-Q",
    authDomain: "castleblack-e10b4.firebaseapp.com",
    projectId: "castleblack-e10b4",
    storageBucket: "castleblack-e10b4.firebasestorage.app",
    messagingSenderId: "267583272167",
    appId: "1:267583272167:web:2159312894adba22391e42",
    measurementId: "G-G579DQMBML"
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyCXsaZ_7S6iR7bhifbGbOcKUkmZu8yJG-Q",
    authDomain: "castleblack-e10b4.firebaseapp.com",
    projectId: "castleblack-e10b4",
    storageBucket: "castleblack-e10b4.firebasestorage.app",
    messagingSenderId: "267583272167",
    appId: "1:267583272167:web:2159312894adba22391e42", 
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyCXsaZ_7S6iR7bhifbGbOcKUkmZu8yJG-Q",
    authDomain: "castleblack-e10b4.firebaseapp.com",
    projectId: "castleblack-e10b4",
    storageBucket: "castleblack-e10b4.firebasestorage.app",
    messagingSenderId: "267583272167",
    appId: "1:267583272167:web:2159312894adba22391e42",
    measurementId: "G-G579DQMBML"
  );
}
