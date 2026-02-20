import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../config/app_config.dart';

/// Google 로그인 및 익명(게스트) 로그인, Firestore 사용자 저장 처리
class AuthService {
  AuthService._();
  static final AuthService _instance = AuthService._();
  factory AuthService() => _instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = AppConfig.googleWebClientId != null
      ? GoogleSignIn(serverClientId: AppConfig.googleWebClientId!)
      : GoogleSignIn();

  /// Google 로그인
  Future<UserCredential> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'google_sign_in_aborted',
        message: 'Google 로그인이 취소되었습니다.',
      );
    }

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;
    final idToken = googleAuth.idToken;
    final accessToken = googleAuth.accessToken;

    if (idToken == null && accessToken == null) {
      throw FirebaseAuthException(
        code: 'google_sign_in_failed',
        message: 'Google 인증 정보를 가져올 수 없습니다. Firebase 콘솔에서 웹 앱 Client ID를 확인하세요.',
      );
    }

    final credential = GoogleAuthProvider.credential(
      accessToken: accessToken,
      idToken: idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    if (userCredential.user != null) {
      unawaited(_saveUserToFirestore(userCredential.user!));
    }
    return userCredential;
  }

  /// 익명(게스트) 로그인
  Future<UserCredential> signInAnonymously() async {
    final userCredential = await _auth.signInAnonymously();
    if (userCredential.user != null) {
      unawaited(_saveUserToFirestore(userCredential.user!));
    }
    return userCredential;
  }

  /// 로그아웃
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  /// Firestore에 사용자 정보 저장 (실패해도 로그인은 유지)
  Future<void> _saveUserToFirestore(User user) async {
    try {
      final ref = _firestore.collection('users').doc(user.uid);
      final now = FieldValue.serverTimestamp();
      final data = <String, dynamic>{
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName,
        'photoURL': user.photoURL,
        'isAnonymous': user.isAnonymous,
        'lastLoginAt': now,
      };

      final doc = await ref.get();
      if (!doc.exists) {
        data['createdAt'] = now;
      }

      await ref.set(data, SetOptions(merge: true));
    } catch (_) {
      // Firestore 권한/네트워크 오류 시에도 로그인은 성공 처리
    }
  }
}
