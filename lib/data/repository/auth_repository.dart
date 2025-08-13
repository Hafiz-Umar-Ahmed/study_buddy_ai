import 'package:study_buddy_ai/data/data_provider/auth_methods.dart';
import 'package:study_buddy_ai/models/result.dart';
import 'package:study_buddy_ai/models/user.dart' as model;
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  final AuthMethods _authMethods;
  AuthRepository(this._authMethods);
  Future<User?> getUser() async {
    //this is user is only having uid which will help in presistance of data(no login/signup everytime)
    //it is diffrence from model.user
    return await _authMethods.getCurrentFirebaseUser();
  }

  Future<model.User?> getUserData(String uid) async {
    final snap = await _authMethods.getCurrentUserData(uid);
    if (snap != null) {
      model.User user = model.User.fromMap(snap);
      return user;
    }
    return null;
  }

  Future<Result> signUpWithEmail(
    String email,
    String password,
    String name,
  ) async {
    bool res = false;
    model.User user = model.User(uid: '', name: '', email: '');
    try {
      final cred = await _authMethods.signUpWithEmail(password, email);
      if (cred.user != null) {
        user = model.User(
          uid: cred.user!.uid,
          email: email.trim(),
          name: name.trim(),
        );
        res = await _authMethods.saveUserToFirebase(user);
      }
    } catch (e) {
      return Result.error(
        'this is in auth repo sign up with email:${e.toString()}',
      );
    }
    return (res == true)
        ? Result.success(user)
        : Result.error('Un-recognized error occured');
  }

  Future<Result> signInWithEmail(String email, String password) async {
    try {
      final cred = await _authMethods.signInWithEmail(password, email);
      if (cred.user != null) {
        final snap = await _authMethods.getCurrentUserData(cred.user!.uid);
        model.User user = model.User.fromMap(snap!);
        return Result.success(user);
      }
    } catch (e) {
      return Result.error(e.toString());
    }
    return Result.error('Un-recognized error occured');
  }

  Future<bool> signOut() async {
    try {
      await _authMethods.signOut();
      if ((await _authMethods.getCurrentFirebaseUser()) != null) {
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<Result> signInWithGoogle() async {
    bool res = false;
    model.User user = model.User(uid: '', name: '', email: '');
    try {
      final cred = await _authMethods.googleSignUp();
      if (cred.user != null) {
        final model.User user = model.User(
          uid: cred.user!.uid,
          email: cred.user!.email ?? "",
          name: cred.user!.displayName ?? "",
        );
        res = await _authMethods.saveUserToFirebase(user);
        return Result.success(user);
      }
    } catch (e) {
      return Result.error(e.toString());
    }
    return (res == true)
        ? Result.success(user)
        : Result.error('Un-recognized error occured');
  }
}
