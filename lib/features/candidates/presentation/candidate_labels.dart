import '../../../core/database/enums.dart';

extension CandidateSourceLabel on CandidateSource {
  String get label => switch (this) {
    CandidateSource.linkedin => 'LinkedIn',
    CandidateSource.companyWebsite => 'Company website',
    CandidateSource.referral => 'Internal referral',
    CandidateSource.other => 'Other',
  };
}

extension ApplicationStageLabel on ApplicationStage {
  String get label => switch (this) {
    ApplicationStage.applied => 'Applied',
    ApplicationStage.screening => 'Screening',
    ApplicationStage.interview => 'Interview',
    ApplicationStage.offer => 'Offer',
    ApplicationStage.hired => 'Accepted',
    ApplicationStage.rejected => 'Rejected',
  };
}
