part of 'staff_agent_cubit.dart';

/// Trois modes, une seule page : mêmes sections, mêmes blocs.
enum StaffAgentMode { create, view, edit }

/// Ce que l'écran annonce une fois, après un geste.
enum StaffAgentNotice {
  created,
  updated,

  /// « Enregistrer » sans rien avoir changé : rien n'est parti.
  unchanged,
  saveFailed,

  /// La fiche est écrite, son contrat ne l'est pas : la saisie est gardée.
  contractFailed,
  contractSaved,

  /// Un refus écarté : il ne partira plus.
  contractDiscarded,
}

/// Le brouillon d'une création précédente, et ce qu'il devient.
enum StaffDraftStatus { none, offered, restored }

class StaffAgentState extends Equatable {
  static const int stepCount = 4;

  /// « Poste & contrat ».
  static const int jobStep = 2;

  /// « Diplômes & pièces ».
  static const int documentsStep = 3;

  final StaffAgentMode mode;
  final StaffAgentRights rights;
  final StaffMemberDraft draft;

  /// La fiche telle qu'enregistrée — `null` tant qu'une création n'est pas
  /// enregistrée.
  final StaffMember? member;
  final int step;

  /// Étape la plus avancée atteinte (création : on n'avance qu'étape par
  /// étape).
  final int reached;

  /// Étapes dont on a déjà tenté de sortir : leurs erreurs s'affichent. Une
  /// erreur ne se montre jamais au premier regard.
  final Set<int> tried;
  final StaffDraftValidation validation;
  final bool saving;

  /// Les périodes de l'agent, montants compris ; vide sans `hr.pay.read`.
  final List<StaffContract> contracts;

  /// Le contrat en saisie — `null` en consultation, ou sans le droit.
  final StaffContractDraft? contract;

  /// Ce contrat tel que la page l'a ouvert.
  final StaffContractDraft openingContract;
  final StaffDraftStatus draftStatus;

  /// La dernière annonce et son rang : deux annonces identiques de suite se
  /// disent chacune.
  final StaffAgentNotice? notice;
  final int noticeSeq;
  final Failure? failure;

  const StaffAgentState({
    required this.mode,
    required this.rights,
    required this.draft,
    required this.validation,
    this.member,
    this.step = 0,
    this.reached = 0,
    this.tried = const {},
    this.saving = false,
    this.contracts = const [],
    this.contract,
    this.openingContract = const StaffContractDraft(),
    this.draftStatus = StaffDraftStatus.none,
    this.notice,
    this.noticeSeq = 0,
    this.failure,
  });

  bool get isCreating => mode == StaffAgentMode.create;
  bool get isEditable => mode != StaffAgentMode.view;
  bool get isLastStep => step == stepCount - 1;

  /// Les champs de la fiche se saisissent-ils ?
  bool get isProfileEditable => isEditable && rights.profile;

  /// « Modifier le profil » : la fiche, le contrat, ou les deux.
  bool get canEdit =>
      member != null &&
      (rights.profile ||
          rights.canWriteContract(hasContract: member!.contracts.isNotEmpty));

  /// Ce que l'enregistrement fera du contrat d'un agent existant.
  StaffContractChange get contractChange {
    final contract = this.contract;
    if (contract == null) return const NoStaffContractChange();
    if (isCreating) return const NewStaffContractPeriod();
    return StaffContractChanges.decide(
      draft: contract,
      opening: openingContract,
      contracts: contracts,
    );
  }

  /// Les refus du contrat : en création, il est exigé ; en modification, il
  /// n'est jugé que s'il a changé.
  Map<StaffContractField, StaffContractError> get contractErrors {
    final contract = this.contract;
    if (contract == null) return const {};
    final change = contractChange;
    return change is NoStaffContractChange
        ? const {}
        : StaffContractValidator.validate(
            StaffContractChanges.submitted(contract, change),
          );
  }

  /// La fiche part-elle à l'enregistrement ? Une fiche refusée repart même
  /// inchangée : c'est ainsi qu'on la renvoie.
  bool get writesProfile {
    if (!rights.profile) return false;
    final member = this.member;
    return member == null ||
        member.syncState == RecordSyncState.failed ||
        draft != StaffMemberDraft.of(member);
  }

  /// Les refus de la fiche ; aucun tant qu'elle ne part pas : une fiche
  /// ancienne, incomplète, ne doit pas retenir un simple contrat.
  Map<StaffField, StaffFieldError> get profileErrors =>
      isEditable && writesProfile ? validation.errors : const {};

  int errorCountOf(int step) =>
      profileErrors.keys.where((field) => field.step == step).length +
      (step == jobStep ? contractErrors.length : 0);

  bool stepHasErrors(int step) => errorCountOf(step) > 0;

  /// Les erreurs à montrer : celles des étapes déjà tentées seulement.
  Map<StaffField, StaffFieldError> get visibleErrors => {
    for (final entry in profileErrors.entries)
      if (tried.contains(entry.key.step)) entry.key: entry.value,
  };

  Map<StaffContractField, StaffContractError> get visibleContractErrors =>
      tried.contains(jobStep) ? contractErrors : const {};

  Set<int> get visibleErrorSteps => {
    for (final step in tried)
      if (stepHasErrors(step)) step,
  };

  /// Les champs encore en faute, dans les étapes déjà tentées.
  int get visibleErrorCount =>
      tried.fold(0, (total, step) => total + errorCountOf(step));

  /// Le statut que la page montre : celui en saisie, sinon celui de la fiche.
  StaffContractKind? kindAt(String today) =>
      contract?.kind ??
      StaffContractTimeline.currentAt(
        member?.contracts ?? const [],
        today,
      )?.kind;

  StaffAgentState copyWith({
    StaffAgentMode? mode,
    StaffMemberDraft? draft,
    StaffMember? member,
    int? step,
    int? reached,
    Set<int>? tried,
    StaffDraftValidation? validation,
    bool? saving,
    List<StaffContract>? contracts,
    StaffContractDraft? Function()? contract,
    StaffContractDraft? openingContract,
    StaffDraftStatus? draftStatus,
    StaffAgentNotice? notice,
    Failure? failure,
  }) => StaffAgentState(
    mode: mode ?? this.mode,
    rights: rights,
    draft: draft ?? this.draft,
    member: member ?? this.member,
    step: step ?? this.step,
    reached: reached ?? this.reached,
    tried: tried ?? this.tried,
    validation: validation ?? this.validation,
    saving: saving ?? this.saving,
    contracts: contracts ?? this.contracts,
    contract: contract == null ? this.contract : contract(),
    openingContract: openingContract ?? this.openingContract,
    draftStatus: draftStatus ?? this.draftStatus,
    notice: notice ?? this.notice,
    noticeSeq: notice == null ? noticeSeq : noticeSeq + 1,
    failure: notice == null ? this.failure : failure,
  );

  @override
  List<Object?> get props => [
    mode,
    rights,
    draft,
    member,
    step,
    reached,
    tried,
    validation,
    saving,
    contracts,
    contract,
    openingContract,
    draftStatus,
    notice,
    noticeSeq,
    failure,
  ];
}
