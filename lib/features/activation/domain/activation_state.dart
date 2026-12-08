class ActivationState {
  const ActivationState({
    required this.serverUrl,
    this.code = '',
    this.loading = false,
    this.error,
    this.step = 0,
    this.machineAlias = 'جهاز الكاشير',
  });

  final String serverUrl;
  final String code;
  final bool loading;
  final String? error;
  final int step;
  final String machineAlias;

  bool get canSubmit => code.trim().length >= 8 && !loading;

  ActivationState copyWith({
    String? serverUrl,
    String? code,
    bool? loading,
    String? error,
    int? step,
    String? machineAlias,
    bool clearError = false,
  }) =>
      ActivationState(
        serverUrl: serverUrl ?? this.serverUrl,
        code: code ?? this.code,
        loading: loading ?? this.loading,
        error: clearError ? null : (error ?? this.error),
        step: step ?? this.step,
        machineAlias: machineAlias ?? this.machineAlias,
      );
}
