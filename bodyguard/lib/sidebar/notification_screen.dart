import 'package:bodyguard/common/button_widget.dart';
import 'package:bodyguard/utils/app_utils.dart';
import 'package:bodyguard/utils/firebase_functions.dart';
import 'package:bodyguard/utils/pref_key.dart';
import 'package:bodyguard/utils/prefs.dart';
import 'package:bodyguard/utils/reminders.dart';
import 'package:bodyguard/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:bodyguard/l10n/generated/app_localizations.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  String selectTime = '';
  String selectDate = '';
  String customMessage = '';
  final TextEditingController _messageController = TextEditingController();
  late FToast fToast;

  DateTime? _selectedDate;
  DateTime? _startDate;
  DateTime? _endDate;

  final List<String> _quickTemplates = [
    'I need help, please check on me',
    'Emergency situation, contact me immediately',
    "I'm in an unsafe situation",
  ];

  @override
  void initState() {
    super.initState();
    SharedPrefs().init();
    fToast = FToast();
    fToast.init(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(navigatorKey.currentContext!)!.notifications,
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.buttonColor,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Schedule Time & Custom Message card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Schedule Time header
                        Row(
                          children: [
                            Icon(Icons.access_time, color: AppColors.buttonColor, size: 22),
                            const SizedBox(width: 8),
                            const Text('Schedule Time', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                          ],
                        ),
                        const SizedBox(height: 14),
                        // Select Time field
                        GestureDetector(
                          onTap: () => _selectTime(context),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  selectTime.isEmpty ? 'Select Time' : selectTime,
                                  style: TextStyle(fontSize: 15, color: selectTime.isEmpty ? Colors.grey.shade400 : Colors.black),
                                ),
                                Icon(Icons.access_time_outlined, color: Colors.grey.shade400, size: 20),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // "or" divider
                        Row(
                          children: [
                            Expanded(child: Divider(color: Colors.grey.shade300)),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text('or', style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
                            ),
                            Expanded(child: Divider(color: Colors.grey.shade300)),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Custom Message header
                        Row(
                          children: [
                            Icon(Icons.notifications_none, color: AppColors.buttonColor, size: 22),
                            const SizedBox(width: 8),
                            const Text('Custom Message', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                          ],
                        ),
                        const SizedBox(height: 14),
                        // Message text area
                        TextField(
                          controller: _messageController,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'Enter your custom notification message...',
                            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            contentPadding: const EdgeInsets.all(16),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.buttonColor)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('This message will be sent to your emergency contacts', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Quick Templates card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Quick Templates', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                        const SizedBox(height: 12),
                        ..._quickTemplates.map((template) => GestureDetector(
                          onTap: () => setState(() => _messageController.text = template),
                          child: Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: _messageController.text == template ? const Color(0xFFE8F5E9) : Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(template, style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A2E))),
                          ),
                        )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Activate button at bottom
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => setReminders(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                  elevation: 2,
                ),
                child: const Text('Activate Notification', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null && picked != TimeOfDay.now()) {
      selectTime = '';
      //print('Selected time: ${picked.hour}:${picked.minute}');
      String period = picked.period == DayPeriod.am ? 'AM' : 'PM';
      String formattedTime = '${picked.hourOfPeriod.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')} $period';

      setState(() {
        selectTime = formattedTime;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime currentDate = _selectedDate ?? DateTime.now();

    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      initialDateRange: DateTimeRange(start: currentDate, end: currentDate),
    );

    if (picked != null && picked != DateTimeRange(start: currentDate, end: currentDate)) {
      setState(() {
        _selectedDate = picked.start;
        _startDate = picked.start;
        _endDate = picked.end;
        if (_startDate != null && _endDate != null) {
          selectDate = '${DateFormat.yMd().format(_startDate!)} - ${DateFormat.yMd().format(_endDate!)}';
        }
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
    dismissLoader();
  }

  Future<void> setReminders(BuildContext context) async {
    if (selectTime.isNotEmpty) {
      showLoader(context);
      int generateId = generateTimestampId();
      //Added in firebase as notifications
      //await addRemindersFirebase(selectTime, selectDate, SharedPrefs().getValue(PrefKey.userId), generateId, _startDate, _endDate, 'Notification');
      //add generateId, datetime wise, with fired tag, like and unlink tag
      //Added in firebase as all_notification
      await addReminderList(selectTime, selectDate, SharedPrefs().getValue(PrefKey.userId), generateId, _startDate, _endDate, 'QuickNotification');
      dismissLoaderWithDelay();

      await getReminderList();
      //reminder(selectTime, selectDate,generateId, _startDate, _endDate);
      setState(() {
        selectDate = '';
        selectTime = '';
      });
      positiveMessageToast('Set reminder success', fToast);
    } else {
      negativeMessageToast(AppLocalizations.of(navigatorKey.currentContext!)!.setTime, fToast, context);
    }
  }
}
