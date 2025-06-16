import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart';
import 'package:user_repository/user_repository.dart';

class FirebaseUserRepo implements UserRepository {
  final FirebaseAuth _firebaseAuth;
  final usersCollection = FirebaseFirestore.instance.collection('users');

  FirebaseUserRepo({
    FirebaseAuth? firebaseAuth,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  Stream<MyUser?> get user {
    return _firebaseAuth.userChanges().asyncMap((firebaseUser) async {
      print('[userChanges] firebaseUser = $firebaseUser'); // DEBUG
      if (firebaseUser == null) return null;
      try {
        final snap = await usersCollection.doc(firebaseUser.uid).get();
        print('[userRepo] Firestore doc.exists = ${snap.exists}'); // DEBUG
        print('[userRepo] Firestore data      = ${snap.data()}'); // DEBUG
        return snap.exists
            ? MyUser.fromEntity(MyUserEntity.fromDocument(snap.data()!))
            : null;
      } on FirebaseException catch (e) {
        print('[userRepo] Firestore error: ${e.code}'); // DEBUG
        return null; // <- ne coupe plus le stream
      }
    });
  }

  @override
  Future<void> signIn(String email, String password) async {
    try {
      // 1. Authentification Firebase
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Création automatique d’un document user s’il n’existe pas
      final uid = _firebaseAuth.currentUser!.uid;
      final docRef = usersCollection.doc(uid);

      if (!(await docRef.get()).exists) {
        await docRef.set({
          'userId': uid,
          'email': email,
          'name': '',
          'age': 0,
          'description': '',
          'location': {},
          'pictures': [],
        });
      }
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  @override
  Future<MyUser> signUp(MyUser myUser, String password) async {
    try {
      UserCredential user = await _firebaseAuth.createUserWithEmailAndPassword(
          email: myUser.email, password: password);

      myUser = myUser.copyWith(userId: user.user!.uid);

      return myUser;
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  @override
  Future<void> setUserData(MyUser myUser) async {
    try {
      await usersCollection
          .doc(myUser.userId)
          .set(myUser.toEntity().toDocument());
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  @override
  Future<void> logOut() async {
    await _firebaseAuth.signOut();
  }

  @override
  Future<MyUser> userSetup(MyUser myUser) async {
    try {
      List<String> tempURL = [];

      for (String picture in myUser.pictures) {
        if (!picture.startsWith('https')) {
          File imageFile = File(picture);
          String imageName = basename(picture);
          Reference firebaseStorageRef = FirebaseStorage.instance
              .ref()
              .child("users/${myUser.userId}/pictures/$imageName");
          await firebaseStorageRef.putFile(imageFile);
          String imageURL = await firebaseStorageRef.getDownloadURL();
          tempURL.add(imageURL);
        }
      }
      myUser.pictures
          .removeWhere((element) => !(element as String).startsWith('http'));
      myUser.pictures.addAll(tempURL);

      await usersCollection.doc(myUser.userId).update(
          {'description': myUser.description, 'pictures': myUser.pictures});

      return myUser;
    } catch (e) {
      print(e.toString());
      rethrow;
    }
  }

  @override
  Future<void> setupLocation(double lat, double lng, MyUser myUser) async {
    try {
      await usersCollection.doc(myUser.userId).update({
        'location': {'lat': lat, 'lng': lng}
      });
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }
}
