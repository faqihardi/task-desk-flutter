import 'package:get/get.dart';

import '../ticket_model.dart';

/// Menyimpan penanda "sudah dilihat" per tiket (in-memory, per sesi app).
/// Dipakai untuk menampilkan dot saat ada pembaruan yang belum dibuka.
class TicketSeenService extends GetxService {
  final _seenAt = <String, DateTime>{}.obs;

  bool hasUnreadUpdate(TicketModel ticket) {
    // Tidak ada pembaruan sejak dibuat.
    if (!ticket.updatedAt.isAfter(ticket.createdAt)) return false;
    final seen = _seenAt[ticket.id];
    if (seen == null) return true;
    return ticket.updatedAt.isAfter(seen);
  }

  void markSeen(TicketModel ticket) {
    _seenAt[ticket.id] = ticket.updatedAt;
  }

  void markSeenById(String ticketId, DateTime updatedAt) {
    _seenAt[ticketId] = updatedAt;
  }

  void clear() => _seenAt.clear();
}
