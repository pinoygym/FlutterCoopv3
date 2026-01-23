import 'package:drift/drift.dart';
import 'package:drift_postgres/drift_postgres.dart';
import 'package:postgres/postgres.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

part 'schema.g.dart';

class Customers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get firstName => text()();
  TextColumn get lastName => text()();
  TextColumn get email => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get address => text().nullable()();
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
  IntColumn get customerId => integer().references(Customers, #id)();
  IntColumn get productId => integer().references(LoanProducts, #id)();
  RealColumn get amount => real()();
  TextColumn get status => text().withDefault(const Constant('PENDING'))(); // PENDING, ACTIVE, PAID, OVERDUE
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

@DriftDatabase(tables: [Customers, LoanProducts, Loans, Payments])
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
    final host = uri.host;
    final port = uri.hasPort ? uri.port : 5432;
    final database = uri.pathSegments.isNotEmpty ? uri.pathSegments[0] : '';
    final username = uri.userInfo.split(':').first;
    final password = uri.userInfo.contains(':') ? uri.userInfo.split(':')[1] : '';
    return PgDatabase(
      endpoint: Endpoint(
        host: host,
        port: port,
        database: database,
        username: username,
        password: password,
      ),
      settings: ConnectionSettings(
        sslMode: SslMode.require,
      ),
    );
  }
}
