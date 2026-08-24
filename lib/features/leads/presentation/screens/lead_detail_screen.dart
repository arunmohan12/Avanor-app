import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/launcher/external_launcher.dart';
import '../view_models/lead_detail_view_model.dart';

class LeadDetailScreen extends StatelessWidget {
  const LeadDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<LeadDetailViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Lead Details')),
      body: _buildBody(context, viewModel),
    );
  }

  Widget _buildBody(BuildContext context, LeadDetailViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(viewModel.errorMessage!, textAlign: TextAlign.center),
        ),
      );
    }

    final lead = viewModel.lead;

    if (lead == null) {
      return const Center(child: Text('Lead not found'));
    }

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(lead.name, style: Theme.of(context).textTheme.headlineSmall),

        if (_hasValue(lead.phone) || _hasValue(lead.email)) ...[
          const SizedBox(height: 20),
          _LeadContactActions(phone: lead.phone, email: lead.email),
        ],

        const SizedBox(height: 32),

        _LeadDetailRow(label: 'Phone', value: lead.phone),
        _LeadDetailRow(label: 'Email', value: lead.email),
        _LeadDetailRow(label: 'Property', value: lead.property?.name),
        _LeadDetailRow(label: 'Developer', value: lead.developer?.name),
        _LeadDetailRow(label: 'Budget', value: lead.budget),
        _LeadDetailRow(label: 'Source', value: lead.source),
        _LeadDetailRow(label: 'Message', value: lead.message),
        _LeadDetailRow(label: 'Page', value: lead.pageUrl),
      ],
    );
  }

  bool _hasValue(String? value) {
    return value != null && value.trim().isNotEmpty;
  }
}

class _LeadContactActions extends StatelessWidget {
  const _LeadContactActions({required this.phone, required this.email});

  final String? phone;
  final String? email;

  @override
  Widget build(BuildContext context) {
    final launcher = context.read<ExternalLauncher>();

    final hasPhone = phone != null && phone!.trim().isNotEmpty;
    final hasEmail = email != null && email!.trim().isNotEmpty;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        if (hasPhone)
          FilledButton.icon(
            onPressed: () async {
              final opened = await launcher.call(phone!);

              if (!opened && context.mounted) {
                _showError(context, 'Unable to open phone app.');
              }
            },
            icon: const Icon(Icons.call_outlined),
            label: const Text('Call'),
          ),

        if (hasPhone)
          OutlinedButton.icon(
            onPressed: () async {
              final opened = await launcher.whatsapp(phone!);

              if (!opened && context.mounted) {
                _showError(context, 'Unable to open WhatsApp.');
              }
            },
            icon: const Icon(Icons.chat_outlined),
            label: const Text('WhatsApp'),
          ),

        if (hasEmail)
          OutlinedButton.icon(
            onPressed: () async {
              final opened = await launcher.email(email!);

              if (!opened && context.mounted) {
                _showError(context, 'Unable to open email app.');
              }
            },
            icon: const Icon(Icons.email_outlined),
            label: const Text('Email'),
          ),
      ],
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _LeadDetailRow extends StatelessWidget {
  const _LeadDetailRow({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(value!),
        ],
      ),
    );
  }
}
