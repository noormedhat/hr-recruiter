import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/database/enums.dart';
import '../data/jobs_repository.dart';

final jobsRepositoryProvider = Provider<JobsRepository>(
  (ref) => LocalJobsRepository(ref.watch(databaseProvider)),
);

final candidateFilterJobsProvider = StreamProvider<List<JobWithStats>>(
  (ref) => ref.watch(jobsRepositoryProvider).watchJobs(),
);

enum JobsFilter { all, open, closed }

class JobsFilterNotifier extends Notifier<JobsFilter> {
  @override
  JobsFilter build() => JobsFilter.all;

  void select(JobsFilter filter) => state = filter;
}

final jobsFilterProvider = NotifierProvider<JobsFilterNotifier, JobsFilter>(
  JobsFilterNotifier.new,
);

final jobsListProvider = StreamProvider<List<JobWithStats>>((ref) {
  final status = switch (ref.watch(jobsFilterProvider)) {
    JobsFilter.all => null,
    JobsFilter.open => JobStatus.open,
    JobsFilter.closed => JobStatus.closed,
  };
  return ref.watch(jobsRepositoryProvider).watchJobs(status: status);
});
