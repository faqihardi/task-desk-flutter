class TicketLogModel {
  final String id, ticketId, actorId, actionType, message;
  final String? attachmentUrl, actorName;
  final DateTime createdAt;
  TicketLogModel({
    required this.id,
    required this.ticketId,
    required this.actorId,
    required this.actionType,
    required this.message,
    this.attachmentUrl,
    this.actorName,
    required this.createdAt,
  });
  factory TicketLogModel.fromJson(Map<String, dynamic> j) => TicketLogModel(
    id: j['id'],
    ticketId: j['ticket_id'],
    actorId: j['actor_id'],
    actionType: j['action_type'],
    message: j['message'] ?? '',
    attachmentUrl: j['attachment_url'],
    actorName: (j['actor'] is Map) ? j['actor']['full_name'] : null,
    createdAt: DateTime.parse(j['created_at']),
  );
  Map<String, dynamic> toInsertJson() => {
    'ticket_id': ticketId,
    'actor_id': actorId,
    'action_type': actionType,
    'message': message,
    'attachment_url': attachmentUrl,
  };
}
