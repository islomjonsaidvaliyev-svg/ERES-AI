import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/core/services/local_reminder_service.dart';

void main() {
  group('LocalReminderService validation', () {
    test('rejects a reminder scheduled in the past', () async {
      await expectLater(
        LocalReminderService.instance.schedule(
          id: 1,
          title: 'Past reminder',
          body: 'This should not be scheduled',
          scheduledAt: DateTime.now().subtract(const Duration(minutes: 1)),
        ),
        throwsArgumentError,
      );
    });

    test('rejects an empty reminder title', () async {
      await expectLater(
        LocalReminderService.instance.schedule(
          id: 2,
          title: '  ',
          body: 'Reminder body',
          scheduledAt: DateTime.now().add(const Duration(minutes: 5)),
        ),
        throwsArgumentError,
      );
    });
  });
}
