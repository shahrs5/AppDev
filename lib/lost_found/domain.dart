// DOMAIN LAYER: pure Dart. No Flutter, no Firebase, no json.
// Pattern: teacher's `bloc` branch, domain/ (entity, Failure, abstract repository, use case).
import 'package:equatable/equatable.dart';

// ---------------- Constants ----------------

const categories = ['ID card', 'Water bottle', 'Charger', 'Umbrella', 'Other'];

/// Dropdown value meaning "don't filter" (teacher's `bloc_store` kAllCategories).
const kAll = 'All';

// ---------------- Entity ----------------

class Post extends Equatable {
  const Post({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.type,
    required this.status,
    required this.ownerId,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String location;
  final String type; // 'lost' or 'found'
  final String status; // 'open' or 'claimed'
  final String ownerId;

  bool get isClaimed => status == 'claimed';

  @override
  List<Object?> get props =>
      [id, title, description, category, location, type, status, ownerId];
}

// ---------------- Failures ----------------

abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class AlreadyClaimedFailure extends Failure {
  const AlreadyClaimedFailure() : super('This item was already claimed');
}

class OwnPostFailure extends Failure {
  const OwnPostFailure() : super('You cannot claim your own post');
}

// ---------------- Repositories (contracts) ----------------

abstract class AuthRepository {
  /// The logged-in user's id, or null when logged out.
  Stream<String?> watchUserId();
  Future<void> signIn(String email, String password);
  Future<void> signUp(String email, String password);
  Future<void> signOut();
}

abstract class PostRepository {
  Stream<List<Post>> watchPosts();
  Future<void> addPost(Post post);

  /// Runs a transaction. Throws [AlreadyClaimedFailure] if someone got there first.
  Future<void> claimPost(String postId, String userId);
}

// ---------------- Use cases ----------------

class WatchPosts {
  const WatchPosts(this._repository);

  final PostRepository _repository;

  Stream<List<Post>> call() => _repository.watchPosts();
}

class AddPost {
  const AddPost(this._repository);

  final PostRepository _repository;

  Future<void> call(Post post) async {
    if (post.title.trim().isEmpty || post.location.trim().isEmpty) {
      throw const ServerFailure('Title and location are required');
    }
    await _repository.addPost(post);
  }
}

class ClaimPost {
  const ClaimPost(this._repository);

  final PostRepository _repository;

  Future<void> call(Post post, String userId) async {
    if (post.isClaimed) throw const AlreadyClaimedFailure();
    if (post.ownerId == userId) throw const OwnPostFailure();
    // The repository checks again inside a transaction, so a race is caught too.
    await _repository.claimPost(post.id, userId);
  }
}
