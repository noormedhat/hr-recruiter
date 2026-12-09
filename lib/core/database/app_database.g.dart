// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _passwordHashMeta = const VerificationMeta(
    'passwordHash',
  );
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
    'password_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fullName,
    email,
    passwordHash,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('password_hash')) {
      context.handle(
        _passwordHashMeta,
        passwordHash.isAcceptableOrUnknown(
          data['password_hash']!,
          _passwordHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordHashMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      passwordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_hash'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final int id;
  final String fullName;
  final String email;
  final String passwordHash;
  final DateTime createdAt;
  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['full_name'] = Variable<String>(fullName);
    map['email'] = Variable<String>(email);
    map['password_hash'] = Variable<String>(passwordHash);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      fullName: Value(fullName),
      email: Value(email),
      passwordHash: Value(passwordHash),
      createdAt: Value(createdAt),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<int>(json['id']),
      fullName: serializer.fromJson<String>(json['fullName']),
      email: serializer.fromJson<String>(json['email']),
      passwordHash: serializer.fromJson<String>(json['passwordHash']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fullName': serializer.toJson<String>(fullName),
      'email': serializer.toJson<String>(email),
      'passwordHash': serializer.toJson<String>(passwordHash),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  User copyWith({
    int? id,
    String? fullName,
    String? email,
    String? passwordHash,
    DateTime? createdAt,
  }) => User(
    id: id ?? this.id,
    fullName: fullName ?? this.fullName,
    email: email ?? this.email,
    passwordHash: passwordHash ?? this.passwordHash,
    createdAt: createdAt ?? this.createdAt,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      email: data.email.present ? data.email.value : this.email,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('email: $email, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fullName, email, passwordHash, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.fullName == this.fullName &&
          other.email == this.email &&
          other.passwordHash == this.passwordHash &&
          other.createdAt == this.createdAt);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<int> id;
  final Value<String> fullName;
  final Value<String> email;
  final Value<String> passwordHash;
  final Value<DateTime> createdAt;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.fullName = const Value.absent(),
    this.email = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  UsersCompanion.insert({
    this.id = const Value.absent(),
    required String fullName,
    required String email,
    required String passwordHash,
    this.createdAt = const Value.absent(),
  }) : fullName = Value(fullName),
       email = Value(email),
       passwordHash = Value(passwordHash);
  static Insertable<User> custom({
    Expression<int>? id,
    Expression<String>? fullName,
    Expression<String>? email,
    Expression<String>? passwordHash,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fullName != null) 'full_name': fullName,
      if (email != null) 'email': email,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  UsersCompanion copyWith({
    Value<int>? id,
    Value<String>? fullName,
    Value<String>? email,
    Value<String>? passwordHash,
    Value<DateTime>? createdAt,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('email: $email, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $JobsTable extends Jobs with TableInfo<$JobsTable, Job> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<int> createdBy = GeneratedColumn<int>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 150,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _departmentMeta = const VerificationMeta(
    'department',
  );
  @override
  late final GeneratedColumn<String> department = GeneratedColumn<String>(
    'department',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<WorkType, String> workType =
      GeneratedColumn<String>(
        'work_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<WorkType>($JobsTable.$converterworkType);
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<JobStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        clientDefault: () => JobStatus.open.name,
      ).withConverter<JobStatus>($JobsTable.$converterstatus);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    archivedAt,
    createdBy,
    title,
    department,
    workType,
    description,
    status,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Job> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('department')) {
      context.handle(
        _departmentMeta,
        department.isAcceptableOrUnknown(data['department']!, _departmentMeta),
      );
    } else if (isInserting) {
      context.missing(_departmentMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Job map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Job(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_by'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      department: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}department'],
      )!,
      workType: $JobsTable.$converterworkType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}work_type'],
        )!,
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      status: $JobsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $JobsTable createAlias(String alias) {
    return $JobsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<WorkType, String, String> $converterworkType =
      const EnumNameConverter<WorkType>(WorkType.values);
  static JsonTypeConverter2<JobStatus, String, String> $converterstatus =
      const EnumNameConverter<JobStatus>(JobStatus.values);
}

class Job extends DataClass implements Insertable<Job> {
  final int id;
  final DateTime? archivedAt;
  final int createdBy;
  final String title;
  final String department;
  final WorkType workType;
  final String description;
  final JobStatus status;
  final DateTime createdAt;
  const Job({
    required this.id,
    this.archivedAt,
    required this.createdBy,
    required this.title,
    required this.department,
    required this.workType,
    required this.description,
    required this.status,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    map['created_by'] = Variable<int>(createdBy);
    map['title'] = Variable<String>(title);
    map['department'] = Variable<String>(department);
    {
      map['work_type'] = Variable<String>(
        $JobsTable.$converterworkType.toSql(workType),
      );
    }
    map['description'] = Variable<String>(description);
    {
      map['status'] = Variable<String>(
        $JobsTable.$converterstatus.toSql(status),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  JobsCompanion toCompanion(bool nullToAbsent) {
    return JobsCompanion(
      id: Value(id),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      createdBy: Value(createdBy),
      title: Value(title),
      department: Value(department),
      workType: Value(workType),
      description: Value(description),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory Job.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Job(
      id: serializer.fromJson<int>(json['id']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
      createdBy: serializer.fromJson<int>(json['createdBy']),
      title: serializer.fromJson<String>(json['title']),
      department: serializer.fromJson<String>(json['department']),
      workType: $JobsTable.$converterworkType.fromJson(
        serializer.fromJson<String>(json['workType']),
      ),
      description: serializer.fromJson<String>(json['description']),
      status: $JobsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
      'createdBy': serializer.toJson<int>(createdBy),
      'title': serializer.toJson<String>(title),
      'department': serializer.toJson<String>(department),
      'workType': serializer.toJson<String>(
        $JobsTable.$converterworkType.toJson(workType),
      ),
      'description': serializer.toJson<String>(description),
      'status': serializer.toJson<String>(
        $JobsTable.$converterstatus.toJson(status),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Job copyWith({
    int? id,
    Value<DateTime?> archivedAt = const Value.absent(),
    int? createdBy,
    String? title,
    String? department,
    WorkType? workType,
    String? description,
    JobStatus? status,
    DateTime? createdAt,
  }) => Job(
    id: id ?? this.id,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    createdBy: createdBy ?? this.createdBy,
    title: title ?? this.title,
    department: department ?? this.department,
    workType: workType ?? this.workType,
    description: description ?? this.description,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );
  Job copyWithCompanion(JobsCompanion data) {
    return Job(
      id: data.id.present ? data.id.value : this.id,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      title: data.title.present ? data.title.value : this.title,
      department: data.department.present
          ? data.department.value
          : this.department,
      workType: data.workType.present ? data.workType.value : this.workType,
      description: data.description.present
          ? data.description.value
          : this.description,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Job(')
          ..write('id: $id, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('title: $title, ')
          ..write('department: $department, ')
          ..write('workType: $workType, ')
          ..write('description: $description, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    archivedAt,
    createdBy,
    title,
    department,
    workType,
    description,
    status,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Job &&
          other.id == this.id &&
          other.archivedAt == this.archivedAt &&
          other.createdBy == this.createdBy &&
          other.title == this.title &&
          other.department == this.department &&
          other.workType == this.workType &&
          other.description == this.description &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class JobsCompanion extends UpdateCompanion<Job> {
  final Value<int> id;
  final Value<DateTime?> archivedAt;
  final Value<int> createdBy;
  final Value<String> title;
  final Value<String> department;
  final Value<WorkType> workType;
  final Value<String> description;
  final Value<JobStatus> status;
  final Value<DateTime> createdAt;
  const JobsCompanion({
    this.id = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.title = const Value.absent(),
    this.department = const Value.absent(),
    this.workType = const Value.absent(),
    this.description = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  JobsCompanion.insert({
    this.id = const Value.absent(),
    this.archivedAt = const Value.absent(),
    required int createdBy,
    required String title,
    required String department,
    required WorkType workType,
    required String description,
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : createdBy = Value(createdBy),
       title = Value(title),
       department = Value(department),
       workType = Value(workType),
       description = Value(description);
  static Insertable<Job> custom({
    Expression<int>? id,
    Expression<DateTime>? archivedAt,
    Expression<int>? createdBy,
    Expression<String>? title,
    Expression<String>? department,
    Expression<String>? workType,
    Expression<String>? description,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (createdBy != null) 'created_by': createdBy,
      if (title != null) 'title': title,
      if (department != null) 'department': department,
      if (workType != null) 'work_type': workType,
      if (description != null) 'description': description,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  JobsCompanion copyWith({
    Value<int>? id,
    Value<DateTime?>? archivedAt,
    Value<int>? createdBy,
    Value<String>? title,
    Value<String>? department,
    Value<WorkType>? workType,
    Value<String>? description,
    Value<JobStatus>? status,
    Value<DateTime>? createdAt,
  }) {
    return JobsCompanion(
      id: id ?? this.id,
      archivedAt: archivedAt ?? this.archivedAt,
      createdBy: createdBy ?? this.createdBy,
      title: title ?? this.title,
      department: department ?? this.department,
      workType: workType ?? this.workType,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<int>(createdBy.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (department.present) {
      map['department'] = Variable<String>(department.value);
    }
    if (workType.present) {
      map['work_type'] = Variable<String>(
        $JobsTable.$converterworkType.toSql(workType.value),
      );
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $JobsTable.$converterstatus.toSql(status.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JobsCompanion(')
          ..write('id: $id, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('title: $title, ')
          ..write('department: $department, ')
          ..write('workType: $workType, ')
          ..write('description: $description, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CandidatesTable extends Candidates
    with TableInfo<$CandidatesTable, Candidate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CandidatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentTitleMeta = const VerificationMeta(
    'currentTitle',
  );
  @override
  late final GeneratedColumn<String> currentTitle = GeneratedColumn<String>(
    'current_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resumeFileMeta = const VerificationMeta(
    'resumeFile',
  );
  @override
  late final GeneratedColumn<String> resumeFile = GeneratedColumn<String>(
    'resume_file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skillsMeta = const VerificationMeta('skills');
  @override
  late final GeneratedColumn<String> skills = GeneratedColumn<String>(
    'skills',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _resumeUrlMeta = const VerificationMeta(
    'resumeUrl',
  );
  @override
  late final GeneratedColumn<String> resumeUrl = GeneratedColumn<String>(
    'resume_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CandidateSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CandidateSource>($CandidatesTable.$convertersource);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    archivedAt,
    fullName,
    email,
    phone,
    currentTitle,
    resumeFile,
    skills,
    resumeUrl,
    source,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'candidates';
  @override
  VerificationContext validateIntegrity(
    Insertable<Candidate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('current_title')) {
      context.handle(
        _currentTitleMeta,
        currentTitle.isAcceptableOrUnknown(
          data['current_title']!,
          _currentTitleMeta,
        ),
      );
    }
    if (data.containsKey('resume_file')) {
      context.handle(
        _resumeFileMeta,
        resumeFile.isAcceptableOrUnknown(data['resume_file']!, _resumeFileMeta),
      );
    }
    if (data.containsKey('skills')) {
      context.handle(
        _skillsMeta,
        skills.isAcceptableOrUnknown(data['skills']!, _skillsMeta),
      );
    }
    if (data.containsKey('resume_url')) {
      context.handle(
        _resumeUrlMeta,
        resumeUrl.isAcceptableOrUnknown(data['resume_url']!, _resumeUrlMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Candidate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Candidate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      currentTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_title'],
      ),
      resumeFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resume_file'],
      ),
      skills: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skills'],
      )!,
      resumeUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resume_url'],
      ),
      source: $CandidatesTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CandidatesTable createAlias(String alias) {
    return $CandidatesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CandidateSource, String, String> $convertersource =
      const EnumNameConverter<CandidateSource>(CandidateSource.values);
}

class Candidate extends DataClass implements Insertable<Candidate> {
  final int id;
  final DateTime? archivedAt;
  final String fullName;
  final String email;
  final String? phone;
  final String? currentTitle;
  final String? resumeFile;

  /// Skills stored as a comma-separated string, e.g. "Flutter,Dart,SQL".
  final String skills;
  final String? resumeUrl;
  final CandidateSource source;
  final DateTime createdAt;
  const Candidate({
    required this.id,
    this.archivedAt,
    required this.fullName,
    required this.email,
    this.phone,
    this.currentTitle,
    this.resumeFile,
    required this.skills,
    this.resumeUrl,
    required this.source,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    map['full_name'] = Variable<String>(fullName);
    map['email'] = Variable<String>(email);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || currentTitle != null) {
      map['current_title'] = Variable<String>(currentTitle);
    }
    if (!nullToAbsent || resumeFile != null) {
      map['resume_file'] = Variable<String>(resumeFile);
    }
    map['skills'] = Variable<String>(skills);
    if (!nullToAbsent || resumeUrl != null) {
      map['resume_url'] = Variable<String>(resumeUrl);
    }
    {
      map['source'] = Variable<String>(
        $CandidatesTable.$convertersource.toSql(source),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CandidatesCompanion toCompanion(bool nullToAbsent) {
    return CandidatesCompanion(
      id: Value(id),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      fullName: Value(fullName),
      email: Value(email),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      currentTitle: currentTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(currentTitle),
      resumeFile: resumeFile == null && nullToAbsent
          ? const Value.absent()
          : Value(resumeFile),
      skills: Value(skills),
      resumeUrl: resumeUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(resumeUrl),
      source: Value(source),
      createdAt: Value(createdAt),
    );
  }

  factory Candidate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Candidate(
      id: serializer.fromJson<int>(json['id']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
      fullName: serializer.fromJson<String>(json['fullName']),
      email: serializer.fromJson<String>(json['email']),
      phone: serializer.fromJson<String?>(json['phone']),
      currentTitle: serializer.fromJson<String?>(json['currentTitle']),
      resumeFile: serializer.fromJson<String?>(json['resumeFile']),
      skills: serializer.fromJson<String>(json['skills']),
      resumeUrl: serializer.fromJson<String?>(json['resumeUrl']),
      source: $CandidatesTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
      'fullName': serializer.toJson<String>(fullName),
      'email': serializer.toJson<String>(email),
      'phone': serializer.toJson<String?>(phone),
      'currentTitle': serializer.toJson<String?>(currentTitle),
      'resumeFile': serializer.toJson<String?>(resumeFile),
      'skills': serializer.toJson<String>(skills),
      'resumeUrl': serializer.toJson<String?>(resumeUrl),
      'source': serializer.toJson<String>(
        $CandidatesTable.$convertersource.toJson(source),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Candidate copyWith({
    int? id,
    Value<DateTime?> archivedAt = const Value.absent(),
    String? fullName,
    String? email,
    Value<String?> phone = const Value.absent(),
    Value<String?> currentTitle = const Value.absent(),
    Value<String?> resumeFile = const Value.absent(),
    String? skills,
    Value<String?> resumeUrl = const Value.absent(),
    CandidateSource? source,
    DateTime? createdAt,
  }) => Candidate(
    id: id ?? this.id,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    fullName: fullName ?? this.fullName,
    email: email ?? this.email,
    phone: phone.present ? phone.value : this.phone,
    currentTitle: currentTitle.present ? currentTitle.value : this.currentTitle,
    resumeFile: resumeFile.present ? resumeFile.value : this.resumeFile,
    skills: skills ?? this.skills,
    resumeUrl: resumeUrl.present ? resumeUrl.value : this.resumeUrl,
    source: source ?? this.source,
    createdAt: createdAt ?? this.createdAt,
  );
  Candidate copyWithCompanion(CandidatesCompanion data) {
    return Candidate(
      id: data.id.present ? data.id.value : this.id,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      email: data.email.present ? data.email.value : this.email,
      phone: data.phone.present ? data.phone.value : this.phone,
      currentTitle: data.currentTitle.present
          ? data.currentTitle.value
          : this.currentTitle,
      resumeFile: data.resumeFile.present
          ? data.resumeFile.value
          : this.resumeFile,
      skills: data.skills.present ? data.skills.value : this.skills,
      resumeUrl: data.resumeUrl.present ? data.resumeUrl.value : this.resumeUrl,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Candidate(')
          ..write('id: $id, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('fullName: $fullName, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('currentTitle: $currentTitle, ')
          ..write('resumeFile: $resumeFile, ')
          ..write('skills: $skills, ')
          ..write('resumeUrl: $resumeUrl, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    archivedAt,
    fullName,
    email,
    phone,
    currentTitle,
    resumeFile,
    skills,
    resumeUrl,
    source,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Candidate &&
          other.id == this.id &&
          other.archivedAt == this.archivedAt &&
          other.fullName == this.fullName &&
          other.email == this.email &&
          other.phone == this.phone &&
          other.currentTitle == this.currentTitle &&
          other.resumeFile == this.resumeFile &&
          other.skills == this.skills &&
          other.resumeUrl == this.resumeUrl &&
          other.source == this.source &&
          other.createdAt == this.createdAt);
}

class CandidatesCompanion extends UpdateCompanion<Candidate> {
  final Value<int> id;
  final Value<DateTime?> archivedAt;
  final Value<String> fullName;
  final Value<String> email;
  final Value<String?> phone;
  final Value<String?> currentTitle;
  final Value<String?> resumeFile;
  final Value<String> skills;
  final Value<String?> resumeUrl;
  final Value<CandidateSource> source;
  final Value<DateTime> createdAt;
  const CandidatesCompanion({
    this.id = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.fullName = const Value.absent(),
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.currentTitle = const Value.absent(),
    this.resumeFile = const Value.absent(),
    this.skills = const Value.absent(),
    this.resumeUrl = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CandidatesCompanion.insert({
    this.id = const Value.absent(),
    this.archivedAt = const Value.absent(),
    required String fullName,
    required String email,
    this.phone = const Value.absent(),
    this.currentTitle = const Value.absent(),
    this.resumeFile = const Value.absent(),
    this.skills = const Value.absent(),
    this.resumeUrl = const Value.absent(),
    required CandidateSource source,
    this.createdAt = const Value.absent(),
  }) : fullName = Value(fullName),
       email = Value(email),
       source = Value(source);
  static Insertable<Candidate> custom({
    Expression<int>? id,
    Expression<DateTime>? archivedAt,
    Expression<String>? fullName,
    Expression<String>? email,
    Expression<String>? phone,
    Expression<String>? currentTitle,
    Expression<String>? resumeFile,
    Expression<String>? skills,
    Expression<String>? resumeUrl,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (fullName != null) 'full_name': fullName,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (currentTitle != null) 'current_title': currentTitle,
      if (resumeFile != null) 'resume_file': resumeFile,
      if (skills != null) 'skills': skills,
      if (resumeUrl != null) 'resume_url': resumeUrl,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CandidatesCompanion copyWith({
    Value<int>? id,
    Value<DateTime?>? archivedAt,
    Value<String>? fullName,
    Value<String>? email,
    Value<String?>? phone,
    Value<String?>? currentTitle,
    Value<String?>? resumeFile,
    Value<String>? skills,
    Value<String?>? resumeUrl,
    Value<CandidateSource>? source,
    Value<DateTime>? createdAt,
  }) {
    return CandidatesCompanion(
      id: id ?? this.id,
      archivedAt: archivedAt ?? this.archivedAt,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      currentTitle: currentTitle ?? this.currentTitle,
      resumeFile: resumeFile ?? this.resumeFile,
      skills: skills ?? this.skills,
      resumeUrl: resumeUrl ?? this.resumeUrl,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (currentTitle.present) {
      map['current_title'] = Variable<String>(currentTitle.value);
    }
    if (resumeFile.present) {
      map['resume_file'] = Variable<String>(resumeFile.value);
    }
    if (skills.present) {
      map['skills'] = Variable<String>(skills.value);
    }
    if (resumeUrl.present) {
      map['resume_url'] = Variable<String>(resumeUrl.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $CandidatesTable.$convertersource.toSql(source.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CandidatesCompanion(')
          ..write('id: $id, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('fullName: $fullName, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('currentTitle: $currentTitle, ')
          ..write('resumeFile: $resumeFile, ')
          ..write('skills: $skills, ')
          ..write('resumeUrl: $resumeUrl, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ApplicationsTable extends Applications
    with TableInfo<$ApplicationsTable, Application> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ApplicationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _jobIdMeta = const VerificationMeta('jobId');
  @override
  late final GeneratedColumn<int> jobId = GeneratedColumn<int>(
    'job_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES jobs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _candidateIdMeta = const VerificationMeta(
    'candidateId',
  );
  @override
  late final GeneratedColumn<int> candidateId = GeneratedColumn<int>(
    'candidate_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES candidates (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ApplicationStage, String> stage =
      GeneratedColumn<String>(
        'stage',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        clientDefault: () => ApplicationStage.applied.name,
      ).withConverter<ApplicationStage>($ApplicationsTable.$converterstage);
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    true,
    check: () => ComparableExpr(rating).isBetweenValues(1, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appliedAtMeta = const VerificationMeta(
    'appliedAt',
  );
  @override
  late final GeneratedColumn<DateTime> appliedAt = GeneratedColumn<DateTime>(
    'applied_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _hiredAtMeta = const VerificationMeta(
    'hiredAt',
  );
  @override
  late final GeneratedColumn<DateTime> hiredAt = GeneratedColumn<DateTime>(
    'hired_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commissionCurrencyMeta =
      const VerificationMeta('commissionCurrency');
  @override
  late final GeneratedColumn<String> commissionCurrency =
      GeneratedColumn<String>(
        'commission_currency',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _commissionMinorMeta = const VerificationMeta(
    'commissionMinor',
  );
  @override
  late final GeneratedColumn<int> commissionMinor = GeneratedColumn<int>(
    'commission_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commissionBasisPointsMeta =
      const VerificationMeta('commissionBasisPoints');
  @override
  late final GeneratedColumn<int> commissionBasisPoints = GeneratedColumn<int>(
    'commission_basis_points',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _offerSalaryMinorMeta = const VerificationMeta(
    'offerSalaryMinor',
  );
  @override
  late final GeneratedColumn<int> offerSalaryMinor = GeneratedColumn<int>(
    'offer_salary_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commissionPaidAtMeta = const VerificationMeta(
    'commissionPaidAt',
  );
  @override
  late final GeneratedColumn<DateTime> commissionPaidAt =
      GeneratedColumn<DateTime>(
        'commission_paid_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    jobId,
    candidateId,
    stage,
    rating,
    appliedAt,
    hiredAt,
    commissionCurrency,
    commissionMinor,
    commissionBasisPoints,
    offerSalaryMinor,
    commissionPaidAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'applications';
  @override
  VerificationContext validateIntegrity(
    Insertable<Application> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('job_id')) {
      context.handle(
        _jobIdMeta,
        jobId.isAcceptableOrUnknown(data['job_id']!, _jobIdMeta),
      );
    } else if (isInserting) {
      context.missing(_jobIdMeta);
    }
    if (data.containsKey('candidate_id')) {
      context.handle(
        _candidateIdMeta,
        candidateId.isAcceptableOrUnknown(
          data['candidate_id']!,
          _candidateIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_candidateIdMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('applied_at')) {
      context.handle(
        _appliedAtMeta,
        appliedAt.isAcceptableOrUnknown(data['applied_at']!, _appliedAtMeta),
      );
    }
    if (data.containsKey('hired_at')) {
      context.handle(
        _hiredAtMeta,
        hiredAt.isAcceptableOrUnknown(data['hired_at']!, _hiredAtMeta),
      );
    }
    if (data.containsKey('commission_currency')) {
      context.handle(
        _commissionCurrencyMeta,
        commissionCurrency.isAcceptableOrUnknown(
          data['commission_currency']!,
          _commissionCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('commission_minor')) {
      context.handle(
        _commissionMinorMeta,
        commissionMinor.isAcceptableOrUnknown(
          data['commission_minor']!,
          _commissionMinorMeta,
        ),
      );
    }
    if (data.containsKey('commission_basis_points')) {
      context.handle(
        _commissionBasisPointsMeta,
        commissionBasisPoints.isAcceptableOrUnknown(
          data['commission_basis_points']!,
          _commissionBasisPointsMeta,
        ),
      );
    }
    if (data.containsKey('offer_salary_minor')) {
      context.handle(
        _offerSalaryMinorMeta,
        offerSalaryMinor.isAcceptableOrUnknown(
          data['offer_salary_minor']!,
          _offerSalaryMinorMeta,
        ),
      );
    }
    if (data.containsKey('commission_paid_at')) {
      context.handle(
        _commissionPaidAtMeta,
        commissionPaidAt.isAcceptableOrUnknown(
          data['commission_paid_at']!,
          _commissionPaidAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {jobId, candidateId},
  ];
  @override
  Application map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Application(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      jobId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}job_id'],
      )!,
      candidateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}candidate_id'],
      )!,
      stage: $ApplicationsTable.$converterstage.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}stage'],
        )!,
      ),
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      ),
      appliedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}applied_at'],
      )!,
      hiredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}hired_at'],
      ),
      commissionCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}commission_currency'],
      ),
      commissionMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}commission_minor'],
      ),
      commissionBasisPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}commission_basis_points'],
      ),
      offerSalaryMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offer_salary_minor'],
      ),
      commissionPaidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}commission_paid_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ApplicationsTable createAlias(String alias) {
    return $ApplicationsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ApplicationStage, String, String> $converterstage =
      const EnumNameConverter<ApplicationStage>(ApplicationStage.values);
}

class Application extends DataClass implements Insertable<Application> {
  final int id;
  final int jobId;
  final int candidateId;
  final ApplicationStage stage;

  /// Overall rating from 1 to 5. Null means not rated yet.
  final int? rating;
  final DateTime appliedAt;
  final DateTime? hiredAt;
  final String? commissionCurrency;
  final int? commissionMinor;
  final int? commissionBasisPoints;
  final int? offerSalaryMinor;
  final DateTime? commissionPaidAt;
  final DateTime updatedAt;
  const Application({
    required this.id,
    required this.jobId,
    required this.candidateId,
    required this.stage,
    this.rating,
    required this.appliedAt,
    this.hiredAt,
    this.commissionCurrency,
    this.commissionMinor,
    this.commissionBasisPoints,
    this.offerSalaryMinor,
    this.commissionPaidAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['job_id'] = Variable<int>(jobId);
    map['candidate_id'] = Variable<int>(candidateId);
    {
      map['stage'] = Variable<String>(
        $ApplicationsTable.$converterstage.toSql(stage),
      );
    }
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<int>(rating);
    }
    map['applied_at'] = Variable<DateTime>(appliedAt);
    if (!nullToAbsent || hiredAt != null) {
      map['hired_at'] = Variable<DateTime>(hiredAt);
    }
    if (!nullToAbsent || commissionCurrency != null) {
      map['commission_currency'] = Variable<String>(commissionCurrency);
    }
    if (!nullToAbsent || commissionMinor != null) {
      map['commission_minor'] = Variable<int>(commissionMinor);
    }
    if (!nullToAbsent || commissionBasisPoints != null) {
      map['commission_basis_points'] = Variable<int>(commissionBasisPoints);
    }
    if (!nullToAbsent || offerSalaryMinor != null) {
      map['offer_salary_minor'] = Variable<int>(offerSalaryMinor);
    }
    if (!nullToAbsent || commissionPaidAt != null) {
      map['commission_paid_at'] = Variable<DateTime>(commissionPaidAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ApplicationsCompanion toCompanion(bool nullToAbsent) {
    return ApplicationsCompanion(
      id: Value(id),
      jobId: Value(jobId),
      candidateId: Value(candidateId),
      stage: Value(stage),
      rating: rating == null && nullToAbsent
          ? const Value.absent()
          : Value(rating),
      appliedAt: Value(appliedAt),
      hiredAt: hiredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(hiredAt),
      commissionCurrency: commissionCurrency == null && nullToAbsent
          ? const Value.absent()
          : Value(commissionCurrency),
      commissionMinor: commissionMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(commissionMinor),
      commissionBasisPoints: commissionBasisPoints == null && nullToAbsent
          ? const Value.absent()
          : Value(commissionBasisPoints),
      offerSalaryMinor: offerSalaryMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(offerSalaryMinor),
      commissionPaidAt: commissionPaidAt == null && nullToAbsent
          ? const Value.absent()
          : Value(commissionPaidAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Application.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Application(
      id: serializer.fromJson<int>(json['id']),
      jobId: serializer.fromJson<int>(json['jobId']),
      candidateId: serializer.fromJson<int>(json['candidateId']),
      stage: $ApplicationsTable.$converterstage.fromJson(
        serializer.fromJson<String>(json['stage']),
      ),
      rating: serializer.fromJson<int?>(json['rating']),
      appliedAt: serializer.fromJson<DateTime>(json['appliedAt']),
      hiredAt: serializer.fromJson<DateTime?>(json['hiredAt']),
      commissionCurrency: serializer.fromJson<String?>(
        json['commissionCurrency'],
      ),
      commissionMinor: serializer.fromJson<int?>(json['commissionMinor']),
      commissionBasisPoints: serializer.fromJson<int?>(
        json['commissionBasisPoints'],
      ),
      offerSalaryMinor: serializer.fromJson<int?>(json['offerSalaryMinor']),
      commissionPaidAt: serializer.fromJson<DateTime?>(
        json['commissionPaidAt'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'jobId': serializer.toJson<int>(jobId),
      'candidateId': serializer.toJson<int>(candidateId),
      'stage': serializer.toJson<String>(
        $ApplicationsTable.$converterstage.toJson(stage),
      ),
      'rating': serializer.toJson<int?>(rating),
      'appliedAt': serializer.toJson<DateTime>(appliedAt),
      'hiredAt': serializer.toJson<DateTime?>(hiredAt),
      'commissionCurrency': serializer.toJson<String?>(commissionCurrency),
      'commissionMinor': serializer.toJson<int?>(commissionMinor),
      'commissionBasisPoints': serializer.toJson<int?>(commissionBasisPoints),
      'offerSalaryMinor': serializer.toJson<int?>(offerSalaryMinor),
      'commissionPaidAt': serializer.toJson<DateTime?>(commissionPaidAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Application copyWith({
    int? id,
    int? jobId,
    int? candidateId,
    ApplicationStage? stage,
    Value<int?> rating = const Value.absent(),
    DateTime? appliedAt,
    Value<DateTime?> hiredAt = const Value.absent(),
    Value<String?> commissionCurrency = const Value.absent(),
    Value<int?> commissionMinor = const Value.absent(),
    Value<int?> commissionBasisPoints = const Value.absent(),
    Value<int?> offerSalaryMinor = const Value.absent(),
    Value<DateTime?> commissionPaidAt = const Value.absent(),
    DateTime? updatedAt,
  }) => Application(
    id: id ?? this.id,
    jobId: jobId ?? this.jobId,
    candidateId: candidateId ?? this.candidateId,
    stage: stage ?? this.stage,
    rating: rating.present ? rating.value : this.rating,
    appliedAt: appliedAt ?? this.appliedAt,
    hiredAt: hiredAt.present ? hiredAt.value : this.hiredAt,
    commissionCurrency: commissionCurrency.present
        ? commissionCurrency.value
        : this.commissionCurrency,
    commissionMinor: commissionMinor.present
        ? commissionMinor.value
        : this.commissionMinor,
    commissionBasisPoints: commissionBasisPoints.present
        ? commissionBasisPoints.value
        : this.commissionBasisPoints,
    offerSalaryMinor: offerSalaryMinor.present
        ? offerSalaryMinor.value
        : this.offerSalaryMinor,
    commissionPaidAt: commissionPaidAt.present
        ? commissionPaidAt.value
        : this.commissionPaidAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Application copyWithCompanion(ApplicationsCompanion data) {
    return Application(
      id: data.id.present ? data.id.value : this.id,
      jobId: data.jobId.present ? data.jobId.value : this.jobId,
      candidateId: data.candidateId.present
          ? data.candidateId.value
          : this.candidateId,
      stage: data.stage.present ? data.stage.value : this.stage,
      rating: data.rating.present ? data.rating.value : this.rating,
      appliedAt: data.appliedAt.present ? data.appliedAt.value : this.appliedAt,
      hiredAt: data.hiredAt.present ? data.hiredAt.value : this.hiredAt,
      commissionCurrency: data.commissionCurrency.present
          ? data.commissionCurrency.value
          : this.commissionCurrency,
      commissionMinor: data.commissionMinor.present
          ? data.commissionMinor.value
          : this.commissionMinor,
      commissionBasisPoints: data.commissionBasisPoints.present
          ? data.commissionBasisPoints.value
          : this.commissionBasisPoints,
      offerSalaryMinor: data.offerSalaryMinor.present
          ? data.offerSalaryMinor.value
          : this.offerSalaryMinor,
      commissionPaidAt: data.commissionPaidAt.present
          ? data.commissionPaidAt.value
          : this.commissionPaidAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Application(')
          ..write('id: $id, ')
          ..write('jobId: $jobId, ')
          ..write('candidateId: $candidateId, ')
          ..write('stage: $stage, ')
          ..write('rating: $rating, ')
          ..write('appliedAt: $appliedAt, ')
          ..write('hiredAt: $hiredAt, ')
          ..write('commissionCurrency: $commissionCurrency, ')
          ..write('commissionMinor: $commissionMinor, ')
          ..write('commissionBasisPoints: $commissionBasisPoints, ')
          ..write('offerSalaryMinor: $offerSalaryMinor, ')
          ..write('commissionPaidAt: $commissionPaidAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    jobId,
    candidateId,
    stage,
    rating,
    appliedAt,
    hiredAt,
    commissionCurrency,
    commissionMinor,
    commissionBasisPoints,
    offerSalaryMinor,
    commissionPaidAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Application &&
          other.id == this.id &&
          other.jobId == this.jobId &&
          other.candidateId == this.candidateId &&
          other.stage == this.stage &&
          other.rating == this.rating &&
          other.appliedAt == this.appliedAt &&
          other.hiredAt == this.hiredAt &&
          other.commissionCurrency == this.commissionCurrency &&
          other.commissionMinor == this.commissionMinor &&
          other.commissionBasisPoints == this.commissionBasisPoints &&
          other.offerSalaryMinor == this.offerSalaryMinor &&
          other.commissionPaidAt == this.commissionPaidAt &&
          other.updatedAt == this.updatedAt);
}

class ApplicationsCompanion extends UpdateCompanion<Application> {
  final Value<int> id;
  final Value<int> jobId;
  final Value<int> candidateId;
  final Value<ApplicationStage> stage;
  final Value<int?> rating;
  final Value<DateTime> appliedAt;
  final Value<DateTime?> hiredAt;
  final Value<String?> commissionCurrency;
  final Value<int?> commissionMinor;
  final Value<int?> commissionBasisPoints;
  final Value<int?> offerSalaryMinor;
  final Value<DateTime?> commissionPaidAt;
  final Value<DateTime> updatedAt;
  const ApplicationsCompanion({
    this.id = const Value.absent(),
    this.jobId = const Value.absent(),
    this.candidateId = const Value.absent(),
    this.stage = const Value.absent(),
    this.rating = const Value.absent(),
    this.appliedAt = const Value.absent(),
    this.hiredAt = const Value.absent(),
    this.commissionCurrency = const Value.absent(),
    this.commissionMinor = const Value.absent(),
    this.commissionBasisPoints = const Value.absent(),
    this.offerSalaryMinor = const Value.absent(),
    this.commissionPaidAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ApplicationsCompanion.insert({
    this.id = const Value.absent(),
    required int jobId,
    required int candidateId,
    this.stage = const Value.absent(),
    this.rating = const Value.absent(),
    this.appliedAt = const Value.absent(),
    this.hiredAt = const Value.absent(),
    this.commissionCurrency = const Value.absent(),
    this.commissionMinor = const Value.absent(),
    this.commissionBasisPoints = const Value.absent(),
    this.offerSalaryMinor = const Value.absent(),
    this.commissionPaidAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : jobId = Value(jobId),
       candidateId = Value(candidateId);
  static Insertable<Application> custom({
    Expression<int>? id,
    Expression<int>? jobId,
    Expression<int>? candidateId,
    Expression<String>? stage,
    Expression<int>? rating,
    Expression<DateTime>? appliedAt,
    Expression<DateTime>? hiredAt,
    Expression<String>? commissionCurrency,
    Expression<int>? commissionMinor,
    Expression<int>? commissionBasisPoints,
    Expression<int>? offerSalaryMinor,
    Expression<DateTime>? commissionPaidAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (jobId != null) 'job_id': jobId,
      if (candidateId != null) 'candidate_id': candidateId,
      if (stage != null) 'stage': stage,
      if (rating != null) 'rating': rating,
      if (appliedAt != null) 'applied_at': appliedAt,
      if (hiredAt != null) 'hired_at': hiredAt,
      if (commissionCurrency != null) 'commission_currency': commissionCurrency,
      if (commissionMinor != null) 'commission_minor': commissionMinor,
      if (commissionBasisPoints != null)
        'commission_basis_points': commissionBasisPoints,
      if (offerSalaryMinor != null) 'offer_salary_minor': offerSalaryMinor,
      if (commissionPaidAt != null) 'commission_paid_at': commissionPaidAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ApplicationsCompanion copyWith({
    Value<int>? id,
    Value<int>? jobId,
    Value<int>? candidateId,
    Value<ApplicationStage>? stage,
    Value<int?>? rating,
    Value<DateTime>? appliedAt,
    Value<DateTime?>? hiredAt,
    Value<String?>? commissionCurrency,
    Value<int?>? commissionMinor,
    Value<int?>? commissionBasisPoints,
    Value<int?>? offerSalaryMinor,
    Value<DateTime?>? commissionPaidAt,
    Value<DateTime>? updatedAt,
  }) {
    return ApplicationsCompanion(
      id: id ?? this.id,
      jobId: jobId ?? this.jobId,
      candidateId: candidateId ?? this.candidateId,
      stage: stage ?? this.stage,
      rating: rating ?? this.rating,
      appliedAt: appliedAt ?? this.appliedAt,
      hiredAt: hiredAt ?? this.hiredAt,
      commissionCurrency: commissionCurrency ?? this.commissionCurrency,
      commissionMinor: commissionMinor ?? this.commissionMinor,
      commissionBasisPoints:
          commissionBasisPoints ?? this.commissionBasisPoints,
      offerSalaryMinor: offerSalaryMinor ?? this.offerSalaryMinor,
      commissionPaidAt: commissionPaidAt ?? this.commissionPaidAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (jobId.present) {
      map['job_id'] = Variable<int>(jobId.value);
    }
    if (candidateId.present) {
      map['candidate_id'] = Variable<int>(candidateId.value);
    }
    if (stage.present) {
      map['stage'] = Variable<String>(
        $ApplicationsTable.$converterstage.toSql(stage.value),
      );
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (appliedAt.present) {
      map['applied_at'] = Variable<DateTime>(appliedAt.value);
    }
    if (hiredAt.present) {
      map['hired_at'] = Variable<DateTime>(hiredAt.value);
    }
    if (commissionCurrency.present) {
      map['commission_currency'] = Variable<String>(commissionCurrency.value);
    }
    if (commissionMinor.present) {
      map['commission_minor'] = Variable<int>(commissionMinor.value);
    }
    if (commissionBasisPoints.present) {
      map['commission_basis_points'] = Variable<int>(
        commissionBasisPoints.value,
      );
    }
    if (offerSalaryMinor.present) {
      map['offer_salary_minor'] = Variable<int>(offerSalaryMinor.value);
    }
    if (commissionPaidAt.present) {
      map['commission_paid_at'] = Variable<DateTime>(commissionPaidAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ApplicationsCompanion(')
          ..write('id: $id, ')
          ..write('jobId: $jobId, ')
          ..write('candidateId: $candidateId, ')
          ..write('stage: $stage, ')
          ..write('rating: $rating, ')
          ..write('appliedAt: $appliedAt, ')
          ..write('hiredAt: $hiredAt, ')
          ..write('commissionCurrency: $commissionCurrency, ')
          ..write('commissionMinor: $commissionMinor, ')
          ..write('commissionBasisPoints: $commissionBasisPoints, ')
          ..write('offerSalaryMinor: $offerSalaryMinor, ')
          ..write('commissionPaidAt: $commissionPaidAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ActivitiesTable extends Activities
    with TableInfo<$ActivitiesTable, Activity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _applicationIdMeta = const VerificationMeta(
    'applicationId',
  );
  @override
  late final GeneratedColumn<int> applicationId = GeneratedColumn<int>(
    'application_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES applications (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _recruiterIdMeta = const VerificationMeta(
    'recruiterId',
  );
  @override
  late final GeneratedColumn<int> recruiterId = GeneratedColumn<int>(
    'recruiter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ActivityType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ActivityType>($ActivitiesTable.$convertertype);
  @override
  late final GeneratedColumnWithTypeConverter<InterviewMode?, String>
  interviewMode = GeneratedColumn<String>(
    'interview_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<InterviewMode?>($ActivitiesTable.$converterinterviewModen);
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta(
    'scheduledAt',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledAt = GeneratedColumn<DateTime>(
    'scheduled_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderMinutesMeta = const VerificationMeta(
    'reminderMinutes',
  );
  @override
  late final GeneratedColumn<int> reminderMinutes = GeneratedColumn<int>(
    'reminder_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    applicationId,
    recruiterId,
    type,
    interviewMode,
    content,
    scheduledAt,
    reminderMinutes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<Activity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('application_id')) {
      context.handle(
        _applicationIdMeta,
        applicationId.isAcceptableOrUnknown(
          data['application_id']!,
          _applicationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_applicationIdMeta);
    }
    if (data.containsKey('recruiter_id')) {
      context.handle(
        _recruiterIdMeta,
        recruiterId.isAcceptableOrUnknown(
          data['recruiter_id']!,
          _recruiterIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recruiterIdMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(
          data['scheduled_at']!,
          _scheduledAtMeta,
        ),
      );
    }
    if (data.containsKey('reminder_minutes')) {
      context.handle(
        _reminderMinutesMeta,
        reminderMinutes.isAcceptableOrUnknown(
          data['reminder_minutes']!,
          _reminderMinutesMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Activity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Activity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      applicationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}application_id'],
      )!,
      recruiterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recruiter_id'],
      )!,
      type: $ActivitiesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      interviewMode: $ActivitiesTable.$converterinterviewModen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}interview_mode'],
        ),
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      scheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_at'],
      ),
      reminderMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minutes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ActivitiesTable createAlias(String alias) {
    return $ActivitiesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ActivityType, String, String> $convertertype =
      const EnumNameConverter<ActivityType>(ActivityType.values);
  static JsonTypeConverter2<InterviewMode, String, String>
  $converterinterviewMode = const EnumNameConverter<InterviewMode>(
    InterviewMode.values,
  );
  static JsonTypeConverter2<InterviewMode?, String?, String?>
  $converterinterviewModen = JsonTypeConverter2.asNullable(
    $converterinterviewMode,
  );
}

class Activity extends DataClass implements Insertable<Activity> {
  final int id;
  final int applicationId;
  final int recruiterId;
  final ActivityType type;

  /// Only used when [type] is interview.
  final InterviewMode? interviewMode;
  final String content;
  final DateTime? scheduledAt;
  final int? reminderMinutes;
  final DateTime createdAt;
  const Activity({
    required this.id,
    required this.applicationId,
    required this.recruiterId,
    required this.type,
    this.interviewMode,
    required this.content,
    this.scheduledAt,
    this.reminderMinutes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['application_id'] = Variable<int>(applicationId);
    map['recruiter_id'] = Variable<int>(recruiterId);
    {
      map['type'] = Variable<String>(
        $ActivitiesTable.$convertertype.toSql(type),
      );
    }
    if (!nullToAbsent || interviewMode != null) {
      map['interview_mode'] = Variable<String>(
        $ActivitiesTable.$converterinterviewModen.toSql(interviewMode),
      );
    }
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || scheduledAt != null) {
      map['scheduled_at'] = Variable<DateTime>(scheduledAt);
    }
    if (!nullToAbsent || reminderMinutes != null) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ActivitiesCompanion(
      id: Value(id),
      applicationId: Value(applicationId),
      recruiterId: Value(recruiterId),
      type: Value(type),
      interviewMode: interviewMode == null && nullToAbsent
          ? const Value.absent()
          : Value(interviewMode),
      content: Value(content),
      scheduledAt: scheduledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledAt),
      reminderMinutes: reminderMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderMinutes),
      createdAt: Value(createdAt),
    );
  }

  factory Activity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Activity(
      id: serializer.fromJson<int>(json['id']),
      applicationId: serializer.fromJson<int>(json['applicationId']),
      recruiterId: serializer.fromJson<int>(json['recruiterId']),
      type: $ActivitiesTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      interviewMode: $ActivitiesTable.$converterinterviewModen.fromJson(
        serializer.fromJson<String?>(json['interviewMode']),
      ),
      content: serializer.fromJson<String>(json['content']),
      scheduledAt: serializer.fromJson<DateTime?>(json['scheduledAt']),
      reminderMinutes: serializer.fromJson<int?>(json['reminderMinutes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'applicationId': serializer.toJson<int>(applicationId),
      'recruiterId': serializer.toJson<int>(recruiterId),
      'type': serializer.toJson<String>(
        $ActivitiesTable.$convertertype.toJson(type),
      ),
      'interviewMode': serializer.toJson<String?>(
        $ActivitiesTable.$converterinterviewModen.toJson(interviewMode),
      ),
      'content': serializer.toJson<String>(content),
      'scheduledAt': serializer.toJson<DateTime?>(scheduledAt),
      'reminderMinutes': serializer.toJson<int?>(reminderMinutes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Activity copyWith({
    int? id,
    int? applicationId,
    int? recruiterId,
    ActivityType? type,
    Value<InterviewMode?> interviewMode = const Value.absent(),
    String? content,
    Value<DateTime?> scheduledAt = const Value.absent(),
    Value<int?> reminderMinutes = const Value.absent(),
    DateTime? createdAt,
  }) => Activity(
    id: id ?? this.id,
    applicationId: applicationId ?? this.applicationId,
    recruiterId: recruiterId ?? this.recruiterId,
    type: type ?? this.type,
    interviewMode: interviewMode.present
        ? interviewMode.value
        : this.interviewMode,
    content: content ?? this.content,
    scheduledAt: scheduledAt.present ? scheduledAt.value : this.scheduledAt,
    reminderMinutes: reminderMinutes.present
        ? reminderMinutes.value
        : this.reminderMinutes,
    createdAt: createdAt ?? this.createdAt,
  );
  Activity copyWithCompanion(ActivitiesCompanion data) {
    return Activity(
      id: data.id.present ? data.id.value : this.id,
      applicationId: data.applicationId.present
          ? data.applicationId.value
          : this.applicationId,
      recruiterId: data.recruiterId.present
          ? data.recruiterId.value
          : this.recruiterId,
      type: data.type.present ? data.type.value : this.type,
      interviewMode: data.interviewMode.present
          ? data.interviewMode.value
          : this.interviewMode,
      content: data.content.present ? data.content.value : this.content,
      scheduledAt: data.scheduledAt.present
          ? data.scheduledAt.value
          : this.scheduledAt,
      reminderMinutes: data.reminderMinutes.present
          ? data.reminderMinutes.value
          : this.reminderMinutes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Activity(')
          ..write('id: $id, ')
          ..write('applicationId: $applicationId, ')
          ..write('recruiterId: $recruiterId, ')
          ..write('type: $type, ')
          ..write('interviewMode: $interviewMode, ')
          ..write('content: $content, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    applicationId,
    recruiterId,
    type,
    interviewMode,
    content,
    scheduledAt,
    reminderMinutes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Activity &&
          other.id == this.id &&
          other.applicationId == this.applicationId &&
          other.recruiterId == this.recruiterId &&
          other.type == this.type &&
          other.interviewMode == this.interviewMode &&
          other.content == this.content &&
          other.scheduledAt == this.scheduledAt &&
          other.reminderMinutes == this.reminderMinutes &&
          other.createdAt == this.createdAt);
}

class ActivitiesCompanion extends UpdateCompanion<Activity> {
  final Value<int> id;
  final Value<int> applicationId;
  final Value<int> recruiterId;
  final Value<ActivityType> type;
  final Value<InterviewMode?> interviewMode;
  final Value<String> content;
  final Value<DateTime?> scheduledAt;
  final Value<int?> reminderMinutes;
  final Value<DateTime> createdAt;
  const ActivitiesCompanion({
    this.id = const Value.absent(),
    this.applicationId = const Value.absent(),
    this.recruiterId = const Value.absent(),
    this.type = const Value.absent(),
    this.interviewMode = const Value.absent(),
    this.content = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ActivitiesCompanion.insert({
    this.id = const Value.absent(),
    required int applicationId,
    required int recruiterId,
    required ActivityType type,
    this.interviewMode = const Value.absent(),
    required String content,
    this.scheduledAt = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : applicationId = Value(applicationId),
       recruiterId = Value(recruiterId),
       type = Value(type),
       content = Value(content);
  static Insertable<Activity> custom({
    Expression<int>? id,
    Expression<int>? applicationId,
    Expression<int>? recruiterId,
    Expression<String>? type,
    Expression<String>? interviewMode,
    Expression<String>? content,
    Expression<DateTime>? scheduledAt,
    Expression<int>? reminderMinutes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (applicationId != null) 'application_id': applicationId,
      if (recruiterId != null) 'recruiter_id': recruiterId,
      if (type != null) 'type': type,
      if (interviewMode != null) 'interview_mode': interviewMode,
      if (content != null) 'content': content,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (reminderMinutes != null) 'reminder_minutes': reminderMinutes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ActivitiesCompanion copyWith({
    Value<int>? id,
    Value<int>? applicationId,
    Value<int>? recruiterId,
    Value<ActivityType>? type,
    Value<InterviewMode?>? interviewMode,
    Value<String>? content,
    Value<DateTime?>? scheduledAt,
    Value<int?>? reminderMinutes,
    Value<DateTime>? createdAt,
  }) {
    return ActivitiesCompanion(
      id: id ?? this.id,
      applicationId: applicationId ?? this.applicationId,
      recruiterId: recruiterId ?? this.recruiterId,
      type: type ?? this.type,
      interviewMode: interviewMode ?? this.interviewMode,
      content: content ?? this.content,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (applicationId.present) {
      map['application_id'] = Variable<int>(applicationId.value);
    }
    if (recruiterId.present) {
      map['recruiter_id'] = Variable<int>(recruiterId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $ActivitiesTable.$convertertype.toSql(type.value),
      );
    }
    if (interviewMode.present) {
      map['interview_mode'] = Variable<String>(
        $ActivitiesTable.$converterinterviewModen.toSql(interviewMode.value),
      );
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<DateTime>(scheduledAt.value);
    }
    if (reminderMinutes.present) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('applicationId: $applicationId, ')
          ..write('recruiterId: $recruiterId, ')
          ..write('type: $type, ')
          ..write('interviewMode: $interviewMode, ')
          ..write('content: $content, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $InterviewEvaluationsTable extends InterviewEvaluations
    with TableInfo<$InterviewEvaluationsTable, InterviewEvaluation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InterviewEvaluationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _interviewIdMeta = const VerificationMeta(
    'interviewId',
  );
  @override
  late final GeneratedColumn<int> interviewId = GeneratedColumn<int>(
    'interview_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES activities (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _skillsMeta = const VerificationMeta('skills');
  @override
  late final GeneratedColumn<String> skills = GeneratedColumn<String>(
    'skills',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _strengthsMeta = const VerificationMeta(
    'strengths',
  );
  @override
  late final GeneratedColumn<String> strengths = GeneratedColumn<String>(
    'strengths',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recommendationMeta = const VerificationMeta(
    'recommendation',
  );
  @override
  late final GeneratedColumn<String> recommendation = GeneratedColumn<String>(
    'recommendation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    interviewId,
    skills,
    strengths,
    notes,
    recommendation,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'interview_evaluations';
  @override
  VerificationContext validateIntegrity(
    Insertable<InterviewEvaluation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('interview_id')) {
      context.handle(
        _interviewIdMeta,
        interviewId.isAcceptableOrUnknown(
          data['interview_id']!,
          _interviewIdMeta,
        ),
      );
    }
    if (data.containsKey('skills')) {
      context.handle(
        _skillsMeta,
        skills.isAcceptableOrUnknown(data['skills']!, _skillsMeta),
      );
    } else if (isInserting) {
      context.missing(_skillsMeta);
    }
    if (data.containsKey('strengths')) {
      context.handle(
        _strengthsMeta,
        strengths.isAcceptableOrUnknown(data['strengths']!, _strengthsMeta),
      );
    } else if (isInserting) {
      context.missing(_strengthsMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    } else if (isInserting) {
      context.missing(_notesMeta);
    }
    if (data.containsKey('recommendation')) {
      context.handle(
        _recommendationMeta,
        recommendation.isAcceptableOrUnknown(
          data['recommendation']!,
          _recommendationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recommendationMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {interviewId};
  @override
  InterviewEvaluation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InterviewEvaluation(
      interviewId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interview_id'],
      )!,
      skills: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skills'],
      )!,
      strengths: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strengths'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      recommendation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recommendation'],
      )!,
    );
  }

  @override
  $InterviewEvaluationsTable createAlias(String alias) {
    return $InterviewEvaluationsTable(attachedDatabase, alias);
  }
}

class InterviewEvaluation extends DataClass
    implements Insertable<InterviewEvaluation> {
  final int interviewId;
  final String skills;
  final String strengths;
  final String notes;
  final String recommendation;
  const InterviewEvaluation({
    required this.interviewId,
    required this.skills,
    required this.strengths,
    required this.notes,
    required this.recommendation,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['interview_id'] = Variable<int>(interviewId);
    map['skills'] = Variable<String>(skills);
    map['strengths'] = Variable<String>(strengths);
    map['notes'] = Variable<String>(notes);
    map['recommendation'] = Variable<String>(recommendation);
    return map;
  }

  InterviewEvaluationsCompanion toCompanion(bool nullToAbsent) {
    return InterviewEvaluationsCompanion(
      interviewId: Value(interviewId),
      skills: Value(skills),
      strengths: Value(strengths),
      notes: Value(notes),
      recommendation: Value(recommendation),
    );
  }

  factory InterviewEvaluation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InterviewEvaluation(
      interviewId: serializer.fromJson<int>(json['interviewId']),
      skills: serializer.fromJson<String>(json['skills']),
      strengths: serializer.fromJson<String>(json['strengths']),
      notes: serializer.fromJson<String>(json['notes']),
      recommendation: serializer.fromJson<String>(json['recommendation']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'interviewId': serializer.toJson<int>(interviewId),
      'skills': serializer.toJson<String>(skills),
      'strengths': serializer.toJson<String>(strengths),
      'notes': serializer.toJson<String>(notes),
      'recommendation': serializer.toJson<String>(recommendation),
    };
  }

  InterviewEvaluation copyWith({
    int? interviewId,
    String? skills,
    String? strengths,
    String? notes,
    String? recommendation,
  }) => InterviewEvaluation(
    interviewId: interviewId ?? this.interviewId,
    skills: skills ?? this.skills,
    strengths: strengths ?? this.strengths,
    notes: notes ?? this.notes,
    recommendation: recommendation ?? this.recommendation,
  );
  InterviewEvaluation copyWithCompanion(InterviewEvaluationsCompanion data) {
    return InterviewEvaluation(
      interviewId: data.interviewId.present
          ? data.interviewId.value
          : this.interviewId,
      skills: data.skills.present ? data.skills.value : this.skills,
      strengths: data.strengths.present ? data.strengths.value : this.strengths,
      notes: data.notes.present ? data.notes.value : this.notes,
      recommendation: data.recommendation.present
          ? data.recommendation.value
          : this.recommendation,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InterviewEvaluation(')
          ..write('interviewId: $interviewId, ')
          ..write('skills: $skills, ')
          ..write('strengths: $strengths, ')
          ..write('notes: $notes, ')
          ..write('recommendation: $recommendation')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(interviewId, skills, strengths, notes, recommendation);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InterviewEvaluation &&
          other.interviewId == this.interviewId &&
          other.skills == this.skills &&
          other.strengths == this.strengths &&
          other.notes == this.notes &&
          other.recommendation == this.recommendation);
}

class InterviewEvaluationsCompanion
    extends UpdateCompanion<InterviewEvaluation> {
  final Value<int> interviewId;
  final Value<String> skills;
  final Value<String> strengths;
  final Value<String> notes;
  final Value<String> recommendation;
  const InterviewEvaluationsCompanion({
    this.interviewId = const Value.absent(),
    this.skills = const Value.absent(),
    this.strengths = const Value.absent(),
    this.notes = const Value.absent(),
    this.recommendation = const Value.absent(),
  });
  InterviewEvaluationsCompanion.insert({
    this.interviewId = const Value.absent(),
    required String skills,
    required String strengths,
    required String notes,
    required String recommendation,
  }) : skills = Value(skills),
       strengths = Value(strengths),
       notes = Value(notes),
       recommendation = Value(recommendation);
  static Insertable<InterviewEvaluation> custom({
    Expression<int>? interviewId,
    Expression<String>? skills,
    Expression<String>? strengths,
    Expression<String>? notes,
    Expression<String>? recommendation,
  }) {
    return RawValuesInsertable({
      if (interviewId != null) 'interview_id': interviewId,
      if (skills != null) 'skills': skills,
      if (strengths != null) 'strengths': strengths,
      if (notes != null) 'notes': notes,
      if (recommendation != null) 'recommendation': recommendation,
    });
  }

  InterviewEvaluationsCompanion copyWith({
    Value<int>? interviewId,
    Value<String>? skills,
    Value<String>? strengths,
    Value<String>? notes,
    Value<String>? recommendation,
  }) {
    return InterviewEvaluationsCompanion(
      interviewId: interviewId ?? this.interviewId,
      skills: skills ?? this.skills,
      strengths: strengths ?? this.strengths,
      notes: notes ?? this.notes,
      recommendation: recommendation ?? this.recommendation,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (interviewId.present) {
      map['interview_id'] = Variable<int>(interviewId.value);
    }
    if (skills.present) {
      map['skills'] = Variable<String>(skills.value);
    }
    if (strengths.present) {
      map['strengths'] = Variable<String>(strengths.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (recommendation.present) {
      map['recommendation'] = Variable<String>(recommendation.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InterviewEvaluationsCompanion(')
          ..write('interviewId: $interviewId, ')
          ..write('skills: $skills, ')
          ..write('strengths: $strengths, ')
          ..write('notes: $notes, ')
          ..write('recommendation: $recommendation')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $JobsTable jobs = $JobsTable(this);
  late final $CandidatesTable candidates = $CandidatesTable(this);
  late final $ApplicationsTable applications = $ApplicationsTable(this);
  late final $ActivitiesTable activities = $ActivitiesTable(this);
  late final $InterviewEvaluationsTable interviewEvaluations =
      $InterviewEvaluationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    jobs,
    candidates,
    applications,
    activities,
    interviewEvaluations,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'jobs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('applications', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'candidates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('applications', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'applications',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('activities', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'activities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('interview_evaluations', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  Value<int> id,
  required String fullName,
  required String email,
  required String passwordHash,
  Value<DateTime> createdAt,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<int> id,
  Value<String> fullName,
  Value<String> email,
  Value<String> passwordHash,
  Value<DateTime> createdAt,
});

final class $$UsersTableReferences
    extends BaseReferences<_$AppDatabase, $UsersTable, User> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$JobsTable, List<Job>> _jobsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.jobs,
    aliasName: 'users__id__jobs__created_by',
  );

  $$JobsTableProcessedTableManager get jobsRefs {
    final manager = $$JobsTableTableManager(
      $_db,
      $_db.jobs,
    ).filter((f) => f.createdBy.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_jobsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ActivitiesTable, List<Activity>>
  _activitiesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.activities,
    aliasName: 'users__id__activities__recruiter_id',
  );

  $$ActivitiesTableProcessedTableManager get activitiesRefs {
    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.recruiterId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_activitiesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> jobsRefs(
    Expression<bool> Function($$JobsTableFilterComposer f) f,
  ) {
    final $$JobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.createdBy,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableFilterComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> activitiesRefs(
    Expression<bool> Function($$ActivitiesTableFilterComposer f) f,
  ) {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.recruiterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> jobsRefs<T extends Object>(
    Expression<T> Function($$JobsTableAnnotationComposer a) f,
  ) {
    final $$JobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.createdBy,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableAnnotationComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> activitiesRefs<T extends Object>(
    Expression<T> Function($$ActivitiesTableAnnotationComposer a) f,
  ) {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.recruiterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, $$UsersTableReferences),
          User,
          PrefetchHooks Function({bool jobsRefs, bool activitiesRefs})
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> passwordHash = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                fullName: fullName,
                email: email,
                passwordHash: passwordHash,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String fullName,
                required String email,
                required String passwordHash,
                Value<DateTime> createdAt = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                fullName: fullName,
                email: email,
                passwordHash: passwordHash,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsersTable, User>(table),
                  $$UsersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({jobsRefs = false, activitiesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (jobsRefs) db.jobs,
                if (activitiesRefs) db.activities,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (jobsRefs)
                    await $_getPrefetchedDataByColumns<
                      User,
                      $UsersTable,
                      Job,
                      $JobsTable
                    >(
                      currentTable: table,
                      referencedTable: $$UsersTableReferences._jobsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$UsersTableReferences(db, table, p0).jobsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'created_by',
                      typedResults: items,
                    ),
                  if (activitiesRefs)
                    await $_getPrefetchedDataByColumns<
                      User,
                      $UsersTable,
                      Activity,
                      $ActivitiesTable
                    >(
                      currentTable: table,
                      referencedTable: $$UsersTableReferences
                          ._activitiesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$UsersTableReferences(db, table, p0).activitiesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'recruiter_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, $$UsersTableReferences),
      User,
      PrefetchHooks Function({bool jobsRefs, bool activitiesRefs})
    >;
typedef $$JobsTableCreateCompanionBuilder = JobsCompanion Function({
  Value<int> id,
  Value<DateTime?> archivedAt,
  required int createdBy,
  required String title,
  required String department,
  required WorkType workType,
  required String description,
  Value<JobStatus> status,
  Value<DateTime> createdAt,
});
typedef $$JobsTableUpdateCompanionBuilder = JobsCompanion Function({
  Value<int> id,
  Value<DateTime?> archivedAt,
  Value<int> createdBy,
  Value<String> title,
  Value<String> department,
  Value<WorkType> workType,
  Value<String> description,
  Value<JobStatus> status,
  Value<DateTime> createdAt,
});

final class $$JobsTableReferences
    extends BaseReferences<_$AppDatabase, $JobsTable, Job> {
  $$JobsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _createdByTable(_$AppDatabase db) =>
      db.users.createAlias('jobs__created_by__users__id');

  $$UsersTableProcessedTableManager get createdBy {
    final $_column = $_itemColumn<int>('created_by')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_createdByTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ApplicationsTable, List<Application>>
  _applicationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.applications,
    aliasName: 'jobs__id__applications__job_id',
  );

  $$ApplicationsTableProcessedTableManager get applicationsRefs {
    final manager = $$ApplicationsTableTableManager(
      $_db,
      $_db.applications,
    ).filter((f) => f.jobId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_applicationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$JobsTableFilterComposer extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<WorkType, WorkType, String> get workType =>
      $composableBuilder(
        column: $table.workType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<JobStatus, JobStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get createdBy {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> applicationsRefs(
    Expression<bool> Function($$ApplicationsTableFilterComposer f) f,
  ) {
    final $$ApplicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableFilterComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$JobsTableOrderingComposer extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workType => $composableBuilder(
    column: $table.workType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get createdBy {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<WorkType, String> get workType =>
      $composableBuilder(column: $table.workType, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<JobStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$UsersTableAnnotationComposer get createdBy {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> applicationsRefs<T extends Object>(
    Expression<T> Function($$ApplicationsTableAnnotationComposer a) f,
  ) {
    final $$ApplicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$JobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JobsTable,
          Job,
          $$JobsTableFilterComposer,
          $$JobsTableOrderingComposer,
          $$JobsTableAnnotationComposer,
          $$JobsTableCreateCompanionBuilder,
          $$JobsTableUpdateCompanionBuilder,
          (Job, $$JobsTableReferences),
          Job,
          PrefetchHooks Function({bool createdBy, bool applicationsRefs})
        > {
  $$JobsTableTableManager(_$AppDatabase db, $JobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<int> createdBy = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> department = const Value.absent(),
                Value<WorkType> workType = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<JobStatus> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => JobsCompanion(
                id: id,
                archivedAt: archivedAt,
                createdBy: createdBy,
                title: title,
                department: department,
                workType: workType,
                description: description,
                status: status,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                required int createdBy,
                required String title,
                required String department,
                required WorkType workType,
                required String description,
                Value<JobStatus> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => JobsCompanion.insert(
                id: id,
                archivedAt: archivedAt,
                createdBy: createdBy,
                title: title,
                department: department,
                workType: workType,
                description: description,
                status: status,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JobsTable, Job>(table),
                  $$JobsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({createdBy = false, applicationsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (applicationsRefs) db.applications,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (createdBy) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.createdBy,
                            referencedTable: $$JobsTableReferences
                                ._createdByTable(db),
                            referencedColumn: $$JobsTableReferences
                                ._createdByTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (applicationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Job,
                          $JobsTable,
                          Application,
                          $ApplicationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$JobsTableReferences
                              ._applicationsRefsTable(db),
                          managerFromTypedResult: (p0) => $$JobsTableReferences(
                            db,
                            table,
                            p0,
                          ).applicationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'job_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$JobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JobsTable,
      Job,
      $$JobsTableFilterComposer,
      $$JobsTableOrderingComposer,
      $$JobsTableAnnotationComposer,
      $$JobsTableCreateCompanionBuilder,
      $$JobsTableUpdateCompanionBuilder,
      (Job, $$JobsTableReferences),
      Job,
      PrefetchHooks Function({bool createdBy, bool applicationsRefs})
    >;
typedef $$CandidatesTableCreateCompanionBuilder = CandidatesCompanion Function({
  Value<int> id,
  Value<DateTime?> archivedAt,
  required String fullName,
  required String email,
  Value<String?> phone,
  Value<String?> currentTitle,
  Value<String?> resumeFile,
  Value<String> skills,
  Value<String?> resumeUrl,
  required CandidateSource source,
  Value<DateTime> createdAt,
});
typedef $$CandidatesTableUpdateCompanionBuilder = CandidatesCompanion Function({
  Value<int> id,
  Value<DateTime?> archivedAt,
  Value<String> fullName,
  Value<String> email,
  Value<String?> phone,
  Value<String?> currentTitle,
  Value<String?> resumeFile,
  Value<String> skills,
  Value<String?> resumeUrl,
  Value<CandidateSource> source,
  Value<DateTime> createdAt,
});

final class $$CandidatesTableReferences
    extends BaseReferences<_$AppDatabase, $CandidatesTable, Candidate> {
  $$CandidatesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ApplicationsTable, List<Application>>
  _applicationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.applications,
    aliasName: 'candidates__id__applications__candidate_id',
  );

  $$ApplicationsTableProcessedTableManager get applicationsRefs {
    final manager = $$ApplicationsTableTableManager(
      $_db,
      $_db.applications,
    ).filter((f) => f.candidateId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_applicationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CandidatesTableFilterComposer
    extends Composer<_$AppDatabase, $CandidatesTable> {
  $$CandidatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentTitle => $composableBuilder(
    column: $table.currentTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resumeFile => $composableBuilder(
    column: $table.resumeFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skills => $composableBuilder(
    column: $table.skills,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resumeUrl => $composableBuilder(
    column: $table.resumeUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CandidateSource, CandidateSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> applicationsRefs(
    Expression<bool> Function($$ApplicationsTableFilterComposer f) f,
  ) {
    final $$ApplicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.candidateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableFilterComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CandidatesTableOrderingComposer
    extends Composer<_$AppDatabase, $CandidatesTable> {
  $$CandidatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentTitle => $composableBuilder(
    column: $table.currentTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resumeFile => $composableBuilder(
    column: $table.resumeFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skills => $composableBuilder(
    column: $table.skills,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resumeUrl => $composableBuilder(
    column: $table.resumeUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CandidatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CandidatesTable> {
  $$CandidatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get currentTitle => $composableBuilder(
    column: $table.currentTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resumeFile => $composableBuilder(
    column: $table.resumeFile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get skills =>
      $composableBuilder(column: $table.skills, builder: (column) => column);

  GeneratedColumn<String> get resumeUrl =>
      $composableBuilder(column: $table.resumeUrl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CandidateSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> applicationsRefs<T extends Object>(
    Expression<T> Function($$ApplicationsTableAnnotationComposer a) f,
  ) {
    final $$ApplicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.candidateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CandidatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CandidatesTable,
          Candidate,
          $$CandidatesTableFilterComposer,
          $$CandidatesTableOrderingComposer,
          $$CandidatesTableAnnotationComposer,
          $$CandidatesTableCreateCompanionBuilder,
          $$CandidatesTableUpdateCompanionBuilder,
          (Candidate, $$CandidatesTableReferences),
          Candidate,
          PrefetchHooks Function({bool applicationsRefs})
        > {
  $$CandidatesTableTableManager(_$AppDatabase db, $CandidatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CandidatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CandidatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CandidatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> currentTitle = const Value.absent(),
                Value<String?> resumeFile = const Value.absent(),
                Value<String> skills = const Value.absent(),
                Value<String?> resumeUrl = const Value.absent(),
                Value<CandidateSource> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CandidatesCompanion(
                id: id,
                archivedAt: archivedAt,
                fullName: fullName,
                email: email,
                phone: phone,
                currentTitle: currentTitle,
                resumeFile: resumeFile,
                skills: skills,
                resumeUrl: resumeUrl,
                source: source,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                required String fullName,
                required String email,
                Value<String?> phone = const Value.absent(),
                Value<String?> currentTitle = const Value.absent(),
                Value<String?> resumeFile = const Value.absent(),
                Value<String> skills = const Value.absent(),
                Value<String?> resumeUrl = const Value.absent(),
                required CandidateSource source,
                Value<DateTime> createdAt = const Value.absent(),
              }) => CandidatesCompanion.insert(
                id: id,
                archivedAt: archivedAt,
                fullName: fullName,
                email: email,
                phone: phone,
                currentTitle: currentTitle,
                resumeFile: resumeFile,
                skills: skills,
                resumeUrl: resumeUrl,
                source: source,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CandidatesTable, Candidate>(table),
                  $$CandidatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({applicationsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (applicationsRefs) db.applications],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (applicationsRefs)
                    await $_getPrefetchedDataByColumns<
                      Candidate,
                      $CandidatesTable,
                      Application,
                      $ApplicationsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CandidatesTableReferences
                          ._applicationsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CandidatesTableReferences(
                            db,
                            table,
                            p0,
                          ).applicationsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'candidate_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CandidatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CandidatesTable,
      Candidate,
      $$CandidatesTableFilterComposer,
      $$CandidatesTableOrderingComposer,
      $$CandidatesTableAnnotationComposer,
      $$CandidatesTableCreateCompanionBuilder,
      $$CandidatesTableUpdateCompanionBuilder,
      (Candidate, $$CandidatesTableReferences),
      Candidate,
      PrefetchHooks Function({bool applicationsRefs})
    >;
typedef $$ApplicationsTableCreateCompanionBuilder =
    ApplicationsCompanion Function({
      Value<int> id,
      required int jobId,
      required int candidateId,
      Value<ApplicationStage> stage,
      Value<int?> rating,
      Value<DateTime> appliedAt,
      Value<DateTime?> hiredAt,
      Value<String?> commissionCurrency,
      Value<int?> commissionMinor,
      Value<int?> commissionBasisPoints,
      Value<int?> offerSalaryMinor,
      Value<DateTime?> commissionPaidAt,
      Value<DateTime> updatedAt,
    });
typedef $$ApplicationsTableUpdateCompanionBuilder =
    ApplicationsCompanion Function({
      Value<int> id,
      Value<int> jobId,
      Value<int> candidateId,
      Value<ApplicationStage> stage,
      Value<int?> rating,
      Value<DateTime> appliedAt,
      Value<DateTime?> hiredAt,
      Value<String?> commissionCurrency,
      Value<int?> commissionMinor,
      Value<int?> commissionBasisPoints,
      Value<int?> offerSalaryMinor,
      Value<DateTime?> commissionPaidAt,
      Value<DateTime> updatedAt,
    });

final class $$ApplicationsTableReferences
    extends BaseReferences<_$AppDatabase, $ApplicationsTable, Application> {
  $$ApplicationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $JobsTable _jobIdTable(_$AppDatabase db) =>
      db.jobs.createAlias('applications__job_id__jobs__id');

  $$JobsTableProcessedTableManager get jobId {
    final $_column = $_itemColumn<int>('job_id')!;

    final manager = $$JobsTableTableManager(
      $_db,
      $_db.jobs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_jobIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CandidatesTable _candidateIdTable(_$AppDatabase db) =>
      db.candidates.createAlias('applications__candidate_id__candidates__id');

  $$CandidatesTableProcessedTableManager get candidateId {
    final $_column = $_itemColumn<int>('candidate_id')!;

    final manager = $$CandidatesTableTableManager(
      $_db,
      $_db.candidates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_candidateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ActivitiesTable, List<Activity>>
  _activitiesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.activities,
    aliasName: 'applications__id__activities__application_id',
  );

  $$ActivitiesTableProcessedTableManager get activitiesRefs {
    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.applicationId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_activitiesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ApplicationsTableFilterComposer
    extends Composer<_$AppDatabase, $ApplicationsTable> {
  $$ApplicationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ApplicationStage, ApplicationStage, String>
  get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get appliedAt => $composableBuilder(
    column: $table.appliedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get hiredAt => $composableBuilder(
    column: $table.hiredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get commissionCurrency => $composableBuilder(
    column: $table.commissionCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get commissionMinor => $composableBuilder(
    column: $table.commissionMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get commissionBasisPoints => $composableBuilder(
    column: $table.commissionBasisPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get offerSalaryMinor => $composableBuilder(
    column: $table.offerSalaryMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get commissionPaidAt => $composableBuilder(
    column: $table.commissionPaidAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$JobsTableFilterComposer get jobId {
    final $$JobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableFilterComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CandidatesTableFilterComposer get candidateId {
    final $$CandidatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.candidateId,
      referencedTable: $db.candidates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CandidatesTableFilterComposer(
            $db: $db,
            $table: $db.candidates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> activitiesRefs(
    Expression<bool> Function($$ActivitiesTableFilterComposer f) f,
  ) {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.applicationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ApplicationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ApplicationsTable> {
  $$ApplicationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get appliedAt => $composableBuilder(
    column: $table.appliedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get hiredAt => $composableBuilder(
    column: $table.hiredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get commissionCurrency => $composableBuilder(
    column: $table.commissionCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get commissionMinor => $composableBuilder(
    column: $table.commissionMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get commissionBasisPoints => $composableBuilder(
    column: $table.commissionBasisPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offerSalaryMinor => $composableBuilder(
    column: $table.offerSalaryMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get commissionPaidAt => $composableBuilder(
    column: $table.commissionPaidAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$JobsTableOrderingComposer get jobId {
    final $$JobsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableOrderingComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CandidatesTableOrderingComposer get candidateId {
    final $$CandidatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.candidateId,
      referencedTable: $db.candidates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CandidatesTableOrderingComposer(
            $db: $db,
            $table: $db.candidates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ApplicationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ApplicationsTable> {
  $$ApplicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ApplicationStage, String> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<DateTime> get appliedAt =>
      $composableBuilder(column: $table.appliedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get hiredAt =>
      $composableBuilder(column: $table.hiredAt, builder: (column) => column);

  GeneratedColumn<String> get commissionCurrency => $composableBuilder(
    column: $table.commissionCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<int> get commissionMinor => $composableBuilder(
    column: $table.commissionMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get commissionBasisPoints => $composableBuilder(
    column: $table.commissionBasisPoints,
    builder: (column) => column,
  );

  GeneratedColumn<int> get offerSalaryMinor => $composableBuilder(
    column: $table.offerSalaryMinor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get commissionPaidAt => $composableBuilder(
    column: $table.commissionPaidAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$JobsTableAnnotationComposer get jobId {
    final $$JobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableAnnotationComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CandidatesTableAnnotationComposer get candidateId {
    final $$CandidatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.candidateId,
      referencedTable: $db.candidates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CandidatesTableAnnotationComposer(
            $db: $db,
            $table: $db.candidates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> activitiesRefs<T extends Object>(
    Expression<T> Function($$ActivitiesTableAnnotationComposer a) f,
  ) {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.applicationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ApplicationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ApplicationsTable,
          Application,
          $$ApplicationsTableFilterComposer,
          $$ApplicationsTableOrderingComposer,
          $$ApplicationsTableAnnotationComposer,
          $$ApplicationsTableCreateCompanionBuilder,
          $$ApplicationsTableUpdateCompanionBuilder,
          (Application, $$ApplicationsTableReferences),
          Application,
          PrefetchHooks Function({
            bool jobId,
            bool candidateId,
            bool activitiesRefs,
          })
        > {
  $$ApplicationsTableTableManager(_$AppDatabase db, $ApplicationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ApplicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ApplicationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ApplicationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> jobId = const Value.absent(),
                Value<int> candidateId = const Value.absent(),
                Value<ApplicationStage> stage = const Value.absent(),
                Value<int?> rating = const Value.absent(),
                Value<DateTime> appliedAt = const Value.absent(),
                Value<DateTime?> hiredAt = const Value.absent(),
                Value<String?> commissionCurrency = const Value.absent(),
                Value<int?> commissionMinor = const Value.absent(),
                Value<int?> commissionBasisPoints = const Value.absent(),
                Value<int?> offerSalaryMinor = const Value.absent(),
                Value<DateTime?> commissionPaidAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ApplicationsCompanion(
                id: id,
                jobId: jobId,
                candidateId: candidateId,
                stage: stage,
                rating: rating,
                appliedAt: appliedAt,
                hiredAt: hiredAt,
                commissionCurrency: commissionCurrency,
                commissionMinor: commissionMinor,
                commissionBasisPoints: commissionBasisPoints,
                offerSalaryMinor: offerSalaryMinor,
                commissionPaidAt: commissionPaidAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int jobId,
                required int candidateId,
                Value<ApplicationStage> stage = const Value.absent(),
                Value<int?> rating = const Value.absent(),
                Value<DateTime> appliedAt = const Value.absent(),
                Value<DateTime?> hiredAt = const Value.absent(),
                Value<String?> commissionCurrency = const Value.absent(),
                Value<int?> commissionMinor = const Value.absent(),
                Value<int?> commissionBasisPoints = const Value.absent(),
                Value<int?> offerSalaryMinor = const Value.absent(),
                Value<DateTime?> commissionPaidAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ApplicationsCompanion.insert(
                id: id,
                jobId: jobId,
                candidateId: candidateId,
                stage: stage,
                rating: rating,
                appliedAt: appliedAt,
                hiredAt: hiredAt,
                commissionCurrency: commissionCurrency,
                commissionMinor: commissionMinor,
                commissionBasisPoints: commissionBasisPoints,
                offerSalaryMinor: offerSalaryMinor,
                commissionPaidAt: commissionPaidAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ApplicationsTable, Application>(table),
                  $$ApplicationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({jobId = false, candidateId = false, activitiesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (activitiesRefs) db.activities],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (jobId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.jobId,
                            referencedTable: $$ApplicationsTableReferences
                                ._jobIdTable(db),
                            referencedColumn: $$ApplicationsTableReferences
                                ._jobIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (candidateId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.candidateId,
                            referencedTable: $$ApplicationsTableReferences
                                ._candidateIdTable(db),
                            referencedColumn: $$ApplicationsTableReferences
                                ._candidateIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (activitiesRefs)
                        await $_getPrefetchedDataByColumns<
                          Application,
                          $ApplicationsTable,
                          Activity,
                          $ActivitiesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ApplicationsTableReferences
                              ._activitiesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ApplicationsTableReferences(
                                db,
                                table,
                                p0,
                              ).activitiesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'application_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ApplicationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ApplicationsTable,
      Application,
      $$ApplicationsTableFilterComposer,
      $$ApplicationsTableOrderingComposer,
      $$ApplicationsTableAnnotationComposer,
      $$ApplicationsTableCreateCompanionBuilder,
      $$ApplicationsTableUpdateCompanionBuilder,
      (Application, $$ApplicationsTableReferences),
      Application,
      PrefetchHooks Function({
        bool jobId,
        bool candidateId,
        bool activitiesRefs,
      })
    >;
typedef $$ActivitiesTableCreateCompanionBuilder = ActivitiesCompanion Function({
  Value<int> id,
  required int applicationId,
  required int recruiterId,
  required ActivityType type,
  Value<InterviewMode?> interviewMode,
  required String content,
  Value<DateTime?> scheduledAt,
  Value<int?> reminderMinutes,
  Value<DateTime> createdAt,
});
typedef $$ActivitiesTableUpdateCompanionBuilder = ActivitiesCompanion Function({
  Value<int> id,
  Value<int> applicationId,
  Value<int> recruiterId,
  Value<ActivityType> type,
  Value<InterviewMode?> interviewMode,
  Value<String> content,
  Value<DateTime?> scheduledAt,
  Value<int?> reminderMinutes,
  Value<DateTime> createdAt,
});

final class $$ActivitiesTableReferences
    extends BaseReferences<_$AppDatabase, $ActivitiesTable, Activity> {
  $$ActivitiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ApplicationsTable _applicationIdTable(_$AppDatabase db) => db
      .applications
      .createAlias('activities__application_id__applications__id');

  $$ApplicationsTableProcessedTableManager get applicationId {
    final $_column = $_itemColumn<int>('application_id')!;

    final manager = $$ApplicationsTableTableManager(
      $_db,
      $_db.applications,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_applicationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $UsersTable _recruiterIdTable(_$AppDatabase db) =>
      db.users.createAlias('activities__recruiter_id__users__id');

  $$UsersTableProcessedTableManager get recruiterId {
    final $_column = $_itemColumn<int>('recruiter_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recruiterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $InterviewEvaluationsTable,
    List<InterviewEvaluation>
  >
  _interviewEvaluationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.interviewEvaluations,
        aliasName: 'activities__id__interview_evaluations__interview_id',
      );

  $$InterviewEvaluationsTableProcessedTableManager
  get interviewEvaluationsRefs {
    final manager = $$InterviewEvaluationsTableTableManager(
      $_db,
      $_db.interviewEvaluations,
    ).filter((f) => f.interviewId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _interviewEvaluationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ActivityType, ActivityType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<InterviewMode?, InterviewMode, String>
  get interviewMode => $composableBuilder(
    column: $table.interviewMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ApplicationsTableFilterComposer get applicationId {
    final $$ApplicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableFilterComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableFilterComposer get recruiterId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recruiterId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> interviewEvaluationsRefs(
    Expression<bool> Function($$InterviewEvaluationsTableFilterComposer f) f,
  ) {
    final $$InterviewEvaluationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.interviewEvaluations,
      getReferencedColumn: (t) => t.interviewId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterviewEvaluationsTableFilterComposer(
            $db: $db,
            $table: $db.interviewEvaluations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get interviewMode => $composableBuilder(
    column: $table.interviewMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ApplicationsTableOrderingComposer get applicationId {
    final $$ApplicationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableOrderingComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableOrderingComposer get recruiterId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recruiterId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ActivityType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumnWithTypeConverter<InterviewMode?, String> get interviewMode =>
      $composableBuilder(
        column: $table.interviewMode,
        builder: (column) => column,
      );

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ApplicationsTableAnnotationComposer get applicationId {
    final $$ApplicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableAnnotationComposer get recruiterId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recruiterId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> interviewEvaluationsRefs<T extends Object>(
    Expression<T> Function($$InterviewEvaluationsTableAnnotationComposer a) f,
  ) {
    final $$InterviewEvaluationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.interviewEvaluations,
          getReferencedColumn: (t) => t.interviewId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InterviewEvaluationsTableAnnotationComposer(
                $db: $db,
                $table: $db.interviewEvaluations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivitiesTable,
          Activity,
          $$ActivitiesTableFilterComposer,
          $$ActivitiesTableOrderingComposer,
          $$ActivitiesTableAnnotationComposer,
          $$ActivitiesTableCreateCompanionBuilder,
          $$ActivitiesTableUpdateCompanionBuilder,
          (Activity, $$ActivitiesTableReferences),
          Activity,
          PrefetchHooks Function({
            bool applicationId,
            bool recruiterId,
            bool interviewEvaluationsRefs,
          })
        > {
  $$ActivitiesTableTableManager(_$AppDatabase db, $ActivitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> applicationId = const Value.absent(),
                Value<int> recruiterId = const Value.absent(),
                Value<ActivityType> type = const Value.absent(),
                Value<InterviewMode?> interviewMode = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime?> scheduledAt = const Value.absent(),
                Value<int?> reminderMinutes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ActivitiesCompanion(
                id: id,
                applicationId: applicationId,
                recruiterId: recruiterId,
                type: type,
                interviewMode: interviewMode,
                content: content,
                scheduledAt: scheduledAt,
                reminderMinutes: reminderMinutes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int applicationId,
                required int recruiterId,
                required ActivityType type,
                Value<InterviewMode?> interviewMode = const Value.absent(),
                required String content,
                Value<DateTime?> scheduledAt = const Value.absent(),
                Value<int?> reminderMinutes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ActivitiesCompanion.insert(
                id: id,
                applicationId: applicationId,
                recruiterId: recruiterId,
                type: type,
                interviewMode: interviewMode,
                content: content,
                scheduledAt: scheduledAt,
                reminderMinutes: reminderMinutes,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivitiesTable, Activity>(table),
                  $$ActivitiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                applicationId = false,
                recruiterId = false,
                interviewEvaluationsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (interviewEvaluationsRefs) db.interviewEvaluations,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (applicationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.applicationId,
                            referencedTable: $$ActivitiesTableReferences
                                ._applicationIdTable(db),
                            referencedColumn: $$ActivitiesTableReferences
                                ._applicationIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (recruiterId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.recruiterId,
                            referencedTable: $$ActivitiesTableReferences
                                ._recruiterIdTable(db),
                            referencedColumn: $$ActivitiesTableReferences
                                ._recruiterIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (interviewEvaluationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Activity,
                          $ActivitiesTable,
                          InterviewEvaluation,
                          $InterviewEvaluationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ActivitiesTableReferences
                              ._interviewEvaluationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ActivitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).interviewEvaluationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'interview_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivitiesTable,
      Activity,
      $$ActivitiesTableFilterComposer,
      $$ActivitiesTableOrderingComposer,
      $$ActivitiesTableAnnotationComposer,
      $$ActivitiesTableCreateCompanionBuilder,
      $$ActivitiesTableUpdateCompanionBuilder,
      (Activity, $$ActivitiesTableReferences),
      Activity,
      PrefetchHooks Function({
        bool applicationId,
        bool recruiterId,
        bool interviewEvaluationsRefs,
      })
    >;
typedef $$InterviewEvaluationsTableCreateCompanionBuilder =
    InterviewEvaluationsCompanion Function({
      Value<int> interviewId,
      required String skills,
      required String strengths,
      required String notes,
      required String recommendation,
    });
typedef $$InterviewEvaluationsTableUpdateCompanionBuilder =
    InterviewEvaluationsCompanion Function({
      Value<int> interviewId,
      Value<String> skills,
      Value<String> strengths,
      Value<String> notes,
      Value<String> recommendation,
    });

final class $$InterviewEvaluationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InterviewEvaluationsTable,
          InterviewEvaluation
        > {
  $$InterviewEvaluationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ActivitiesTable _interviewIdTable(_$AppDatabase db) => db.activities
      .createAlias('interview_evaluations__interview_id__activities__id');

  $$ActivitiesTableProcessedTableManager get interviewId {
    final $_column = $_itemColumn<int>('interview_id')!;

    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_interviewIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InterviewEvaluationsTableFilterComposer
    extends Composer<_$AppDatabase, $InterviewEvaluationsTable> {
  $$InterviewEvaluationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get skills => $composableBuilder(
    column: $table.skills,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get strengths => $composableBuilder(
    column: $table.strengths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recommendation => $composableBuilder(
    column: $table.recommendation,
    builder: (column) => ColumnFilters(column),
  );

  $$ActivitiesTableFilterComposer get interviewId {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InterviewEvaluationsTableOrderingComposer
    extends Composer<_$AppDatabase, $InterviewEvaluationsTable> {
  $$InterviewEvaluationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get skills => $composableBuilder(
    column: $table.skills,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strengths => $composableBuilder(
    column: $table.strengths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recommendation => $composableBuilder(
    column: $table.recommendation,
    builder: (column) => ColumnOrderings(column),
  );

  $$ActivitiesTableOrderingComposer get interviewId {
    final $$ActivitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableOrderingComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InterviewEvaluationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InterviewEvaluationsTable> {
  $$InterviewEvaluationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get skills =>
      $composableBuilder(column: $table.skills, builder: (column) => column);

  GeneratedColumn<String> get strengths =>
      $composableBuilder(column: $table.strengths, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get recommendation => $composableBuilder(
    column: $table.recommendation,
    builder: (column) => column,
  );

  $$ActivitiesTableAnnotationComposer get interviewId {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interviewId,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InterviewEvaluationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InterviewEvaluationsTable,
          InterviewEvaluation,
          $$InterviewEvaluationsTableFilterComposer,
          $$InterviewEvaluationsTableOrderingComposer,
          $$InterviewEvaluationsTableAnnotationComposer,
          $$InterviewEvaluationsTableCreateCompanionBuilder,
          $$InterviewEvaluationsTableUpdateCompanionBuilder,
          (InterviewEvaluation, $$InterviewEvaluationsTableReferences),
          InterviewEvaluation,
          PrefetchHooks Function({bool interviewId})
        > {
  $$InterviewEvaluationsTableTableManager(
    _$AppDatabase db,
    $InterviewEvaluationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InterviewEvaluationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InterviewEvaluationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$InterviewEvaluationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> interviewId = const Value.absent(),
                Value<String> skills = const Value.absent(),
                Value<String> strengths = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> recommendation = const Value.absent(),
              }) => InterviewEvaluationsCompanion(
                interviewId: interviewId,
                skills: skills,
                strengths: strengths,
                notes: notes,
                recommendation: recommendation,
              ),
          createCompanionCallback:
              ({
                Value<int> interviewId = const Value.absent(),
                required String skills,
                required String strengths,
                required String notes,
                required String recommendation,
              }) => InterviewEvaluationsCompanion.insert(
                interviewId: interviewId,
                skills: skills,
                strengths: strengths,
                notes: notes,
                recommendation: recommendation,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InterviewEvaluationsTable, InterviewEvaluation>(
                    table,
                  ),
                  $$InterviewEvaluationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({interviewId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (interviewId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.interviewId,
                        referencedTable: $$InterviewEvaluationsTableReferences
                            ._interviewIdTable(db),
                        referencedColumn: $$InterviewEvaluationsTableReferences
                            ._interviewIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$InterviewEvaluationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InterviewEvaluationsTable,
      InterviewEvaluation,
      $$InterviewEvaluationsTableFilterComposer,
      $$InterviewEvaluationsTableOrderingComposer,
      $$InterviewEvaluationsTableAnnotationComposer,
      $$InterviewEvaluationsTableCreateCompanionBuilder,
      $$InterviewEvaluationsTableUpdateCompanionBuilder,
      (InterviewEvaluation, $$InterviewEvaluationsTableReferences),
      InterviewEvaluation,
      PrefetchHooks Function({bool interviewId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$JobsTableTableManager get jobs => $$JobsTableTableManager(_db, _db.jobs);
  $$CandidatesTableTableManager get candidates =>
      $$CandidatesTableTableManager(_db, _db.candidates);
  $$ApplicationsTableTableManager get applications =>
      $$ApplicationsTableTableManager(_db, _db.applications);
  $$ActivitiesTableTableManager get activities =>
      $$ActivitiesTableTableManager(_db, _db.activities);
  $$InterviewEvaluationsTableTableManager get interviewEvaluations =>
      $$InterviewEvaluationsTableTableManager(_db, _db.interviewEvaluations);
}
