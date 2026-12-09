import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/enums.dart';
import '../../jobs/presentation/jobs_controller.dart';
import '../data/candidates_repository.dart';

final candidatesRepositoryProvider = Provider<CandidatesRepository>(
  (ref) => LocalCandidatesRepository(ref.watch(databaseProvider)),
);

class CandidatesSearchNotifier extends Notifier<String> {
  Timer? _pending;

  @override
  String build() {
    ref.onDispose(() => _pending?.cancel());
    return '';
  }

  void update(String query) {
    _pending?.cancel();
    final text = query.trim();
    if (text == state) return;
    if (text.isEmpty) {
      state = '';
      return;
    }
    _pending = Timer(const Duration(milliseconds: 160), () => state = text);
  }
}

final candidatesSearchProvider =
    NotifierProvider<CandidatesSearchNotifier, String>(
      CandidatesSearchNotifier.new,
    );

class CandidatesSourceFilterNotifier extends Notifier<CandidateSource?> {
  @override
  CandidateSource? build() => null;

  void select(CandidateSource? source) => state = source;
}

final candidatesSourceFilterProvider =
    NotifierProvider<CandidatesSourceFilterNotifier, CandidateSource?>(
      CandidatesSourceFilterNotifier.new,
    );

final candidatesListProvider = StreamProvider<List<Candidate>>((ref) {
  final query = ref.watch(candidatesSearchProvider);
  final source = ref.watch(candidatesSourceFilterProvider);
  final filter = ref.watch(activeCandidateApplicationFilterProvider);
  return ref
      .watch(candidatesRepositoryProvider)
      .watchCandidates(
        query: query,
        source: source,
        jobId: filter.jobId,
        stage: filter.stage,
      );
});

final activeCandidateApplicationFilterProvider =
    Provider<CandidateApplicationFilter>((ref) {
      final filter = ref.watch(candidateApplicationFilterProvider);
      final jobs = ref.watch(candidateFilterJobsProvider).value;
      if (filter.jobId != null &&
          jobs != null &&
          !jobs.any((item) => item.job.id == filter.jobId)) {
        return (jobId: null, stage: filter.stage);
      }
      return filter;
    });

typedef CandidateApplicationFilter = ({int? jobId, ApplicationStage? stage});

class CandidateApplicationFilterNotifier
    extends Notifier<CandidateApplicationFilter> {
  @override
  CandidateApplicationFilter build() => (jobId: null, stage: null);

  void selectJob(int? jobId) => state = (jobId: jobId, stage: state.stage);
  void selectStage(ApplicationStage? stage) =>
      state = (jobId: state.jobId, stage: stage);
}

final candidateApplicationFilterProvider =
    NotifierProvider<
      CandidateApplicationFilterNotifier,
      CandidateApplicationFilter
    >(CandidateApplicationFilterNotifier.new);

final candidateDetailProvider = StreamProvider.autoDispose
    .family<Candidate?, int>(
      (ref, id) => ref.watch(candidatesRepositoryProvider).watchById(id),
    );

final candidateApplicationsProvider = StreamProvider.autoDispose
    .family<List<CandidateApplication>, int>(
      (ref, id) =>
          ref.watch(candidatesRepositoryProvider).watchApplications(id),
    );
