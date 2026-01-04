import 'package:flutter/material.dart';
import '../models/thread_model.dart';

class ThreadCard extends StatelessWidget {
  final ThreadModel thread;
  final VoidCallback? onTap;

  const ThreadCard({super.key, required this.thread, this.onTap});

  @override
  Widget build(BuildContext context) {
    final prefix = thread.prefix.isNotEmpty ? '[${thread.prefix}] ' : '';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              CircleAvatar(
                radius: 20,
                backgroundImage:
                    (thread.avatarUrl != null && thread.avatarUrl!.isNotEmpty)
                    ? NetworkImage(thread.avatarUrl!)
                    : null,
                child: (thread.avatarUrl == null || thread.avatarUrl!.isEmpty)
                    ? const Icon(Icons.person)
                    : null,
              ),
              const SizedBox(width: 12),

              // Title + meta
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$prefix${thread.title}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          thread.isSticky
                              ? Icons.push_pin
                              : Icons.chat_bubble_outline,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'by ${thread.authorName}',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        _ChipInfo(
                          icon: Icons.forum,
                          label: '${thread.replyCount} replies',
                        ),
                        _ChipInfo(
                          icon: Icons.visibility,
                          label: '${thread.viewCount} views',
                        ),
                        if (thread.lastPostDate != null &&
                            thread.lastPostDate!.isNotEmpty)
                          _ChipInfo(
                            icon: Icons.access_time,
                            label: thread.lastPostDate!,
                          ),
                        if (thread.isLocked)
                          _ChipInfo(icon: Icons.lock, label: 'Locked'),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: Colors.grey[600]),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChipInfo extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ChipInfo({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
      ],
    );
  }
}
