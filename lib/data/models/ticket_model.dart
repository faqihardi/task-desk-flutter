class TicketModel {
  final String id,
      ticketCode,
      requesterId,
      categoryId,
      title,
      description,
      priority,
      status;
  final String? assignedTo, attachmentUrl;
  final int? rating;
  final DateTime createdAt, updatedAt;
  // field tampilan opsional (diisi bila query memakai embed di fase nanti)
  final String? requesterName, assigneeName, categoryName;

  TicketModel({
    required this.id,
    required this.ticketCode,
    required this.requesterId,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    this.assignedTo,
    this.attachmentUrl,
    this.rating,
    required this.createdAt,
    required this.updatedAt,
    this.requesterName,
    this.assigneeName,
    this.categoryName,
  });

  factory TicketModel.fromJson(Map<String, dynamic> j) => TicketModel(
    id: j['id'],
    ticketCode: j['ticket_code'],
    requesterId: j['requester_id'],
    categoryId: j['category_id'],
    title: j['title'],
    description: j['description'],
    priority: j['priority'],
    status: j['status'],
    assignedTo: j['assigned_to'],
    attachmentUrl: j['attachment_url'],
    rating: (j['rating'] as num?)?.toInt(),
    createdAt: DateTime.parse(j['created_at']),
    updatedAt: DateTime.parse(j['updated_at']),
    requesterName: (j['requester'] is Map) ? j['requester']['full_name'] : null,
    assigneeName: (j['assignee'] is Map) ? j['assignee']['full_name'] : null,
    categoryName: (j['category'] is Map) ? j['category']['name'] : null,
  );

  /// Hanya field yang boleh di-insert client (status/code dari DB).
  Map<String, dynamic> toInsertJson() => {
    'requester_id': requesterId,
    'category_id': categoryId,
    'title': title,
    'description': description,
    'priority': priority,
    'attachment_url': attachmentUrl,
  };
}
