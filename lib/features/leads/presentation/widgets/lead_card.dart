import 'package:flutter/material.dart';

import '../../data/models/lead.dart';

class LeadCard extends StatelessWidget {
  const LeadCard({required this.lead, required this.onTap, super.key});

  final Lead lead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final projectName =
        lead.property?.name ?? lead.developer?.name ?? 'General enquiry';

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(16),
        title: Text(lead.name, style: theme.textTheme.titleMedium),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(projectName),
              if (lead.phone != null && lead.phone!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(lead.phone!),
                ),
              if (lead.source != null && lead.source!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Source: ${lead.source}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
