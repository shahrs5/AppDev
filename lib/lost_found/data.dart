// DATA LAYER: the only file that imports Firebase.
// Pattern: teacher's `firebase_todo` (repository, fromDoc, serverTimestamp, snapshots)
// + teacher's `bloc` data/ (Model extends entity, catch data error -> throw Failure)
// + your Assignment 3 `markClaimed` (transaction that returns 'missing' / 'claimed' / 'ok').
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'domain.dart';

// ---------------- Model ----------------

class PostModel extends Post {
  const PostModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.location,
    required super.type,
    required super.status,
    required super.ownerId,
  });

  factory PostModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return PostModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? 'Other',
      location: data['location'] as String? ?? '',
      type: data['type'] as String? ?? 'lost',
      status: data['status'] as String? ?? 'open',
      ownerId: data['ownerId'] as String? ?? '',
    );
  }
}

// ---------------- Posts (Firestore) ----------------

class PostRepositoryImpl implements PostRepository {
  PostRepositoryImpl({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _posts => _db.collection('posts');

  @override
  Stream<List<Post>> watchPosts() {
    return _posts
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(PostModel.fromDoc).toList());
  }

  @override
  Future<void> addPost(Post post) {
    return _posts.add({
      'title': post.title.trim(),
      'description': post.description.trim(),
      'category': post.category,
      'location': post.location.trim(),
      'type': post.type,
      'status': 'open',
      'ownerId': post.ownerId,
      'claimedBy': null,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> claimPost(String postId, String userId) async {
    final String result;
    try {
      result = await _db.runTransaction((tx) async {
        final ref = _posts.doc(postId);
        final snap = await tx.get(ref);
        if (!snap.exists) return 'missing';
        if (snap.data()!['status'] == 'claimed') return 'claimed';
        tx.update(ref, {'status': 'claimed', 'claimedBy': userId});
        return 'ok';
      });
    } on FirebaseException catch (e) {
      // If another student's claim lands first, the security rules reject ours.
      if (e.code == 'permission-denied') throw const AlreadyClaimedFailure();
      throw ServerFailure(e.message ?? 'Could not claim the item');
    }
    if (result == 'missing') throw const ServerFailure('This item no longer exists');
    if (result == 'claimed') throw const AlreadyClaimedFailure();
  }
}

// ---------------- Auth ----------------
// NOT FROM COURSE CODE: nothing in your code or the teacher's branches uses
// Firebase Auth. The paper requires it, so it's kept to the 4 calls you need.

class AuthRepositoryImpl implements AuthRepository {
  final _auth = FirebaseAuth.instance;

  // Firebase keeps the login, so after a restart this gives the saved user.
  @override
  Stream<String?> watchUserId() => _auth.authStateChanges().map((user) => user?.uid);

  @override
  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    } on FirebaseAuthException catch (e) {
      throw ServerFailure(e.message ?? 'Login failed');
    }
  }

  @override
  Future<void> signUp(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    } on FirebaseAuthException catch (e) {
      throw ServerFailure(e.message ?? 'Sign up failed');
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
