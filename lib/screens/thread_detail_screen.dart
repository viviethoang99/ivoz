import 'package:flutter/material.dart';

class ThreadDetailScreen extends StatelessWidget {
  final String threadUrl;
  final String threadTitle;

  const ThreadDetailScreen({
    super.key,
    required this.threadUrl,
    required this.threadTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(threadTitle)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thread Detail',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'URL: $threadUrl',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            const Text(
              'Content loading to be implemented…',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                // TODO: Implement actual content fetching or webview.
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Opening detail soon…')),
                );
              },
              icon: const Icon(Icons.open_in_new),
              label: const Text('Open'),
            ),
          ],
        ),
      ),
    );
  }
}
