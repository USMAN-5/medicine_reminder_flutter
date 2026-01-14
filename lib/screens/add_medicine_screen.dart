import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/medicine.dart';
import '../providers/medicine_provider.dart';
import '../services/notification_service.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController doseController = TextEditingController();
  TimeOfDay? selectedTime;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Medicine')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Medicine Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: doseController,
              decoration: const InputDecoration(labelText: 'Dose'),
            ),
            const SizedBox(height: 20),

            /// TIME PICKER
            ElevatedButton(
              onPressed: () async {
                selectedTime = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                setState(() {});
              },
              child: Text(
                selectedTime == null
                    ? 'Select Time'
                    : selectedTime!.format(context),
              ),
            ),

            const SizedBox(height: 30),

            /// SAVE BUTTON
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty ||
                    doseController.text.isEmpty ||
                    selectedTime == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all fields')),
                  );
                  return;
                }

                final now = DateTime.now();

                DateTime scheduledTime = DateTime(
                  now.year,
                  now.month,
                  now.day,
                  selectedTime!.hour,
                  selectedTime!.minute,
                );

                // ✅ Ensure notification time is in the future
                if (scheduledTime.isBefore(now)) {
                  scheduledTime = scheduledTime.add(const Duration(days: 1));
                }

                // ✅ Save medicine (UI + Hive)
                context.read<MedicineProvider>().addMedicine(
                      Medicine(
                        name: nameController.text,
                        dose: doseController.text,
                        time: scheduledTime,
                      ),
                    );

                // ✅ Schedule notification (FINAL FIX)
                await NotificationService.scheduleNotification(
                  title: 'Medicine Reminder',
                  body:
                      '${nameController.text} (${doseController.text})',
                  scheduledTime: scheduledTime,
                );

                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
