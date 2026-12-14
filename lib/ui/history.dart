import 'package:chat_gpt/controllers/history_controller.dart';
import 'package:chat_gpt/main.dart';
import 'package:chat_gpt/utils/signal_consumer.dart';

class HistoryDrawer extends SignalConsumer {
  const HistoryDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final historyController = historyControllerProvider(context);
    final theme = Theme.of(context);
    final chats = historyController.chatList.toList();
    final selected = historyController.selectedChat;

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(
                      Icons.auto_awesome,
                      size: 20,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Copilot',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Chat history',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // New chat
            ListTile(
              dense: true,
              leading: Icon(
                Icons.add_comment_outlined,
                color: theme.colorScheme.primary,
              ),
              title: const Text('New chat'),
              onTap: () {
                historyController.startNewChat();
                Scaffold.of(context).closeDrawer();
              },
            ),
            const SizedBox(height: 4),

            // Section label
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 8, 16, 4),
              child: Text(
                'RECENT',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            // Chat list
            Expanded(
              child: chats.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No conversations yet',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      itemCount: chats.length,
                      itemBuilder: (context, index) {
                        final chat = chats[index];
                        final isSelected = chat.id == selected?.id;
                        return ListTile(
                          dense: true,
                          selected: isSelected,
                          leading: Icon(
                            isSelected
                                ? Icons.chat_bubble
                                : Icons.chat_bubble_outline,
                            size: 20,
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurface.withValues(
                                    alpha: 0.6,
                                  ),
                          ),
                          title: Text(
                            chat.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: isSelected
                                ? const TextStyle(fontWeight: FontWeight.w600)
                                : null,
                          ),
                          trailing: isSelected
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 20,
                                  ),
                                  onPressed: () =>
                                      historyController.deleteChat(chat),
                                )
                              : null,
                          onTap: () {
                            historyController.selectChat(chat);
                            Scaffold.of(context).closeDrawer();
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
