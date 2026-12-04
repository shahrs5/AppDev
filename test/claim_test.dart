// Pattern: teacher's `testing/test/product_bloc_test.dart`
// (mocktail when/verify/verifyNever, Arrange-Act-Assert, expectLater + emitsThrough).
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_found_cubit/lost_found/cubits.dart';
import 'package:lost_found_cubit/lost_found/domain.dart';
import 'package:mocktail/mocktail.dart';

import 'mocks.dart';

void main() {
  late MockPostRepository repo;

  setUp(() => repo = MockPostRepository());

  group('ClaimPost use case', () {
    test('claims an open post', () async {
      // Arrange
      when(() => repo.claimPost('p1', 'me')).thenAnswer((_) async {});
      // Act
      await ClaimPost(repo)(openPost, 'me');
      // Assert
      verify(() => repo.claimPost('p1', 'me')).called(1);
    });

    test('rejects an already-claimed post', () async {
      Object? error;
      try {
        await ClaimPost(repo)(claimedPost, 'me');
      } catch (e) {
        error = e;
      }
      expect(error, const AlreadyClaimedFailure());
      verifyNever(() => repo.claimPost('p2', 'me')); // never reached Firestore
    });

    test('rejects claiming your own post', () async {
      Object? error;
      try {
        await ClaimPost(repo)(myPost, 'me');
      } catch (e) {
        error = e;
      }
      expect(error, const OwnPostFailure());
    });

    test('rejects when another student claimed it first (transaction)', () async {
      when(() => repo.claimPost('p1', 'me')).thenThrow(const AlreadyClaimedFailure());
      Object? error;
      try {
        await ClaimPost(repo)(openPost, 'me');
      } catch (e) {
        error = e;
      }
      expect(error, const AlreadyClaimedFailure());
    });
  });

  group('PostsCubit', () {
    test('load shows open posts, then filters by category', () async {
      when(() => repo.watchPosts()).thenAnswer((_) => Stream.value(mockPosts));
      final cubit = PostsCubit(repo);

      cubit.load();
      await expectLater(
        cubit.stream,
        emitsThrough(predicate<PostsState>((s) =>
            s.status == PostsStatus.loaded && s.visiblePosts.length == 2)),
      );

      cubit.setCategory('Umbrella');
      expect(cubit.state.visiblePosts, [myPost]);

      cubit.setCategory('Water bottle');
      expect(cubit.state.status, PostsStatus.empty);
      await cubit.close();
    });

    test('stream error shows the error state', () async {
      when(() => repo.watchPosts()).thenAnswer((_) => Stream.error('offline'));
      final cubit = PostsCubit(repo);

      cubit.load();
      await expectLater(
        cubit.stream,
        emitsThrough(predicate<PostsState>((s) => s.status == PostsStatus.error)),
      );
      await cubit.close();
    });

    test('claim on an already-claimed post is rejected', () async {
      final cubit = PostsCubit(repo);
      Object? error;
      try {
        await cubit.claim(claimedPost, 'me');
      } catch (e) {
        error = e;
      }
      expect(error, const AlreadyClaimedFailure());
      await cubit.close();
    });
  });
}
