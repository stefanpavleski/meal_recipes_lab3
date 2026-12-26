import 'package:material_ui/material_ui.dart';

import '../models/reminder_settings.dart';
import '../services/notification_service.dart';
import '../services/push_service.dart';

/// Поставки за дневниот потсетник „рецепт на денот".
class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final _notifications = NotificationService.instance;
  final _push = PushService.instance;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _setEnabled(bool enabled) async {
    if (enabled) {
      final granted = await _notifications.requestPermission();
      if (!mounted) return;
      if (!granted) {
        _showMessage('Нотификациите не се дозволени за апликацијата.');
        return;
      }
      await _push.register();
    } else {
      await _push.unregister();
    }
    await _notifications.updateSettings(
      _notifications.settings.copyWith(enabled: enabled),
    );
  }

  Future<void> _pickTime(ReminderSettings settings) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: settings.hour, minute: settings.minute),
      helpText: 'Време на потсетникот',
    );
    if (picked == null) return;
    await _notifications.updateSettings(
      settings.copyWith(hour: picked.hour, minute: picked.minute),
    );
  }

  Future<void> _sendTest() async {
    final granted = await _notifications.requestPermission();
    if (!mounted) return;
    if (!granted) {
      _showMessage('Нотификациите не се дозволени за апликацијата.');
      return;
    }
    await _notifications.showNow();
    if (mounted) _showMessage('Тест нотификацијата е испратена.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Потсетник')),
      body: ListenableBuilder(
        listenable: _notifications,
        builder: (context, _) {
          final settings = _notifications.settings;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_active_outlined),
                      title: const Text('Дневен потсетник'),
                      subtitle: const Text(
                        'Нотификација за рандом рецептот на денот',
                      ),
                      value: settings.enabled,
                      onChanged: _notifications.isSupported
                          ? _setEnabled
                          : null,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.schedule),
                      title: const Text('Време'),
                      subtitle: const Text('Секој ден во избраното време'),
                      trailing: Text(
                        settings.formattedTime,
                        style: theme.textTheme.titleLarge,
                      ),
                      enabled: settings.enabled,
                      onTap: () => _pickTime(settings),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _notifications.isSupported ? _sendTest : null,
                icon: const Icon(Icons.send_outlined),
                label: const Text('Испрати тест нотификација'),
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _push.isReady ? Icons.cloud_done_outlined : Icons.cloud_off,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _push.isReady
                          ? 'Поврзано со Firebase Cloud Messaging. Push пораките '
                                'испратени на темата „${PushService.topic}" '
                                'го отвораат рецептот на денот.'
                          : 'Firebase не е достапен; работи само локалниот '
                                'потсетник.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
