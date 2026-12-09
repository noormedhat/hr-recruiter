import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/database/enums.dart';
import '../candidates/data/resume_storage.dart';
import '../commissions/commissions_repository.dart';

final recruitmentBackupProvider = Provider(
  (ref) => RecruitmentBackup(ref.watch(databaseProvider)),
);

const _maxResumeBytes = 32 * 1024 * 1024;
const _maxBackupBytes = 64 * 1024 * 1024;
const _header = [72, 82, 66, 2]; // HRB + format version

class BackupSnapshot {
  BackupSnapshot(
    this.jobs,
    this.candidates,
    this.applications,
    this.activities,
    this.evaluations,
    this.resumes,
  );

  final List<Job> jobs;
  final List<Candidate> candidates;
  final List<Application> applications;
  final List<Activity> activities;
  final List<InterviewEvaluation> evaluations;
  final Map<String, Uint8List> resumes;

  Map<String, Object> toJson() => {
    'jobs': [for (final row in jobs) row.toJson()..remove('createdBy')],
    'candidates': [for (final row in candidates) row.toJson()],
    'applications': [for (final row in applications) row.toJson()],
    'activities': [
      for (final row in activities) row.toJson()..remove('recruiterId'),
    ],
    'evaluations': [for (final row in evaluations) row.toJson()],
    'resumes': {
      for (final entry in resumes.entries) entry.key: base64Encode(entry.value),
    },
  };

  factory BackupSnapshot.fromJson(Map<String, dynamic> data) {
    List<T> rows<T>(String key, T Function(Map<String, dynamic>) read) => [
      for (final row in data[key] as List)
        read(Map<String, dynamic>.from(row as Map)),
    ];
    final encoded = (data['resumes'] as Map).cast<String, String>();
    final snapshot = BackupSnapshot(
      rows('jobs', (row) => Job.fromJson({...row, 'createdBy': 0})),
      rows('candidates', Candidate.fromJson),
      rows('applications', Application.fromJson),
      rows(
        'activities',
        (row) => Activity.fromJson({...row, 'recruiterId': 0}),
      ),
      rows('evaluations', InterviewEvaluation.fromJson),
      {for (final item in encoded.entries) item.key: base64Decode(item.value)},
    );
    snapshot.validate();
    return snapshot;
  }

  void validate() {
    final jobIds = jobs.map((row) => row.id).toSet();
    final candidateIds = candidates.map((row) => row.id).toSet();
    final applicationIds = applications.map((row) => row.id).toSet();
    final activityIds = activities.map((row) => row.id).toSet();
    final interviewIds = activities
        .where((row) => row.type == ActivityType.interview)
        .map((row) => row.id)
        .toSet();
    final uniqueApplications = applications
        .map((row) => (row.jobId, row.candidateId))
        .toSet();
    if (jobIds.length != jobs.length ||
        candidateIds.length != candidates.length ||
        applicationIds.length != applications.length ||
        activityIds.length != activities.length ||
        uniqueApplications.length != applications.length ||
        evaluations.map((row) => row.interviewId).toSet().length !=
            evaluations.length ||
        [
          ...jobIds,
          ...candidateIds,
          ...applicationIds,
          ...activityIds,
        ].any((id) => id <= 0) ||
        candidates.map((row) => row.email.toLowerCase()).toSet().length !=
            candidates.length ||
        applications.any(
          (row) =>
              !jobIds.contains(row.jobId) ||
              !candidateIds.contains(row.candidateId) ||
              (row.rating != null && (row.rating! < 1 || row.rating! > 5)) ||
              !_validCommission(row),
        ) ||
        activities.any(
          (row) =>
              !applicationIds.contains(row.applicationId) ||
              (row.reminderMinutes != null &&
                  !const [15, 60, 1440].contains(row.reminderMinutes)),
        ) ||
        evaluations.any(
          (row) =>
              !interviewIds.contains(row.interviewId) ||
              !const ['Advance', 'Hold', 'Reject'].contains(row.recommendation),
        )) {
      throw const FormatException(
        'The backup contains invalid recruitment records.',
      );
    }
    final names = candidates
        .map((row) => row.resumeFile)
        .whereType<String>()
        .toSet();
    if (resumes.length != names.length || !names.every(resumes.containsKey)) {
      throw const FormatException('The backup is missing one or more resumes.');
    }
    var total = 0;
    for (final entry in resumes.entries) {
      total += entry.value.length;
      if (!RegExp(r'^[a-z0-9]+\.pdf$').hasMatch(entry.key) ||
          String.fromCharCodes(entry.value.take(5)) != '%PDF-' ||
          total > _maxResumeBytes) {
        throw const FormatException(
          'The backup contains an invalid or oversized resume.',
        );
      }
    }
  }
}

bool _validCommission(Application row) {
  final amount = row.commissionMinor;
  final rate = row.commissionBasisPoints;
  final salary = row.offerSalaryMinor;
  if (amount == null) {
    return row.commissionCurrency == null &&
        rate == null &&
        salary == null &&
        row.commissionPaidAt == null;
  }
  if (amount < 0 ||
      amount > maxCommissionMinor ||
      !commissionCurrencies.contains(row.commissionCurrency))
    return false;
  if (rate == null) return salary == null;
  return salary != null &&
      salary > 0 &&
      salary <= maxCommissionMinor &&
      rate > 0 &&
      rate <= 10000 &&
      amount == (salary * rate + 5000) ~/ 10000;
}

class RecruitmentBackup {
  RecruitmentBackup(this._db);

  final AppDatabase _db;
  final _storage = ResumeStorage();

  Future<Uint8List> export(String password) async {
    final snapshot = await _db.transaction(() async {
      final candidates = await _db.select(_db.candidates).get();
      final resumes = <String, Uint8List>{};
      var total = 0;
      for (final name
          in candidates
              .map((row) => row.resumeFile)
              .whereType<String>()
              .toSet()) {
        final file = await _storage.backupFile(name);
        if (!await file.exists())
          throw const FormatException('A saved resume is missing.');
        total += await file.length();
        if (total > _maxResumeBytes) {
          throw const FormatException(
            'Saved resumes exceed the 32 MB backup limit.',
          );
        }
        resumes[name] = await file.readAsBytes();
      }
      return BackupSnapshot(
        await _db.select(_db.jobs).get(),
        candidates,
        await _db.select(_db.applications).get(),
        await _db.select(_db.activities).get(),
        await _db.select(_db.interviewEvaluations).get(),
        resumes,
      );
    });
    return _encryptInBackground(snapshot, password);
  }

  Future<BackupSnapshot> preview(String path, String password) async {
    final file = File(path);
    final size = await file.length();
    if (size < 48 || size > _maxBackupBytes) {
      throw const FormatException(
        'This file is not a supported HR Recruiter backup.',
      );
    }
    return _decryptInBackground(await file.readAsBytes(), password);
  }

  Future<void> replace(BackupSnapshot snapshot, int recruiterId) async {
    final staged = <String, String>{};
    late final Set<String> oldFiles;
    try {
      for (final entry in snapshot.resumes.entries) {
        staged[entry.key] = await _storage.importPdfBytes(entry.value);
      }
      oldFiles = await _db.transaction(() async {
        final previous = (await _db.select(_db.candidates).get())
            .map((row) => row.resumeFile)
            .whereType<String>()
            .toSet();
        await _db.delete(_db.interviewEvaluations).go();
        await _db.delete(_db.activities).go();
        await _db.delete(_db.applications).go();
        await _db.delete(_db.jobs).go();
        await _db.delete(_db.candidates).go();
        final jobIds = <int, int>{};
        final candidateIds = <int, int>{};
        final applicationIds = <int, int>{};
        final activityIds = <int, int>{};
        for (final row in snapshot.jobs) {
          jobIds[row.id] = await _db
              .into(_db.jobs)
              .insert(
                row
                    .toCompanion(false)
                    .copyWith(
                      id: const Value.absent(),
                      createdBy: Value(recruiterId),
                    ),
              );
        }
        for (final row in snapshot.candidates) {
          candidateIds[row.id] = await _db
              .into(_db.candidates)
              .insert(
                row
                    .toCompanion(false)
                    .copyWith(
                      id: const Value.absent(),
                      resumeFile: Value(staged[row.resumeFile]),
                    ),
              );
        }
        for (final row in snapshot.applications) {
          applicationIds[row.id] = await _db
              .into(_db.applications)
              .insert(
                row
                    .toCompanion(false)
                    .copyWith(
                      id: const Value.absent(),
                      jobId: Value(jobIds[row.jobId]!),
                      candidateId: Value(candidateIds[row.candidateId]!),
                    ),
              );
        }
        for (final row in snapshot.activities) {
          activityIds[row.id] = await _db
              .into(_db.activities)
              .insert(
                row
                    .toCompanion(false)
                    .copyWith(
                      id: const Value.absent(),
                      recruiterId: Value(recruiterId),
                      applicationId: Value(applicationIds[row.applicationId]!),
                    ),
              );
        }
        await _db.batch(
          (batch) => batch.insertAll(
            _db.interviewEvaluations,
            snapshot.evaluations.map(
              (row) => row.copyWith(interviewId: activityIds[row.interviewId]!),
            ),
          ),
        );
        return previous;
      });
    } catch (_) {
      for (final name in staged.values) {
        await _storage.remove(name);
      }
      rethrow;
    }
    for (final name in oldFiles) {
      await _storage.remove(name);
    }
  }
}

Future<SecretKey> _backupKey(String password, List<int> salt) => Pbkdf2(
  macAlgorithm: Hmac.sha256(),
  iterations: 600000,
  bits: 256,
).deriveKeyFromPassword(password: password, nonce: salt);

Future<Uint8List> _encryptInBackground(
  BackupSnapshot snapshot,
  String password,
) => Isolate.run(() async {
  final random = Random.secure();
  final salt = List<int>.generate(16, (_) => random.nextInt(256));
  final plain = utf8.encode(jsonEncode(snapshot.toJson()));
  if (plain.length + 48 > _maxBackupBytes) {
    throw const FormatException('The backup exceeds 64 MB.');
  }
  final box = await AesGcm.with256bits().encrypt(
    plain,
    secretKey: await _backupKey(password, salt),
    aad: _header,
  );
  return (BytesBuilder(copy: false)
        ..add(_header)
        ..add(salt)
        ..add(box.nonce)
        ..add(box.mac.bytes)
        ..add(box.cipherText))
      .takeBytes();
});

Future<BackupSnapshot> _decryptInBackground(Uint8List bytes, String password) =>
    Isolate.run(() async {
      for (var index = 0; index < 3; index++) {
        if (bytes[index] != _header[index]) {
          throw const FormatException('Unsupported backup format or version.');
        }
      }
      if (bytes[3] != 1 && bytes[3] != 2) {
        throw const FormatException('Unsupported backup format or version.');
      }
      final header = Uint8List.sublistView(bytes, 0, 4);
      final salt = Uint8List.sublistView(bytes, 4, 20);
      final box = SecretBox(
        Uint8List.sublistView(bytes, 48),
        nonce: Uint8List.sublistView(bytes, 20, 32),
        mac: Mac(Uint8List.sublistView(bytes, 32, 48)),
      );
      try {
        final plain = await AesGcm.with256bits().decrypt(
          box,
          secretKey: await _backupKey(password, salt),
          aad: header,
        );
        return BackupSnapshot.fromJson(
          jsonDecode(utf8.decode(plain)) as Map<String, dynamic>,
        );
      } on SecretBoxAuthenticationError {
        throw const FormatException('Incorrect password or damaged backup.');
      } on TypeError {
        throw const FormatException('The backup contains invalid data.');
      }
    });
