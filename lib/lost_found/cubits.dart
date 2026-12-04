// PRESENTATION LAYER: state (Cubits).
// Pattern: teacher's `bloc_store` (Cubit + one state class with copyWith, 'All' filter)
// + your midterm `connection_provider.dart` (listen to a Firestore stream, cancel on close).
import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'domain.dart';

// ---------------- Auth ----------------

enum AuthStatus { unknown, loggedIn, loggedOut }

class AuthState extends Equatable {
  const AuthState({
    required this.status,
    required this.userId,
    required this.isLoading,
    required this.errorMessage,
  });

  final AuthStatus status;
  final String? userId;
  final bool isLoading;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, userId, isLoading, errorMessage];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository)
      : super(const AuthState(
          status: AuthStatus.unknown,
          userId: null,
          isLoading: false,
          errorMessage: null,
        )) {
    _subscription = _repository.watchUserId().listen((userId) {
      emit(AuthState(
        status: userId == null ? AuthStatus.loggedOut : AuthStatus.loggedIn,
        userId: userId,
        isLoading: false,
        errorMessage: null,
      ));
    });
  }

  final AuthRepository _repository;
  StreamSubscription<String?>? _subscription;

  Future<void> signIn(String email, String password) =>
      _run(() => _repository.signIn(email, password));

  Future<void> signUp(String email, String password) =>
      _run(() => _repository.signUp(email, password));

  Future<void> signOut() => _repository.signOut();

  Future<void> _run(Future<void> Function() action) async {
    emit(AuthState(
      status: state.status,
      userId: state.userId,
      isLoading: true,
      errorMessage: null,
    ));
    try {
      await action(); // on success the userId stream switches the screen
    } on Failure catch (failure) {
      emit(AuthState(
        status: state.status,
        userId: state.userId,
        isLoading: false,
        errorMessage: failure.message,
      ));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

// ---------------- Posts ----------------

enum PostsStatus { loading, loaded, empty, error }

class PostsState extends Equatable {
  const PostsState({
    required this.status,
    required this.allPosts,
    required this.visiblePosts,
    required this.category,
    required this.show,
    required this.errorMessage,
  });

  factory PostsState.initial() => const PostsState(
        status: PostsStatus.loading,
        allPosts: [],
        visiblePosts: [],
        category: kAll,
        show: 'open', // claimed posts are hidden from the open list
        errorMessage: null,
      );

  final PostsStatus status;
  final List<Post> allPosts;
  final List<Post> visiblePosts;
  final String category; // kAll or one of `categories`
  final String show; // kAll, 'open' or 'claimed'
  final String? errorMessage;

  PostsState copyWith({
    PostsStatus? status,
    List<Post>? allPosts,
    List<Post>? visiblePosts,
    String? category,
    String? show,
    String? errorMessage,
  }) {
    return PostsState(
      status: status ?? this.status,
      allPosts: allPosts ?? this.allPosts,
      visiblePosts: visiblePosts ?? this.visiblePosts,
      category: category ?? this.category,
      show: show ?? this.show,
      // No fallback: pass it every time, so an old error can't stay around.
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, allPosts, visiblePosts, category, show, errorMessage];
}

class PostsCubit extends Cubit<PostsState> {
  PostsCubit(PostRepository repository)
      : _watchPosts = WatchPosts(repository),
        _addPost = AddPost(repository),
        _claimPost = ClaimPost(repository),
        super(PostsState.initial());

  final WatchPosts _watchPosts;
  final AddPost _addPost;
  final ClaimPost _claimPost;
  StreamSubscription<List<Post>>? _subscription;

  void load() {
    _subscription?.cancel();
    emit(state.copyWith(status: PostsStatus.loading, errorMessage: null));
    _subscription = _watchPosts().listen(
      (posts) => _show(posts, state.category, state.show),
      onError: (Object e) =>
          emit(state.copyWith(status: PostsStatus.error, errorMessage: '$e')),
    );
  }

  void setCategory(String category) => _filter(category, state.show);

  void setShow(String show) => _filter(state.category, show);

  void _filter(String category, String show) {
    // Still loading / failed: just remember the choice, keep the spinner or error.
    if (state.status == PostsStatus.loading || state.status == PostsStatus.error) {
      emit(state.copyWith(
        category: category,
        show: show,
        errorMessage: state.errorMessage,
      ));
      return;
    }
    _show(state.allPosts, category, show);
  }

  /// Throws a [Failure]; the screen catches it and shows a SnackBar.
  Future<void> claim(Post post, String userId) => _claimPost(post, userId);

  /// Throws a [Failure]; the screen catches it and shows a SnackBar.
  Future<void> add(Post post) => _addPost(post);

  void _show(List<Post> posts, String category, String show) {
    final visible = filterPosts(posts, category, show);
    emit(state.copyWith(
      status: visible.isEmpty ? PostsStatus.empty : PostsStatus.loaded,
      allPosts: posts,
      visiblePosts: visible,
      category: category,
      show: show,
      errorMessage: null,
    ));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

// Category and status filters apply together (teacher's `bloc_store` _filtered).
List<Post> filterPosts(List<Post> posts, String category, String show) {
  return posts.where((post) {
    final matchesCategory = category == kAll || post.category == category;
    final matchesStatus = show == kAll || post.status == show;
    return matchesCategory && matchesStatus;
  }).toList();
}
