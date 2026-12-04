// Pattern: teacher's `testing/test/product_card_golden_test.dart` (matchesGoldenFile)
// + `home_page_test.dart` (real bloc + mocked data source, BlocProvider.value).
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_found_cubit/lost_found/cubits.dart';
import 'package:lost_found_cubit/lost_found/screens.dart';
import 'package:lost_found_cubit/main.dart';
import 'package:mocktail/mocktail.dart';

import 'mocks.dart';

void main() {
  testWidgets('posts list, loaded state', (tester) async {
    final repo = MockPostRepository();
    when(() => repo.watchPosts()).thenAnswer((_) => Stream.value(mockPosts));
    final cubit = PostsCubit(repo)..load();
    addTearDown(cubit.close);
    await tester.pumpAndSettle();
    cubit.setShow('All'); // show open AND claimed in the screenshot

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: BlocProvider.value(value: cubit, child: const PostsPage(userId: 'me')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CLAIMED'), findsOneWidget);
    await expectLater(find.byType(PostsPage), matchesGoldenFile('goldens/posts_list.png'));
  });
}
