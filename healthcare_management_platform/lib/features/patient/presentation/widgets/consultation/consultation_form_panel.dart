import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthcare_management_platform/features/patient/di/patient_providers.dart';
import 'package:healthcare_management_platform/features/patient/presentation/widgets/consultation/background_summary.dart';
import 'package:healthcare_management_platform/features/patient/presentation/widgets/consultation/edit_backgrounds_modal.dart';

class ConsultationFormPanel extends ConsumerStatefulWidget {
  final String patientId;

  const ConsultationFormPanel({super.key, required this.patientId});

  @override
  ConsumerState<ConsultationFormPanel> createState() => _ConsultationFormPanelState();
}

class _ConsultationFormPanelState extends ConsumerState<ConsultationFormPanel> {
  final _hmaController = TextEditingController();
  final _conductController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _hmaController.dispose();
    _conductController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final patientAsync = ref.watch(patientDetailProvider(widget.patientId));
    final theme = Theme.of(context);

    return patientAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Erro: $e')),
      data: (patient) => Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nova Consulta', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 20),

              _buildBackgroundSimpleHeader(patient.background),
              BackgroundSummary(
                backgrounds: patient.background,
                onEdit: () => showDialog(
                  context: context,
                  builder: (_) => EditBackgroundsModal(
                    patientId: widget.patientId,
                    initialBackgrounds: patient.background,
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              _buildSectionTitle('Histórico da Moléstia Atual (HMA)', theme),
              TextFormField(
                controller: _hmaController,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Descreva a evolução do paciente...',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'HMA é obrigatório' : null,
              ),
              const SizedBox(height: 24),

              _buildSectionTitle('Conduta', theme),
              TextFormField(
                controller: _conductController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Ações tomadas nesta consulta...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  child: const Text('REGISTRAR CONSULTA'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildBackgroundSimpleHeader(dynamic backgrounds) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Os antecedentes atuais serão salvos como um retrato desta consulta.',
              style: TextStyle(fontSize: 13, color: Colors.blueGrey),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final repository = ref.read(patientRepositoryProvider);
      await repository.createConsultation(
        patientId: widget.patientId,
        hma: _hmaController.text.trim(),
        conduct: _conductController.text.trim(),
      );

      ref.invalidate(patientDetailProvider(widget.patientId));

      _hmaController.clear();
      _conductController.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Consulta registrada com sucesso!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar consulta: $e')),
        );
      }
    }
  }
}
