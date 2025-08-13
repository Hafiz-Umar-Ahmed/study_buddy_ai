import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:study_buddy_ai/models/user.dart' as model;

class AuthMethods {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _userRef = FirebaseFirestore.instance.collection('users');

  Future<Map<String, dynamic>?> getCurrentUserData(String? uid) async {
    if (uid != null) {
      final snap = await _userRef.doc(uid).get();
      return snap.data();
    }
    return null;
  }

  Future<User?> getCurrentFirebaseUser() async {
    return FirebaseAuth.instance.currentUser;
  }

  Future<bool> saveUserToFirebase(model.User user) async {
    bool res = false;
    try {
      await _userRef.doc(user.uid).set(user.toMap());
      res = true;
    } catch (e) {
      print(e.toString());
      res = false;
    }
    return res;
  }

  Future<UserCredential> signUpWithEmail(String password, String email) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> signInWithEmail(String password, String email) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> googleSignUp() async {
    final String clientID =
        '1049318855280-pudjualbrjqhpum3oj3ahs0nqoia9utk.apps.googleusercontent.com';
    final GoogleSignIn signIn = GoogleSignIn.instance;
    await signIn.initialize(serverClientId: clientID);
    final GoogleSignInAccount googleUser = await signIn.authenticate();
    final GoogleSignInAuthentication googleAuth = googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );
    return await _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
