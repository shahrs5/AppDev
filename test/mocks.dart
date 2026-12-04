// Pattern: teacher's `testing/test/mocks.dart` (Mock class + fixed test data).
import 'package:lost_found_cubit/lost_found/domain.dart';
import 'package:mocktail/mocktail.dart';

class MockPostRepository extends Mock implements PostRepository {}

const openPost = Post(
  id: 'p1',
  title: 'Student ID card',
  description: 'Found near the cafe',
  category: 'ID card',
  location: 'Cafe',
  type: 'found',
  status: 'open',
  ownerId: 'other',
);

const claimedPost = Post(
  id: 'p2',
  title: 'USB-C charger',
  description: 'White cable',
  category: 'Charger',
  location: 'Library',
  type: 'found',
  status: 'claimed',
  ownerId: 'other',
);

const myPost = Post(
  id: 'p3',
  title: 'Black umbrella',
  description: 'Lost after class',
  category: 'Umbrella',
  location: 'Room 5',
  type: 'lost',
  status: 'open',
  ownerId: 'me',
);

const mockPosts = [openPost, claimedPost, myPost];
