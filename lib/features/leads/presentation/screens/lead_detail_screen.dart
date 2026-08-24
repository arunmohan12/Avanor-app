import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
        const SizedBox(height: 24),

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
}

class _LeadDetailRow extends StatelessWidget {
  const _LeadDetailRow({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.isEmpty) {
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
