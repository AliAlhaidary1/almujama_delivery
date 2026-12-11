import 'package:firebase_core/firebase_core.dart';

/// إعدادات Firebase لتطبيق توصيل Almujama.
///
/// القيم المعبأة مشروع-عامة من إعدادات السيرفر:
/// معرّف المشروع التقني هو almujama-9183f،
/// وmessagingSenderId = 438913630817.
///
/// تطبيق Android مسجل للحزمة com.sreamart.sreamart_delivery، والتهيئة
/// البرمجية مطابقة لملف android/app/google-services.json.
class FirebaseConfig {
  /// مفتاح الويب من إعدادات السيرفر — يُستخدم لتهيئة العميل.
  static const String apiKey = 'AIzaSyCTRiPEpnEIibKrSsiqfJqKVXhLOp3EMOk';

  /// Web appId (للباكند/الويب — لا يعمل على أندرويد).
  static const String appId = '1:438913630817:web:2894d9103a14e2af686020';

  /// Android appId المسجل لتطبيق المندوب.
  static const String androidAppId =
      '1:438913630817:android:c76d7f7d88f8b722686020';

  static const String messagingSenderId = '438913630817';
  static const String projectId = 'almujama-9183f';
  static const String storageBucket = 'almujama-9183f.firebasestorage.app';
  static const String authDomain = 'almujama-9183f.firebaseapp.com';

  /// الـ appId الفعّال على أندرويد: الخاص بالأندرويد إن وُجد.
  static String get effectiveAppId =>
      androidAppId.isNotEmpty ? androidAppId : '';

  static bool get isConfigured =>
      apiKey.isNotEmpty &&
      effectiveAppId.isNotEmpty &&
      messagingSenderId.isNotEmpty &&
      projectId.isNotEmpty;

  static FirebaseOptions get options => FirebaseOptions(
    apiKey: apiKey,
    appId: effectiveAppId,
    messagingSenderId: messagingSenderId,
    projectId: projectId,
    storageBucket: storageBucket,
    authDomain: authDomain,
  );

  static Map<String, String> toCacheMap() => {
    'apiKey': apiKey,
    'appId': effectiveAppId,
    'messagingSenderId': messagingSenderId,
    'projectId': projectId,
    'storageBucket': storageBucket,
    'authDomain': authDomain,
  };
}
