import 'package:drift/drift.dart';

import 'enums.dart';

@DataClassName('User')
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fullName => text().withLength(min: 1, max: 100)();
  TextColumn get email => text().unique()();
  TextColumn get passwordHash => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('Job')
class Jobs extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  IntColumn get createdBy => integer().references(Users, #id)();
  TextColumn get title => text().withLength(min: 1, max: 150)();
  TextColumn get department => text()();
  TextColumn get workType => textEnum<WorkType>()();
  TextColumn get description => text()();
  TextColumn get status =>
      textEnum<JobStatus>().clientDefault(() => JobStatus.open.name)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('Candidate')
class Candidates extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  TextColumn get fullName => text().withLength(min: 1, max: 100)();
  TextColumn get email => text().unique()();
  TextColumn get phone => text().nullable()();
  TextColumn get currentTitle => text().nullable()();
  TextColumn get resumeFile => text().nullable()();

  /// Skills stored as a comma-separated string, e.g. "Flutter,Dart,SQL".
  TextColumn get skills => text().withDefault(const Constant(''))();
  TextColumn get resumeUrl => text().nullable()();
  TextColumn get source => textEnum<CandidateSource>()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('Application')
class Applications extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get jobId =>
      integer().references(Jobs, #id, onDelete: KeyAction.cascade)();
  IntColumn get candidateId =>
      integer().references(Candidates, #id, onDelete: KeyAction.cascade)();
  TextColumn get stage => textEnum<ApplicationStage>().clientDefault(
    () => ApplicationStage.applied.name,
  )();

  /// Overall rating from 1 to 5. Null means not rated yet.
  // ignore: recursive_getters
  // ignore: recursive_getters
  IntColumn get rating =>
      // ignore: recursive_getters
      integer().nullable().check(rating.isBetweenValues(1, 5))();
  DateTimeColumn get appliedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get hiredAt => dateTime().nullable()();
  TextColumn get commissionCurrency => text().nullable()();
  IntColumn get commissionMinor => integer().nullable()();
  IntColumn get commissionBasisPoints => integer().nullable()();
  IntColumn get offerSalaryMinor => integer().nullable()();
  DateTimeColumn get commissionPaidAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  /// A candidate can apply to a job only once.
  @override
  List<Set<Column>> get uniqueKeys => [
    {jobId, candidateId},
  ];
}

@DataClassName('Activity')
class Activities extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get applicationId =>
      integer().references(Applications, #id, onDelete: KeyAction.cascade)();
  IntColumn get recruiterId => integer().references(Users, #id)();
  TextColumn get type => textEnum<ActivityType>()();

  /// Only used when [type] is interview.
  TextColumn get interviewMode => textEnum<InterviewMode>().nullable()();
  TextColumn get content => text()();
  DateTimeColumn get scheduledAt => dateTime().nullable()();
  IntColumn get reminderMinutes => integer().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('InterviewEvaluation')
class InterviewEvaluations extends Table {
  IntColumn get interviewId =>
      integer().references(Activities, #id, onDelete: KeyAction.cascade)();
  TextColumn get skills => text()();
  TextColumn get strengths => text()();
  TextColumn get notes => text()();
  TextColumn get recommendation => text()();

  @override
  Set<Column> get primaryKey => {interviewId};
}
