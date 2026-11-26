import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';
import '../config/env.dart';

abstract final class FirebaseBootstrap {
  static Future<void> init() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    if (Env.useEmulators) {
      final host = Env.emulatorHost;
      debugPrint('[firebase] using emulators on $host');
      await FirebaseAuth.instance.useAuthEmulator(host, Env.authEmulatorPort);
      FirebaseFirestore.instance.useFirestoreEmulator(
        host,
        Env.firestoreEmulatorPort,
      );
      await FirebaseStorage.instance.useStorageEmulator(
        host,
        Env.storageEmulatorPort,
      );
    }
  }
}
