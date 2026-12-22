import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:url_launcher/url_launcher.dart';

class PickedContact {
  final String name;
  final String phone;

  PickedContact({required this.name, required this.phone});
}

class DeviceService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initNotifications() async {
    tz.initializeTimeZones();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    await _notifications.initialize(settings: settings);

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'warung_due_channel',
        'Pengingat Jatuh Tempo',
        channelDescription: 'Notifikasi pengingat utang warung',
        importance: Importance.max,
        priority: Priority.high,
      ),
    );
    await _notifications.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }

  Future<void> scheduleDueReminder({
    required int notificationId,
    required String customerName,
    required double remainingAmount,
    required DateTime dueDate,
  }) async {
    try {
      final formatted = NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp ',
        decimalDigits: 0,
      ).format(remainingAmount);

      final scheduled = tz.TZDateTime.from(
        DateTime(dueDate.year, dueDate.month, dueDate.day, 8, 0),
        tz.local,
      );

      if (scheduled.isBefore(tz.TZDateTime.now(tz.local))) return;

      await _notifications.zonedSchedule(
        id: notificationId,
        title: 'Jatuh Tempo Utang Warung',
        body: 'Tagihan $customerName sebesar $formatted jatuh tempo hari ini.',
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'warung_due_channel',
            'Pengingat Jatuh Tempo',
            channelDescription: 'Notifikasi pengingat utang warung',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      // Abaikan jika izin alarm terjadwal dibatasi perangkat
    }
  }

  Future<void> cancelReminder(int notificationId) async {
    await _notifications.cancel(id: notificationId);
  }

  Future<PickedContact?> pickContact() async {
    final status =
        await FlutterContacts.permissions.request(PermissionType.read);
    if (status != PermissionStatus.granted &&
        status != PermissionStatus.limited) {
      return null;
    }

    final picked = await FlutterContacts.native.showPicker();
    if (picked == null) return null;

    Contact contact = picked;
    final contactId = picked.id;
    if (contactId != null) {
      final detailed = await FlutterContacts.get(
        contactId,
        properties: {ContactProperty.name, ContactProperty.phone},
      );
      if (detailed != null) {
        contact = detailed;
      }
    }

    final phone =
        contact.phones.isNotEmpty ? contact.phones.first.number : '';

    return PickedContact(
      name: contact.displayName ?? '',
      phone: phone,
    );
  }

  Future<bool> sendWhatsAppReminder({
    required String phoneNumber,
    required String customerName,
    required String itemsNote,
    required double remainingAmount,
    required DateTime dueDate,
  }) async {
    String cleanPhone = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhone.startsWith('0')) {
      cleanPhone = '62${cleanPhone.substring(1)}';
    }

    final formattedAmount = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(remainingAmount);
    final formattedDate = DateFormat('dd/MM/yyyy').format(dueDate);

    final text = Uri.encodeComponent(
      'Halo $customerName, mengingatkan catatan belanja di warung '
      '($itemsNote) dengan sisa tagihan sebesar *$formattedAmount* '
      'jatuh tempo tanggal $formattedDate. Terima kasih.',
    );

    final uri = Uri.parse('https://wa.me/$cleanPhone?text=$text');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}