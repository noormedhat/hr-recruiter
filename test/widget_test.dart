import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_3/app/app.dart';
import 'package:flutter_application_3/core/database/app_database.dart';
import 'package:flutter_application_3/core/database/database_provider.dart';
import 'package:flutter_application_3/core/database/enums.dart';
import 'package:flutter_application_3/features/auth/data/auth_repository.dart';
import 'package:flutter_application_3/features/auth/presentation/auth_controller.dart';
import 'package:flutter_application_3/features/jobs/data/jobs_repository.dart';
import 'package:flutter_application_3/features/jobs/presentation/jobs_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAuthRepository implements AuthRepository {
  final _user = User(
    id: 1,
    fullName: 'Test Recruiter',
    email: 'test@test.com',
    passwordHash: 'unused',
    createdAt: DateTime(2026),
  );

  @override
  Future<User?> findById(int id) async => id == 1 ? _user : null;

  @override
  Future<User> login({required String email, required String password}) async =>
      _user;

  @override
  Future<User> register({
    required String fullName,
    required String email,
    required String password,
  }) async => _user;
}

class FakeJobsRepository implements JobsRepository {
  @override
  Stream<List<JobWithStats>> watchJobs({JobStatus? status}) =>
      Stream.value(const []);

  @override
  Future<Job?> findById(int id) async => null;

  @override
  Future<int> create({
    required int createdBy,
    required String title,
    required String department,
    required WorkType workType,
    required String description,
  }) async => 1;

  @override
  Future<void> update(
    int id, {
    required String title,
    required String department,
    required WorkType workType,
    required String description,
  }) async {}

  @override
  Future<void> setStatus(int id, JobStatus status) async {}
}

Future<void> pumpApp(
  WidgetTester tester,
  Map<String, Object> prefsValues, {
  AppDatabase? database,
}) async {
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();
  final db = database ?? AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        if (database == null)
          jobsRepositoryProvider.overrideWithValue(FakeJobsRepository()),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the login page when nobody is signed in', (tester) async {
    await pumpApp(tester, {});

    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Dashboard'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('restores the session and navigates between sections', (
    tester,
  ) async {
    await pumpApp(tester, {'current_user_id': 1});

    expect(find.text('Dashboard'), findsWidgets);

    await tester.tap(find.text('Jobs'));
    await tester.pumpAndSettle();

    expect(find.text('No jobs yet'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('the New job button opens the job form', (tester) async {
    await pumpApp(tester, {'current_user_id': 1});

    await tester.tap(find.text('Jobs'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Save job'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('log out returns to the login page', (tester) async {
    await pumpApp(tester, {'current_user_id': 1});

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsWidgets);
    await disposeApp(tester);
  });

  testWidgets('creates a candidate from a job and shows the accepted stage', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await db
          .into(db.users)
          .insert(
            UsersCompanion.insert(
              fullName: 'Test Recruiter',
              email: 'test@test.com',
              passwordHash: 'unused',
            ),
          );
    });
    await pumpApp(tester, {'current_user_id': 1}, database: db);
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
    }

    try {
      await tap(find.text('Jobs'));
      await tap(find.byType(FloatingActionButton));
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Mobile Engineer',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'Engineering');
      await tester.enterText(find.byType(TextFormField).at(2), 'Build apps');
      await tap(find.text('Save job'));
      await tap(find.text('Mobile Engineer'));
      await tap(find.text('Add candidate'));
      await tap(find.text('Create candidate'));
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Demo Candidate',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'demo@example.com',
      );
      await tap(find.text('Save candidate'));
      expect(find.text('Applied (1)'), findsOneWidget);
      await tap(find.byTooltip('Move to stage'));
      await tap(find.text('Move to Accepted'));
      expect(find.text('Applied (0)'), findsOneWidget);
      await tap(find.text('Candidates'));
      await tap(find.text('Demo Candidate'));
      expect(find.text('Accepted'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });
}

Future<void> disposeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
}
