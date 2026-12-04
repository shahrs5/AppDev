// PRESENTATION LAYER: screens.
// Pattern: teacher's `bloc_store` (BlocBuilder, context.read, BlocProvider.value on push)
// + teacher's `bloc` posts_page (switch on state, retry button)
// + your midterm (try/catch around a repo call -> SnackBar, `mounted` check).
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubits.dart';
import 'domain.dart';

// ---------------- Login ----------------

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: _password,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            if (state.errorMessage != null)
              Text(state.errorMessage!, style: const TextStyle(color: Colors.red)),
            if (state.isLoading)
              const Center(child: CircularProgressIndicator())
            else ...[
              FilledButton(
                onPressed: () =>
                    context.read<AuthCubit>().signIn(_email.text, _password.text),
                child: const Text('Log in'),
              ),
              TextButton(
                onPressed: () =>
                    context.read<AuthCubit>().signUp(_email.text, _password.text),
                child: const Text('Create account'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------- Posts list ----------------

class PostsPage extends StatelessWidget {
  const PostsPage({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lost & Found'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthCubit>().signOut(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        // Give the new page the SAME cubit (BlocProvider.value).
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: context.read<PostsCubit>(),
              child: NewPostPage(userId: userId),
            ),
          ),
        ),
      ),
      body: BlocBuilder<PostsCubit, PostsState>(
        builder: (context, state) => Column(
          children: [
            Row(
              children: [
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: state.category,
                  onChanged: (v) => context.read<PostsCubit>().setCategory(v ?? kAll),
                  items: [
                    for (final c in [kAll, ...categories])
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: state.show,
                  onChanged: (v) => context.read<PostsCubit>().setShow(v ?? kAll),
                  items: const [
                    DropdownMenuItem(value: 'open', child: Text('Open')),
                    DropdownMenuItem(value: 'claimed', child: Text('Claimed')),
                    DropdownMenuItem(value: kAll, child: Text('Any status')),
                  ],
                ),
              ],
            ),
            Expanded(
              child: switch (state.status) {
                PostsStatus.loading => const Center(child: CircularProgressIndicator()),
                PostsStatus.error => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Could not load posts:\n${state.errorMessage}',
                            textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => context.read<PostsCubit>().load(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                PostsStatus.empty => const Center(child: Text('No posts')),
                PostsStatus.loaded => ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: state.visiblePosts.length,
                    itemBuilder: (context, index) =>
                        PostTile(post: state.visiblePosts[index], userId: userId),
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class PostTile extends StatelessWidget {
  const PostTile({super.key, required this.post, required this.userId});

  final Post post;
  final String userId;

  Future<void> _claim(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<PostsCubit>().claim(post, userId);
      messenger.showSnackBar(SnackBar(content: Text('Claimed "${post.title}"')));
    } on Failure catch (failure) {
      messenger.showSnackBar(
        SnackBar(content: Text(failure.message), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget trailing;
    if (post.isClaimed) {
      trailing = const Text('CLAIMED', style: TextStyle(color: Colors.grey));
    } else if (post.ownerId == userId) {
      trailing = const Text('Your post');
    } else {
      trailing = FilledButton(onPressed: () => _claim(context), child: const Text('Claim'));
    }

    return Card(
      // Claimed posts are grey so they look different from open ones.
      color: post.isClaimed ? Colors.grey.shade300 : null,
      child: ListTile(
        title: Text('${post.type.toUpperCase()}: ${post.title}'),
        subtitle: Text('${post.category} · ${post.location}\n${post.description}'),
        isThreeLine: true,
        trailing: trailing,
      ),
    );
  }
}

// ---------------- New post form ----------------

class NewPostPage extends StatefulWidget {
  const NewPostPage({super.key, required this.userId});

  final String userId;

  @override
  State<NewPostPage> createState() => _NewPostPageState();
}

class _NewPostPageState extends State<NewPostPage> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  String _category = categories.first;
  String _type = 'lost';

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    try {
      await context.read<PostsCubit>().add(Post(
            id: '',
            title: _title.text,
            description: _description.text,
            category: _category,
            location: _location.text,
            type: _type,
            status: 'open',
            ownerId: widget.userId,
          ));
      if (!mounted) return;
      Navigator.pop(context);
    } on Failure catch (failure) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post an item')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButton<String>(
            value: _type,
            onChanged: (v) => setState(() => _type = v!),
            items: const [
              DropdownMenuItem(value: 'lost', child: Text('Lost')),
              DropdownMenuItem(value: 'found', child: Text('Found')),
            ],
          ),
          TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title')),
          TextField(
            controller: _description,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          TextField(
            controller: _location,
            decoration: const InputDecoration(labelText: 'Location'),
          ),
          DropdownButton<String>(
            value: _category,
            onChanged: (v) => setState(() => _category = v!),
            items: [
              for (final c in categories) DropdownMenuItem(value: c, child: Text(c)),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _submit, child: const Text('Submit')),
        ],
      ),
    );
  }
}
