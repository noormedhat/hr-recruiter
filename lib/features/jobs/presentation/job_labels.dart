import '../../../core/database/enums.dart';

extension WorkTypeLabel on WorkType {
  String get label => switch (this) {
        WorkType.fullTime => 'Full time',
        WorkType.remote => 'Remote',
        WorkType.hybrid => 'Hybrid',
      };
}

extension JobStatusLabel on JobStatus {
  String get label => switch (this) {
        JobStatus.open => 'Open',
        JobStatus.closed => 'Closed',
      };
}