import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/config/app_config.dart';
import '../../core/errors/cloud_api_exception.dart';
import '../database/app_database.dart';

class CloudSyncService {
  CloudSyncService(this.db, {HttpClient? client, FlutterSecureStorage? storage})
    : _client = client ?? HttpClient(),
      _storage = storage ?? const FlutterSecureStorage();

  final AppDatabase db;
  final HttpClient _client;
  final FlutterSecureStorage _storage;
  static const _accessKey = 'cawis_sync_access_token_v1';
  static const _refreshKey = 'cawis_sync_refresh_token_v1';

  Future<String?> get email async =>
      await _storage.read(key: 'cawis_sync_email_v1');

  Future<void> authenticate(
    String email,
    String password, {
    bool register = false,
  }) async {
    if (!AppConfig.enableSync) {
      throw StateError('Cloud Sync is disabled in this build.');
    }
    final result = await _request(
      register ? 'auth/register' : 'auth/login',
      method: 'POST',
      body: {'email': email.trim().toLowerCase(), 'password': password},
    );
    await _saveTokens(result);
    await _storage.write(
      key: 'cawis_sync_email_v1',
      value: result['user']['email'] as String? ?? email.trim().toLowerCase(),
    );
  }

  Future<void> logout() async {
    final refresh = await _storage.read(key: _refreshKey);
    try {
      if (refresh != null) {
        await _request(
          'auth/logout',
          method: 'POST',
          body: {'refresh_token': refresh},
        );
      }
    } finally {
      await _storage.delete(key: _accessKey);
      await _storage.delete(key: _refreshKey);
      await _storage.delete(key: 'cawis_sync_email_v1');
      await db
          .into(db.appSettingsTable)
          .insertOnConflictUpdate(
            AppSettingsTableCompanion.insert(
              key: 'sync_cursor',
              value: const Value(null),
              updatedAt: DateTime.now().toUtc(),
            ),
          );
    }
  }

  Future<void> sync() async {
    if (!AppConfig.enableSync) {
      throw StateError('Cloud Sync is disabled in this build.');
    }
    final pending = await db
        .customSelect(
          'SELECT * FROM sync_metadata WHERE sync_status IN (\'PENDING_SYNC\', \'PENDING_DELETE\') LIMIT 100',
        )
        .get();
    for (var offset = 0; offset < pending.length; offset += 100) {
      final batch = pending.skip(offset).take(100).toList();
      final ops = <Map<String, Object?>>[];
      for (final item in batch) {
        final type = item.read<String>('entity_type');
        final id = item.read<String>('entity_id');
        final deleting = item.read<String>('sync_status') == 'PENDING_DELETE';
        final payload = deleting ? null : await _payload(type, id);
        if (!deleting && payload == null) continue;
        ops.add({
          'operation_id': const Uuid().v5(
            Namespace.url.value,
            '$type:$id:${item.read<int>('server_revision')}:${item.read<String>('sync_status')}:${item.read<String>('updated_at')}',
          ),
          'entity_type': type,
          'entity_id': id,
          'operation': deleting ? 'delete' : 'upsert',
          'base_revision': item.read<int>('server_revision'),
          if (!deleting) 'payload': payload,
        });
      }
      if (ops.isEmpty) continue;
      final key = const Uuid().v5(
        Namespace.url.value,
        ops.map((e) => e['operation_id']).join(':'),
      );
      final response = await _authorized(
        'sync/push',
        method: 'POST',
        body: {'schema_version': 1, 'operations': ops},
        idempotencyKey: key,
      );
      for (final result in response['results'] as List<dynamic>) {
        final op = ops.firstWhere(
          (e) => e['operation_id'] == result['operation_id'],
        );
        final status = result['status'];
        final rev = result['revision'] ?? result['current_revision'];
        await db.customStatement(
          'UPDATE sync_metadata SET sync_status = ?, server_revision = ?, synced_at = ?, last_error = ?, updated_at = ? WHERE entity_type = ? AND entity_id = ?',
          [
            status == 'applied' ? 'SYNCED' : 'SYNC_FAILED',
            rev,
            status == 'applied'
                ? DateTime.now().toUtc().toIso8601String()
                : null,
            status == 'applied'
                ? null
                : (status == 'conflict'
                      ? 'Conflict at revision $rev'
                      : jsonEncode(result['error'])),
            DateTime.now().toUtc().toIso8601String(),
            op['entity_type'],
            op['entity_id'],
          ],
        );
      }
    }
    await _pull();
  }

  Future<void> retryFailed() async {
    await db.customStatement(
      "UPDATE sync_metadata SET sync_status='PENDING_SYNC',last_error=NULL,updated_at=? WHERE sync_status='SYNC_FAILED'",
      [DateTime.now().toUtc().toIso8601String()],
    );
    await sync();
  }

  Future<Map<String, Object?>?> _payload(String type, String id) async {
    const schemas = <String, (String, List<String>)>{
      'account': (
        'accounts',
        ['name', 'account_type', 'provider', 'initial_balance'],
      ),
      'category': ('categories', ['name', 'type', 'is_default']),
      'transfer_group': (
        'transfer_groups',
        [
          'source_account_id',
          'destination_account_id',
          'amount',
          'transfer_date',
          'note',
        ],
      ),
      'transaction': (
        'transactions',
        [
          'account_id',
          'category_id',
          'type',
          'amount',
          'description',
          'transaction_date',
          'source',
        ],
      ),
      'pocket': ('pockets', ['name', 'description', 'status']),
      'pocket_transaction': (
        'pocket_transactions',
        ['pocket_id', 'type', 'amount', 'reference_id'],
      ),
      'budget': (
        'budgets',
        ['category_id', 'name', 'amount', 'start_date', 'end_date'],
      ),
      'financial_goal': (
        'financial_goals',
        [
          'pocket_id',
          'name',
          'description',
          'target_amount',
          'deadline',
          'status',
        ],
      ),
      'goal_contribution': (
        'goal_contributions',
        ['goal_id', 'amount', 'reference_id'],
      ),
    };
    final schema = schemas[type];
    if (schema == null) return null;
    final rows = await db
        .customSelect(
          'SELECT ${schema.$2.join(',')} FROM ${schema.$1} WHERE id = ?',
          variables: [Variable.withString(id)],
        )
        .get();
    if (rows.isEmpty) return null;
    final map = rows.single.data;
    return {
      for (final key in schema.$2)
        key: map[key] is DateTime
            ? (map[key] as DateTime).toUtc().toIso8601String()
            : map[key],
    };
  }

  Future<void> _pull() async {
    final cursorRow = await db
        .customSelect(
          "SELECT value FROM app_settings WHERE key = 'sync_cursor'",
        )
        .getSingleOrNull();
    var cursor = cursorRow?.readNullable<String>('value');
    var more = true;
    while (more) {
      final query =
          'sync/changes?limit=100${cursor == null ? '' : '&cursor=${Uri.encodeQueryComponent(cursor!)}'}';
      final data = await _authorized(query);
      final changes = data['changes'] as List<dynamic>;
      await db.transaction(() async {
        await db.customStatement(
          "INSERT INTO app_settings(key,value,updated_at) VALUES('sync_remote_apply','true',?) ON CONFLICT(key) DO UPDATE SET value='true'",
          [DateTime.now().toUtc().toIso8601String()],
        );
        for (final change in changes) {
          await _applyChange(change as Map<String, dynamic>);
        }
        cursor = data['next_cursor'] as String?;
        await db.customStatement(
          "INSERT INTO app_settings(key,value,updated_at) VALUES('sync_cursor',?,?) ON CONFLICT(key) DO UPDATE SET value=excluded.value,updated_at=excluded.updated_at",
          [cursor, DateTime.now().toUtc().toIso8601String()],
        );
        await db.customStatement(
          "DELETE FROM app_settings WHERE key='sync_remote_apply'",
        );
      });
      more = data['has_more'] == true;
    }
  }

  Future<void> _applyChange(Map<String, dynamic> change) async {
    final type = change['entity_type'] as String;
    final schema = const <String, (String, Set<String>)>{
      'account': (
        'accounts',
        {'name', 'account_type', 'provider', 'initial_balance'},
      ),
      'category': ('categories', {'name', 'type', 'is_default'}),
      'transfer_group': (
        'transfer_groups',
        {
          'source_account_id',
          'destination_account_id',
          'amount',
          'transfer_date',
          'note',
        },
      ),
      'transaction': (
        'transactions',
        {
          'account_id',
          'category_id',
          'type',
          'amount',
          'description',
          'transaction_date',
          'source',
        },
      ),
      'pocket': ('pockets', {'name', 'description', 'status'}),
      'pocket_transaction': (
        'pocket_transactions',
        {'pocket_id', 'type', 'amount', 'reference_id'},
      ),
      'budget': (
        'budgets',
        {'category_id', 'name', 'amount', 'start_date', 'end_date'},
      ),
      'financial_goal': (
        'financial_goals',
        {
          'pocket_id',
          'name',
          'description',
          'target_amount',
          'deadline',
          'status',
        },
      ),
      'goal_contribution': (
        'goal_contributions',
        {'goal_id', 'amount', 'reference_id'},
      ),
    }[type];
    if (schema == null) return;
    final table = schema.$1;
    final id = change['entity_id'] as String;
    final localSync = await db
        .customSelect(
          'SELECT sync_status FROM sync_metadata WHERE entity_type = ? AND entity_id = ?',
          variables: [Variable.withString(type), Variable.withString(id)],
        )
        .getSingleOrNull();
    if (const {
      'PENDING_SYNC',
      'PENDING_DELETE',
      'SYNC_FAILED',
    }.contains(localSync?.readNullable<String>('sync_status'))) {
      await db.customStatement(
        "UPDATE sync_metadata SET sync_status='SYNC_FAILED',last_error='Remote revision changed; local value preserved. Retry to keep local value.',updated_at=? WHERE entity_type=? AND entity_id=?",
        [DateTime.now().toUtc().toIso8601String(), type, id],
      );
      return;
    }
    final payload = change['payload'] as Map<String, dynamic>?;
    if (change['operation'] == 'delete' || payload == null) {
      if (const {
        'accounts',
        'categories',
        'transfer_groups',
        'transactions',
        'pockets',
        'budgets',
        'financial_goals',
      }.contains(table)) {
        await db.customStatement(
          'UPDATE $table SET deleted_at = ?, updated_at = ? WHERE id = ?',
          [
            DateTime.now().toUtc().toIso8601String(),
            DateTime.now().toUtc().toIso8601String(),
            id,
          ],
        );
      } else {
        await db.customStatement('DELETE FROM $table WHERE id = ?', [id]);
      }
    } else {
      final values = <String, dynamic>{
        for (final entry in payload.entries)
          if (schema.$2.contains(entry.key)) entry.key: entry.value,
        'id': id,
      };
      final now = DateTime.now().toUtc().toIso8601String();
      values.putIfAbsent('created_at', () => now);
      if (const {
        'accounts',
        'categories',
        'transfer_groups',
        'transactions',
        'pockets',
        'budgets',
        'financial_goals',
      }.contains(table)) {
        values.putIfAbsent('updated_at', () => now);
      }
      final columns = values.keys.toList();
      await db.customStatement(
        'INSERT INTO $table(${columns.join(',')}) VALUES(${List.filled(columns.length, '?').join(',')}) ON CONFLICT(id) DO UPDATE SET ${columns.where((c) => c != 'id' && c != 'created_at').map((c) => '$c=excluded.$c').join(',')}',
        columns.map((c) => values[c]).toList(),
      );
    }
    await db.customStatement(
      "INSERT INTO sync_metadata(id,entity_type,entity_id,sync_status,synced_at,server_revision,last_error,updated_at) VALUES(?,?,?,'SYNCED',?,?,NULL,?) ON CONFLICT(entity_type,entity_id) DO UPDATE SET sync_status='SYNCED',synced_at=excluded.synced_at,server_revision=excluded.server_revision,last_error=NULL,updated_at=excluded.updated_at",
      [
        '$type:$id',
        type,
        id,
        DateTime.now().toUtc().toIso8601String(),
        change['revision'],
        DateTime.now().toUtc().toIso8601String(),
      ],
    );
  }

  Future<Map<String, dynamic>> _authorized(
    String path, {
    String method = 'GET',
    Map<String, Object?>? body,
    String? idempotencyKey,
  }) async {
    var token = await _storage.read(key: _accessKey);
    if (token == null) throw StateError('Sign in to enable Cloud Sync.');
    try {
      return await _request(
        path,
        method: method,
        body: body,
        token: token,
        idempotencyKey: idempotencyKey,
      );
    } on CloudApiException catch (e) {
      if (e.statusCode != 401) rethrow;
      await _refresh();
      token = await _storage.read(key: _accessKey);
      return _request(
        path,
        method: method,
        body: body,
        token: token!,
        idempotencyKey: idempotencyKey,
      );
    }
  }

  Future<void> _refresh() async {
    final refresh = await _storage.read(key: _refreshKey);
    if (refresh == null) throw StateError('Session expired. Sign in again.');
    await _saveTokens(
      await _request(
        'auth/refresh',
        method: 'POST',
        body: {'refresh_token': refresh},
      ),
    );
  }

  Future<void> _saveTokens(Map<String, dynamic> data) async {
    await _storage.write(
      key: _accessKey,
      value: data['access_token'] as String,
    );
    await _storage.write(
      key: _refreshKey,
      value: data['refresh_token'] as String,
    );
  }

  Future<Map<String, dynamic>> _request(
    String path, {
    String method = 'GET',
    Map<String, Object?>? body,
    String? token,
    String? idempotencyKey,
  }) async {
    final uri = Uri.parse(
      '${AppConfig.apiBaseUrl.replaceFirst(RegExp(r'/$'), '')}/$path',
    );
    if (AppConfig.isProduction && uri.scheme != 'https') {
      throw StateError('Cloud Sync requires HTTPS in production.');
    }
    final request = await _client
        .openUrl(method, uri)
        .timeout(const Duration(seconds: 20));
    request.headers.contentType = ContentType.json;
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    if (idempotencyKey != null) {
      request.headers.set('Idempotency-Key', idempotencyKey);
    }
    if (body != null) request.write(jsonEncode(body));
    final response = await request.close().timeout(const Duration(seconds: 20));
    final decoded = jsonDecode(
      await response.transform(utf8.decoder).join(),
    ) as Map<String, dynamic>;
    if (response.statusCode >= 400) {
      final error = decoded['error'] as Map<String, dynamic>?;
      throw CloudApiException(
        error?['message']?.toString() ??
            'Cloud request failed (${response.statusCode}).',
        statusCode: response.statusCode,
        code: error?['code']?.toString(),
      );
    }
    return decoded['data'] as Map<String, dynamic>;
  }
}
