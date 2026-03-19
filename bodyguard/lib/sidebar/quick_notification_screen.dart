import 'package:bodyguard/common/button_widget.dart';
import 'package:bodyguard/common/number_selection.dart';
import 'package:bodyguard/utils/app_utils.dart';
import 'package:bodyguard/utils/firebase_functions.dart';
import 'package:bodyguard/utils/prefs.dart';
import 'package:bodyguard/utils/reminders.dart';
import 'package:bodyguard/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bodyguard/l10n/generated/app_localizations.dart';

class QuickNotificationScreen extends StatefulWidget {
  const QuickNotificationScreen({super.key});

  @override
  State<QuickNotificationScreen> createState() => _QuickNotificationScreenState();
}

class _QuickNotificationScreenState extends State<QuickNotificationScreen> {
  late String _selectedItem;
  int selectedHours = 0;
  int selectedMinutes = 0;
  late FToast fToast;

  final List<Map<String, dynamic>> _intervals = [
    {'label': '5 Minutes', 'duration': const Duration(minutes: 5)},
    {'label': '10 Minutes', 'duration': const Duration(minutes: 10)},
    {'label': '20 Minutes', 'duration': const Duration(minutes: 20)},
    {'label': '30 Minutes', 'duration': const Duration(minutes: 30)},
    {'label': '1 Hour', 'duration': const Duration(hours: 1)},
    {'label': 'Customized', 'duration': null},
  ];

  @override
  void initState() {
    super.initState();
    SharedPrefs().init();
    fToast = FToast();
    fToast.init(context);
    _selectedItem = '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(navigatorKey.currentContext!)!.quickNotification,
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
                  // Notification Interval card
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
                        Row(
                          children: [
                            Icon(Icons.access_time, color: AppColors.buttonColor, size: 22),
                            const SizedBox(width: 8),
                            const Text('Notification Interval', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('Receive safety check notifications at regular intervals', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                        const SizedBox(height: 16),
                        // Interval options
                        ..._intervals.map((interval) => GestureDetector(
                          onTap: () {
                            setState(() => _selectedItem = interval['label']);
                            if (interval['label'] == 'Customized') {
                              openDialog(context);
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            decoration: BoxDecoration(
                              color: _selectedItem == interval['label'] ? const Color(0xFFFDE8E8) : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _selectedItem == interval['label'] ? AppColors.buttonColor : Colors.grey.shade200,
                                width: _selectedItem == interval['label'] ? 1.5 : 1,
                              ),
                            ),
                            child: Text(
                              interval['label'],
                              style: TextStyle(
                                fontSize: 15,
                                color: _selectedItem == interval['label'] ? AppColors.buttonColor : const Color(0xFF1A1A2E),
                                fontWeight: _selectedItem == interval['label'] ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ),
                        )),
                        const SizedBox(height: 8),
                        // Info box
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0E6F0),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: RichText(
                            text: const TextSpan(
                              style: TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
                              children: [
                                TextSpan(text: 'How it works: ', style: TextStyle(fontWeight: FontWeight.bold)),
                                TextSpan(text: "You'll receive a notification at your chosen interval. If you don't respond, an alert will be sent to your emergency contacts."),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Start button
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  showLoader(context);
                  setQuickNotification(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                  elevation: 2,
                ),
                child: const Text('Start Notifications', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void openDialog(BuildContext context) {
    final hoursController = TextEditingController(text: '0');
    final minutesController = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Set Custom Time', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Enter hours and minutes', style: TextStyle(fontSize: 15, color: Colors.grey)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        const Text('Hours', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: hoursController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(':', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        const Text('Minutes', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: minutesController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
            ),
            ElevatedButton(
              onPressed: () {
                int hours = int.tryParse(hoursController.text) ?? 0;
                int minutes = int.tryParse(minutesController.text) ?? 0;
                Navigator.pop(context);
                if (hours == 0 && minutes == 0) {
                  negativeMessageToast('Please enter a valid time', fToast, context);
                  return;
                }
                DateTime currentDate = DateTime.now();
                DateTime newDateTime = currentDate.add(Duration(hours: hours, minutes: minutes));
                addQuickNotificationFirebase(newDateTime, 'QuickNotification', generateTimestampId(), 0);
                setState(() => _selectedItem = '');
                positiveMessageToast('Set reminder success', fToast);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text('Set Timer', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ],
        );
      },
    );
  }

  void setQuickNotification(BuildContext context) {
    DateTime currentDate = DateTime.now();
    int generateId = generateTimestampId();
    final match = _intervals.where((i) => i['label'] == _selectedItem).toList();
    if (match.isNotEmpty && match[0]['duration'] != null) {
      DateTime newDateTime = currentDate.add(match[0]['duration']);
      addQuickNotificationFirebase(newDateTime, 'QuickNotification', generateId, 0);
      setState(() => _selectedItem = '');
      dismissLoaderWithDelay();
      positiveMessageToast('Set reminder success', fToast);
    } else {
      dismissLoaderWithDelay();
      negativeMessageToast(AppLocalizations.of(navigatorKey.currentContext!)!.selectDuration, fToast, context);
    }
  }
}
