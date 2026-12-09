import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../jobs/presentation/jobs_controller.dart';
import '../data/pipeline_repository.dart';

final pipelineRepositoryProvider = Provider<PipelineRepository>(
  (ref) => LocalPipelineRepository(ref.watch(databaseProvider)),
);

final jobPipelineProvider = StreamProvider.autoDispose
    .family<List<PipelineEntry>, int>(
      (ref, jobId) =>
          ref.watch(pipelineRepositoryProvider).watchJobPipeline(jobId),
    );

final jobDetailProvider = FutureProvider.autoDispose.family<Job?, int>(
  (ref, id) => ref.watch(jobsRepositoryProvider).findById(id),
);
