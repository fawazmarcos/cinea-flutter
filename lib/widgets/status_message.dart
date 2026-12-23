import 'package:flutter/material.dart';

import '../theme.dart';

class StatusMessage extends StatelessWidget {
  const StatusMessage(
    this.text, {
    super.key,
    this.icon = Icons.cloud_off_outlined,
    this.retry,
    this.action = 'Réessayer',
  });
  final String text;
  final IconData icon;
  final VoidCallback? retry;
  final String action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: muted, size: 36),
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        if (retry != null) ...[
          const SizedBox(height: 14),
          FilledButton(onPressed: retry, child: Text(action)),
        ],
      ],
    ),
  );
}
