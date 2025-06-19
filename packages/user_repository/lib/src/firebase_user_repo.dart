import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart';
import 'package:user_repository/user_repository.dart';

/// Firebase implementation of [UserRepository].
class FirebaseUserRepo implements UserRepository {
  FirebaseUserRepo({FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;
  final CollectionReference<Map<String, dynamic>> usersCollection =
      FirebaseFirestore.instance.collection('users');

  /*───────────────────────────────────────────────────────────────
   * STREAM UTILISATEUR (auth ⟶ snapshots temps‑réel)
   *──────────────────────────────────────────────────────────────*/
  @override
  Stream<MyUser?> get user {
    // Écoute d'abord l'état FirebaseAuth…
    return _firebaseAuth.userChanges().asyncExpand((fbUser) {
      if (fbUser == null) return Stream.value(null);

      // …puis écoute temps‑réel du document Firestore associé.
      return usersCollection.doc(fbUser.uid).snapshots().map((snap) {
        if (!snap.exists) {
          // Pas encore de document ➜ on renvoie un profil minimal non‑nul
          return MyUser(
            userId: fbUser.uid,
            email: fbUser.email ?? '',
            name: fbUser.displayName ?? '',
            age: 0,
            description: '',
            location: const {},
            pictures: const [],
          );
        }
        return MyUser.fromEntity(
          MyUserEntity.fromDocument(snap.data()!),
        );
      });
    });
  }

  /*───────────────────────────────────────────────────────────────
   * AUTH ─ SIGN‑IN / SIGN‑UP / LOGOUT
   *──────────────────────────────────────────────────────────────*/
  @override
  Future<void> signIn(String email, String password) async {
    // Aucune écriture Firestore ici : on suppose que le doc existe déjà
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<MyUser> signUp(MyUser myUser, String password) async {
    final cred = await _firebaseAuth.createUserWithEmailAndPassword(
      email: myUser.email,
      password: password,
    );

    final uid = cred.user!.uid;

    // Crée immédiatement un document minimal pour activer le stream temps‑réel
    await usersCollection.doc(uid).set({
      'userId': uid,
      'email': myUser.email,
      'name': myUser.name,
      'age': myUser.age,
      'description': '',
      'location': {},
      'pictures': [],
    });

    return myUser.copyWith(userId: uid);
  }

  /*───────────────────────────────────────────────────────────────
   *  SAVE / UPDATE PROFIL COMPLET
   *──────────────────────────────────────────────────────────────*/
  Future<void> saveUser(MyUser myUser) async {
    final data = myUser.toEntity().toDocument()
      ..removeWhere((_, v) => v == null);
    await usersCollection.doc(myUser.userId).set(data, SetOptions(merge: true));
  }

  @override
  Future<void> setUserData(MyUser myUser) => saveUser(myUser);

  @override
  Future<MyUser> userSetup(MyUser myUser) async {
    try {
      // Upload photos locales → URLs
      final urls = <String>[];
      for (final path in myUser.pictures.cast<String>()) {
        if (path.startsWith('https')) {
          urls.add(path);
        } else {
          final file = File(path);
          final ref = FirebaseStorage.instance
              .ref('users/${myUser.userId}/pictures/${basename(path)}');
          await ref.putFile(file);
          urls.add(await ref.getDownloadURL());
        }
      }

      final userWithUrls = myUser.copyWith(pictures: urls);
      await saveUser(userWithUrls);
      return userWithUrls;
    } catch (e, st) {
      log('[userSetup] $e');
      log('[userSetup] $st');
      rethrow;
    }
  }

  @override
  Future<void> setupLocation(double lat, double lng, MyUser myUser) async {
    await usersCollection.doc(myUser.userId).set({
      'location': {'lat': lat, 'lng': lng},
    }, SetOptions(merge: true));
  }

  Future<void> logOut() async {
    await _firebaseAuth.signOut(); // ← OBLIGATOIRE
  }
}
