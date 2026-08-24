import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/launcher/external_launcher.dart';
import '../view_models/lead_detail_view_model.dart';
import '../../data/models/lead.dart';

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
        _LeadCrmEditor(lead: lead, viewModel: viewModel),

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

class _LeadCrmEditor extends StatefulWidget {
  const _LeadCrmEditor({required this.lead, required this.viewModel});

  final Lead lead;
  final LeadDetailViewModel viewModel;

  @override
  State<_LeadCrmEditor> createState() => _LeadCrmEditorState();
}

class _LeadCrmEditorState extends State<_LeadCrmEditor> {
  late final TextEditingController _messageController;

  late LeadStatus _status;

  @override
  void initState() {
    super.initState();

    _status = widget.lead.status;

    _messageController = TextEditingController(text: widget.lead.message ?? '');
  }

  @override
  void didUpdateWidget(covariant _LeadCrmEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.lead.updatedAt != widget.lead.updatedAt) {
      _status = widget.lead.status;

      _messageController.text = widget.lead.message ?? '';
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Lead Management', style: Theme.of(context).textTheme.titleMedium),

        const SizedBox(height: 16),

        DropdownButtonFormField<LeadStatus>(
          initialValue: _status,
          decoration: const InputDecoration(
            labelText: 'Status',
            border: OutlineInputBorder(),
          ),
          items: LeadStatus.values.map((status) {
            return DropdownMenuItem(value: status, child: Text(status.label));
          }).toList(),
          onChanged: widget.viewModel.isSaving
              ? null
              : (status) {
                  if (status == null) {
                    return;
                  }

                  setState(() {
                    _status = status;
                  });
                },
        ),

        const SizedBox(height: 16),

        TextField(
          controller: _messageController,
          enabled: !widget.viewModel.isSaving,
          minLines: 4,
          maxLines: 8,
          maxLength: 5000,
          decoration: const InputDecoration(
            labelText: 'Note',
            hintText: 'Add notes about this lead...',
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 8),

        FilledButton(
          onPressed: widget.viewModel.isSaving ? null : _save,
          child: widget.viewModel.isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save Changes'),
        ),
      ],
    );
  }

  Future<void> _save() async {
    final success = await widget.viewModel.save(
      status: _status,
      message: _messageController.text,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lead updated successfully.')),
      );

      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.viewModel.errorMessage ?? 'Unable to update lead.',
        ),
      ),
    );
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
