import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:drift_postgres/drift_postgres.dart';
import 'package:postgres/postgres.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

part 'schema.g.dart';

class Members extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get email => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get role => text().withDefault(const Constant('MEMBER'))(); // ADMIN, MEMBER, etc.
  TextColumn get status => text().withDefault(const Constant('PENDING'))();
  TextColumn get bio => text().nullable()();
  TextColumn get skills => text().nullable()(); // Stored as JSON or comma separated string
  RealColumn get walletBalance => real().withDefault(const Constant(0))();
  RealColumn get shareCapital => real().withDefault(const Constant(0))();
  RealColumn get savingsBalance => real().withDefault(const Constant(0))();
  TextColumn get profileImage => text().nullable()();
  TextColumn get address => text().nullable()();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
}

class Projects extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get status => text().withDefault(const Constant('PLANNED'))();
  RealColumn get progress => real().withDefault(const Constant(0))();
  TextColumn get dueDate => text().nullable()();
  IntColumn get leaderId => integer().references(Members, #id)();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
}

class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId => integer().references(Projects, #id)();
  TextColumn get title => text()();
  IntColumn get assigneeId => integer().nullable().references(Members, #id)();
  TextColumn get status => text().withDefault(const Constant('TODO'))();
  IntColumn get points => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
}

class Proposals extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId => integer().nullable().references(Projects, #id)();
  TextColumn get title => text()();
  TextColumn get description => text()();
  IntColumn get authorId => integer().references(Members, #id)();
  TextColumn get status => text().withDefault(const Constant('OPEN'))();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
}

class LoanProducts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  RealColumn get interestRate => real()();
  IntColumn get durationDays => integer()();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
}

class Loans extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get memberId => integer().references(Members, #id)(); // Changed from customerId
  IntColumn get productId => integer().references(LoanProducts, #id)();
  RealColumn get amount => real()();
  TextColumn get status => text().withDefault(const Constant('PENDING'))(); // PENDING, APPROVED, ACTIVE, PAID, OVERDUE
  DateTimeColumn get disbursedDate => dateTime().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
}

class Payments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get loanId => integer().references(Loans, #id)();
  RealColumn get amount => real()();
  DateTimeColumn get date => dateTime().clientDefault(() => DateTime.now())();
  TextColumn get reference => text().nullable()();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
}

@DriftDatabase(tables: [Members, Projects, Tasks, Proposals, LoanProducts, Loans, Payments])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
         // Force create tables for version 2 if missing
         try {
           await m.createAll();
         } catch (e) {
           // Ignore if tables already exist
           print('Migration: Tables might already exist: $e');
         }
      },
    );
  }

  static QueryExecutor _openConnection() {
    // Load DATABASE_URL from .env
    final rawUrl = dotenv.env['DATABASE_URL'];
    if (rawUrl == null) {
      throw Exception('DATABASE_URL not found in .env');
    }
    final uri = Uri.parse(rawUrl);
    String host = uri.host;
    final port = uri.hasPort ? uri.port : 5432;
    final database = uri.pathSegments.isNotEmpty ? uri.pathSegments[0] : '';
    final username = uri.userInfo.split(':').first;
    final password = uri.userInfo.contains(':') ? uri.userInfo.split(':')[1] : '';

    // Fix for Android Emulator accessing localhost
    if (!kIsWeb && Platform.isAndroid && host == 'localhost') {
      print('Detected Android Emulator: Switching localhost to 10.0.2.2');
      host = '10.0.2.2';
    }

    print('Connecting to Postgres: $host:$port/$database (User: $username)');

    if (kIsWeb) {
      return PgDatabase(
        endpoint: Endpoint(
          host: host,
          port: port,
          database: database,
          username: username,
          password: password,
        ),
        settings: const ConnectionSettings(sslMode: SslMode.disable),
      );
    }

    return PgDatabase(
      endpoint: Endpoint(
        host: host,
        port: port,
        database: database,
        username: username,
        password: password,
      ),
      settings: ConnectionSettings(
        sslMode: (host == 'localhost' || host == '10.0.2.2') ? SslMode.disable : SslMode.require,
      ),
    );
  }
}
