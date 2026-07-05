import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthcare_management_platform/features/patient/di/patient_providers.dart';
import 'package:healthcare_management_platform/features/patient/presentation/providers/consultation_controller.dart';
import 'package:healthcare_management_platform/features/patient/presentation/widgets/consultation/consultation_history_panel.dart';
import 'package:healthcare_management_platform/features/patient/presentation/widgets/consultation/consultation_detail_panel.dart';
import 'package:healthcare_management_platform/features/patient/presentation/widgets/consultation/consultation_form_panel.dart';

class PatientDetailPage extends ConsumerWidget {
  final String patientId;

  const PatientDetailPage({super.key, required this.patientId});

  static const double _wideBreakpoint = 768;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patientAsync = ref.watch(patientDetailProvider(patientId));
    final uiState = ref.watch(consultationControllerProvider);
    final controller = ref.read(consultationControllerProvider.notifier);

    final isWide = MediaQuery.sizeOf(context).width >= _wideBreakpoint;

    return patientAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Erro ao carregar paciente: $e')),
      ),
      data: (patient) => Scaffold(
        appBar: AppBar(
          title: Text(patient.name),
          leading: !isWide && uiState.mode != ConsultationViewMode.history
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: controller.goToHistory,
                )
              : null,
        ),
        body: isWide
            ? _WideLayout(
                patientId: patientId,
                uiState: uiState,
                controller: controller,
                isWide: isWide,
              )
            : _NarrowLayout(
                patientId: patientId,
                uiState: uiState,
                controller: controller,
                isWide: isWide,
              ),
      ),
    );
  }
}

class _WideLayout extends StatelessWidget {
  final String patientId;
  final ConsultationUIState uiState;
  final ConsultationController controller;
  final bool isWide;

  const _WideLayout({
    required this.patientId,
    required this.uiState,
    required this.controller,
    required this.isWide,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ConsultationFormPanel(patientId: patientId),
        ),
        if (uiState.mode == ConsultationViewMode.splitDetail && uiState.selected != null) ...[
          const VerticalDivider(width: 1),
          Expanded(
            child: ConsultationDetailPanel(
              consultation: uiState.selected!,
              onClose: controller.closeComparison,
            ),
          ),
        ],
        const VerticalDivider(width: 1),
        SizedBox(
          width: 220,
          child: ConsultationHistoryPanel(
            patientId: patientId,
            onSelect: (c) => controller.selectConsultation(c, isWide: isWide),
          ),
        ),
      ],
    );
  }
}

class _NarrowLayout extends StatelessWidget {
  final String patientId;
  final ConsultationUIState uiState;
  final ConsultationController controller;
  final bool isWide;

  const _NarrowLayout({
    required this.patientId,
    required this.uiState,
    required this.controller,
    required this.isWide,
  });

  @override
  Widget build(BuildContext context) => switch (uiState.mode) {
        ConsultationViewMode.history => ConsultationHistoryPanel(
            patientId: patientId,
            onSelect: (c) => controller.selectConsultation(c, isWide: isWide),
          ),
        ConsultationViewMode.detail => ConsultationDetailPanel(
            consultation: uiState.selected!,
          ),
        ConsultationViewMode.form => ConsultationFormPanel(
            patientId: patientId,
          ),
        _ => const _EmptyPanel(),
      };
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Selecione uma consulta ou inicie uma nova.',
        style: TextStyle(color: Colors.grey),
      ),
    );
  }
}
