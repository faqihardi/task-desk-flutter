class AppConstants {
  // env keys
  static const envUrl = 'SUPABASE_URL';
  static const envAnonKey = 'SUPABASE_ANON_KEY';

  // tables & bucket
  static const tProfiles = 'profiles';
  static const tCategories = 'categories';
  static const tTickets = 'tickets';
  static const tTicketLogs = 'ticket_logs';
  static const bucketAttachments = 'ticket-attachments';

  // status
  static const sOpen = 'OPEN';
  static const sInProgress = 'IN_PROGRESS';
  static const sWaitingInfo = 'WAITING_INFO';
  static const sResolved = 'RESOLVED';
  static const sClosed = 'CLOSED';
  static const statuses = [
    sOpen,
    sInProgress,
    sWaitingInfo,
    sResolved,
    sClosed,
  ];
  static const statusLabels = {
    sOpen: 'Open',
    sInProgress: 'In Progress',
    sWaitingInfo: 'Waiting Info',
    sResolved: 'Resolved',
    sClosed: 'Closed',
  };

  // priority
  static const pLow = 'low';
  static const pMedium = 'medium';
  static const pHigh = 'high';
  static const pUrgent = 'urgent';
  static const priorities = [pLow, pMedium, pHigh, pUrgent];
  static const priorityLabels = {
    pLow: 'Low',
    pMedium: 'Medium',
    pHigh: 'High',
    pUrgent: 'Urgent',
  };

  // saran departemen (register/profile)
  static const departments = [
    'IT',
    'Marketing',
    'Finance',
    'HR',
    'Operations',
    'General Affairs',
    'Sales',
    'Customer Service',
    'Lainnya',
  ];
}
