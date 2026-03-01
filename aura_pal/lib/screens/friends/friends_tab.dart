import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import 'friend_detail_screen.dart';
import 'add_friend_screen.dart';
import 'my_invite_screen.dart';

class FriendsTab extends ConsumerWidget {
  const FriendsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final friendsState = ref.watch(friendsProvider);
    final user = ref.watch(userProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code),
            tooltip: 'My Invite Code',
            onPressed: () {
              if (user != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MyInviteScreen(user: user),
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_add),
            tooltip: 'Add Friend',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddFriendScreen()),
            ),
          ),
        ],
      ),
      body: friendsState.friends.isEmpty
          ? _buildEmptyState(context, ref, theme)
          : _buildFriendList(context, friendsState.friends, theme),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref, ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No friends yet',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add friends to compare auras and check compatibility!',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddFriendScreen()),
              ),
              icon: const Icon(Icons.person_add),
              label: const Text('Add a Friend'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                ref.read(friendsProvider.notifier).addMockFriends();
              },
              child: const Text('Load Demo Friends'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFriendList(
      BuildContext context, List<FriendProfile> friends, ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: friends.length,
      itemBuilder: (context, index) {
        final friend = friends[index];
        return _FriendTile(friend: friend);
      },
    );
  }
}

class _FriendTile extends StatelessWidget {
  final FriendProfile friend;

  const _FriendTile({required this.friend});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = friend.latestSharedSummary;

    Color dotColor = theme.colorScheme.outline;
    if (summary?.auraHexColor != null) {
      try {
        final hex = summary!.auraHexColor!.replaceFirst('#', '');
        dotColor = Color(int.parse('FF$hex', radix: 16));
      } catch (_) {}
    }

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: dotColor.withOpacity(0.2),
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
            ),
          ),
        ),
        title: Text(friend.displayName),
        subtitle: summary?.horoscopeSnippet != null
            ? Text(
                summary!.horoscopeSnippet!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        trailing: friend.compatibilityScore != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${friend.compatibilityScore}%',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              )
            : null,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FriendDetailScreen(friend: friend),
          ),
        ),
      ),
    );
  }
}
