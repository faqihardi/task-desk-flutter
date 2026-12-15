import 'dart:math';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../ticket_model.dart';
import '../ticket_log_model.dart';
import 'supabase_service.dart';
import '../../core/constants/app_constants.dart';

class TicketService {
  final SupabaseService _supabase;
  TicketService(this._supabase);

  Future<List<TicketModel>> myTickets(String uid) async {
    final rows = await _supabase.client
        .from(AppConstants.tTickets)
        .select('*, requester:profiles!tickets_requester_id_fkey(full_name)')
        .eq('requester_id', uid)
        .order('created_at', ascending: false);
    return rows.map((e) => TicketModel.fromJson(e)).toList();
  }

  Future<List<TicketModel>> allTickets({
    String? status,
    String? priority,
    String? categoryId,
  }) async {
    var q = _supabase.client.from(AppConstants.tTickets).select();
    if (status != null) q = q.eq('status', status);
    if (priority != null) q = q.eq('priority', priority);
    if (categoryId != null) q = q.eq('category_id', categoryId);
    final rows = await q.order('created_at', ascending: false);
    return rows.map((e) => TicketModel.fromJson(e)).toList();
  }

  Future<TicketModel> byId(String id) async => TicketModel.fromJson(
    await _supabase.client
        .from(AppConstants.tTickets)
        .select()
        .eq('id', id)
        .single(),
  );

  Future<TicketModel> create(TicketModel t) async => TicketModel.fromJson(
    await _supabase.client
        .from(AppConstants.tTickets)
        .insert(t.toInsertJson())
        .select()
        .single(),
  );

  /// Alur lengkap pembuatan tiket oleh requester:
  /// 1. ID tiket digenerate di client (UUID v4) agar foto bisa diunggah ke
  ///    path `{uid}/{ticketId}/{ts}.jpg` SEBELUM insert. Ini perlu karena RLS
  ///    `tickets_update_owner_close` melarang requester meng-update
  ///    `attachment_url` setelah tiket dibuat.
  /// 2. Insert tiket (status OPEN, kode TD-YYYY-NNNN dari trigger DB).
  /// 3. Catat log awal di `ticket_logs`.
  Future<TicketModel> submitNew(
    TicketModel draft, {
    Uint8List? photoBytes,
  }) async {
    final id = _uuidV4();
    String? attachmentUrl;
    if (photoBytes != null) {
      attachmentUrl = await _supabase.uploadAttachment(
        uid: draft.requesterId,
        ticketId: id,
        bytes: photoBytes,
      );
    }
    final created = TicketModel.fromJson(
      await _supabase.client
          .from(AppConstants.tTickets)
          .insert({
            ...draft.toInsertJson(),
            'id': id,
            'attachment_url': attachmentUrl,
          })
          .select()
          .single(),
    );
    try {
      await _log(
        created.id,
        draft.requesterId,
        'STATUS_CHANGE',
        'Tiket dibuat dengan status ${AppConstants.statusLabels[AppConstants.sOpen]}',
      );
    } catch (_) {
      // Log awal gagal tidak membatalkan tiket yang sudah tersimpan.
    }
    return created;
  }

  static String _uuidV4() {
    final rnd = Random.secure();
    final b = List<int>.generate(16, (_) => rnd.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40; // versi 4
    b[8] = (b[8] & 0x3f) | 0x80; // varian RFC 4122
    final h = b.map((e) => e.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-'
        '${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }

  Future<void> _log(
    String ticketId,
    String actorId,
    String type,
    String message, {
    String? attachment,
  }) =>
      _supabase.client.from(AppConstants.tTicketLogs).insert({
        'ticket_id': ticketId,
        'actor_id': actorId,
        'action_type': type,
        'message': message,
        'attachment_url': attachment,
      });

  Future<TicketModel> updateStatus(
    String id,
    String actorId,
    String status,
    String note, {
    String? attachment,
    Uint8List? photoBytes,
  }) async {
    var attachmentUrl = attachment;
    if (photoBytes != null) {
      attachmentUrl = await _supabase.uploadAttachment(
        uid: actorId,
        ticketId: id,
        bytes: photoBytes,
      );
    }
    final t = TicketModel.fromJson(
      await _supabase.client
          .from(AppConstants.tTickets)
          .update({'status': status})
          .eq('id', id)
          .select()
          .single(),
    );
    await _log(id, actorId, 'STATUS_CHANGE', note, attachment: attachmentUrl);
    return t;
  }

  Future<TicketModel> assign(String id, String adminId, String note) async {
    final t = TicketModel.fromJson(
      await _supabase.client
          .from(AppConstants.tTickets)
          .update({
            'assigned_to': adminId,
            'status': AppConstants.sInProgress,
          })
          .eq('id', id)
          .select()
          .single(),
    );
    await _log(id, adminId, 'ASSIGNED', note);
    return t;
  }

  Future<TicketModel> close(String id, String uid, int rating) async {
    final t = TicketModel.fromJson(
      await _supabase.client
          .from(AppConstants.tTickets)
          .update({'status': AppConstants.sClosed, 'rating': rating})
          .eq('id', id)
          .select()
          .single(),
    );
    await _log(id, uid, 'STATUS_CHANGE', 'Tiket ditutup dengan rating $rating');
    return t;
  }

  Future<String> uploadTicketAttachment({
    required String uid,
    required String ticketId,
    required Uint8List bytes,
  }) =>
      _supabase.uploadAttachment(uid: uid, ticketId: ticketId, bytes: bytes);

  Future<TicketModel> updateTicket(
    String id, {
    required String title,
    required String description,
    required String categoryId,
    required String priority,
    String? attachmentUrl,
  }) async =>
      TicketModel.fromJson(
        await _supabase.client
            .from(AppConstants.tTickets)
            .update({
              'title': title,
              'description': description,
              'category_id': categoryId,
              'priority': priority,
              'attachment_url': attachmentUrl,
            })
            .eq('id', id)
            .select()
            .single(),
      );

  Future<void> addComment(
    String ticketId,
    String uid,
    String message, {
    String? attachment,
  }) =>
      _log(ticketId, uid, 'COMMENT', message, attachment: attachment);

  Future<List<TicketLogModel>> logs(String ticketId) async {
    final rows = await _supabase.client
        .from(AppConstants.tTicketLogs)
        .select()
        .eq('ticket_id', ticketId)
        .order('created_at');
    return rows.map((e) => TicketLogModel.fromJson(e)).toList();
  }

  Future<TicketModel> detailById(String id) async => TicketModel.fromJson(
        await _supabase.client
            .from(AppConstants.tTickets)
            .select(
              '*, category:categories(name), '
              'requester:profiles!tickets_requester_id_fkey(full_name), '
              'assignee:profiles!tickets_assigned_to_fkey(full_name)',
            )
            .eq('id', id)
            .single(),
      );

  Future<List<TicketLogModel>> detailLogs(String ticketId) async {
    final rows = await _supabase.client
        .from(AppConstants.tTicketLogs)
        .select('*, actor:profiles!ticket_logs_actor_id_fkey(full_name)')
        .eq('ticket_id', ticketId)
        .order('created_at');
    return rows.map((e) => TicketLogModel.fromJson(e)).toList();
  }

  Future<void> Function() watchTicket(
    String ticketId, {
    required void Function() onLogsChanged,
    required void Function() onTicketChanged,
  }) {
    final channel = _supabase.client
        .channel('ticket-$ticketId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: AppConstants.tTicketLogs,
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'ticket_id',
            value: ticketId,
          ),
          callback: (_) => onLogsChanged(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: AppConstants.tTickets,
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: ticketId,
          ),
          callback: (_) => onTicketChanged(),
        )
        .subscribe();

    return () => _supabase.client.removeChannel(channel);
  }

  Future<List<TicketModel>> queueTickets({
    String? status,
    String? priority,
    String? categoryId,
    String? search,
  }) async {
    var q = _supabase.client.from(AppConstants.tTickets).select(
          '*, category:categories(name), '
          'requester:profiles!tickets_requester_id_fkey(full_name), '
          'assignee:profiles!tickets_assigned_to_fkey(full_name)',
        );
    if (status != null) q = q.eq('status', status);
    if (priority != null) q = q.eq('priority', priority);
    if (categoryId != null) q = q.eq('category_id', categoryId);
    final keyword = search?.trim();
    if (keyword != null && keyword.isNotEmpty) {
      final s = keyword
          .replaceAll(',', ' ')
          .replaceAll('(', ' ')
          .replaceAll(')', ' ')
          .replaceAll('%', ' ');
      q = q.or(
        'title.ilike.%$s%,ticket_code.ilike.%$s%,description.ilike.%$s%',
      );
    }
    final rows = await q.order('created_at', ascending: false);
    return rows.map((e) => TicketModel.fromJson(e)).toList();
  }
}