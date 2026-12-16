import 'package:get/get.dart';

import '../ticket_model.dart';

class TicketSeenService extends GetxService {
  final _seenAt = <String, DateTime>{}.obs;

  bool hasUnreadUpdate(TicketModel ticket) {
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
