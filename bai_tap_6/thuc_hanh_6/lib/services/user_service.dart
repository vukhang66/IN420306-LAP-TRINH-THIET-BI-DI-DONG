import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<bool> registerUser({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    UserCredential res = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (res.user != null) {
      await res.user!.updateDisplayName(fullName);
      UserModel newUser = UserModel(
        id: res.user!.uid,
        fullName: fullName,
        email: email,
        phone: phone,
        role: 'User',
        status: 'Active',
        createdAt: DateTime.now().toIso8601String(),
      );
      await _dbRef.child('users/${res.user!.uid}').set(newUser.toMap());
      return true;
    }
    return false;
  }

  Future<UserCredential> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> changePassword(String newPassword) async {
    await _auth.currentUser?.updatePassword(newPassword);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Stream<UserModel?> getUserStream(String uid) {
    return _dbRef.child('users/$uid').onValue.map((event) {
      if (event.snapshot.value == null) return null;
      return UserModel.fromSnapshot(event.snapshot);
    });
  }

  Stream<List<UserModel>> getAllUsersStream() {
    return _dbRef.child('users').onValue.map((event) {
      List<UserModel> usersList = [];
      if (event.snapshot.value != null) {
        final dataMap = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
        dataMap.forEach((key, value) {
          final userSnapshot = event.snapshot.child(key);
          usersList.add(UserModel.fromSnapshot(userSnapshot));
        });
      }
      return usersList;
    });
  }

  Future<void> updateProfile(String uid, String fullName, String phone) async {
    await _dbRef.child('users/$uid').update({
      'fullName': fullName,
      'phone': phone,
    });
    if (_auth.currentUser?.uid == uid) {
      await _auth.currentUser?.updateDisplayName(fullName);
    }
  }

  Future<void> updateUserStatus(String uid, String newStatus) async {
    await _dbRef.child('users/$uid').update({'status': newStatus});
  }

  Future<void> updateUserRole(String uid, String newRole) async {
    await _dbRef.child('users/$uid').update({'role': newRole});
  }

  Future<void> deleteUserProfile(String uid) async {
    await _dbRef.child('users/$uid').remove();
  }

  String getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Mật khẩu quá yếu (tối thiểu 6 ký tự).';
      case 'email-already-in-use':
        return 'Email này đã được đăng ký.';
      case 'user-not-found':
        return 'Không tìm thấy tài khoản với email này.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Sai email hoặc mật khẩu.';
      case 'invalid-email':
        return 'Định dạng email không hợp lệ.';
      default:
        return 'Lỗi xác thực: ${e.message}';
    }
  }
}