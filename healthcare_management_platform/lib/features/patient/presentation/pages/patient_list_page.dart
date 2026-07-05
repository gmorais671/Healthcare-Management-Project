import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthcare_management_platform/features/patient/presentation/widgets/add_patient_dialog.dart';
import 'package:healthcare_management_platform/features/patient/presentation/widgets/patient_card.dart';
import 'package:healthcare_management_platform/presentation/blocs/auth/auth_bloc.dart';
import 'package:healthcare_management_platform/presentation/blocs/auth/auth_event.dart';
import '../providers/patient_notifier.dart';

class PatientListPage extends ConsumerWidget {
  const PatientListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patientsAsync = ref.watch(filteredPatientsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pacientes'),
        actions: [
          patientsAsync.isLoading
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Atualizar lista',
                  onPressed: () =>
                      ref.read(patientNotifierProvider.notifier).refresh(),
                ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: () => context.read<AuthBloc>().add(LogoutRequested()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const AddPatientDialog(),
        ),
        tooltip: 'Novo paciente',
        child: const Icon(Icons.person_add),
      ),
      body: patientsAsync.when(
        data: (patients) => RefreshIndicator(
          onRefresh: () =>
              ref.read(patientNotifierProvider.notifier).refresh(),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Buscar paciente...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    ref.read(patientSearchProvider.notifier).state = value;
                  },
                ), 
              ),
              Expanded(
                child: patients.isEmpty
                  ? const Center(child: Text('Nenhum paciente encontrado'))
                  : GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 400, 
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 100,
                      ),
                      itemCount: patients.length,
                      itemBuilder: (context, index) {
                        final patient = patients[index];
                        return PatientCard(patient: patient); 
                      },
                    ),
              ),
            ],
          ),
        ),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'Não foi possível carregar os pacientes.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tentar novamente'),
                  onPressed: () =>
                      ref.read(patientNotifierProvider.notifier).refresh(),
                ),
              ],
            ),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
