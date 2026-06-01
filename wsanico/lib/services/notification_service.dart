// Disabling notifications to fix web compilation errors.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  Future<void> init() async {}
  Future<void> scheduleTaskReminder(dynamic task) async {}
  Future<void> cancelTaskReminder(dynamic task) async {}
}
