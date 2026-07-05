import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthcare_management_platform/features/patient/domain/entities/consultation.dart';

enum ConsultationViewMode {
  history,
  detail,
  form,
  splitDetail,
}

class ConsultationUIState {
  final ConsultationViewMode mode;
  final Consultation? selected;

  const ConsultationUIState({
    this.mode = ConsultationViewMode.history,
    this.selected,
  });

  ConsultationUIState copyWith({
    ConsultationViewMode? mode,
    Consultation? selected,
    bool clearSelected = false,
  }) {
    return ConsultationUIState(
      mode: mode ?? this.mode,
      selected: clearSelected ? null : selected ?? this.selected,
    );
  }
}

class ConsultationController extends Notifier<ConsultationUIState> {
  @override
  ConsultationUIState build() => const ConsultationUIState(
    mode: ConsultationViewMode.form,
  );

  void selectConsultation(Consultation consultation, {bool isWide = false}) {
    state = state.copyWith(
      selected: consultation,
      mode: isWide ? ConsultationViewMode.splitDetail : ConsultationViewMode.detail,
    );
  }

  void startCreating({bool isWide = false}) {
    if (isWide && state.selected != null) {
      state = state.copyWith(mode: ConsultationViewMode.splitDetail);
    } else {
      state = state.copyWith(
        mode: ConsultationViewMode.form,
        clearSelected: true,
      );
    }
  }

  void closeComparison() {
    state = state.copyWith(
      mode: ConsultationViewMode.form,
      clearSelected: true,
    );
  }

  void goToHistory() {
    state = const ConsultationUIState();
  }
}

final consultationControllerProvider =
    NotifierProvider<ConsultationController, ConsultationUIState>(
  ConsultationController.new,
);
