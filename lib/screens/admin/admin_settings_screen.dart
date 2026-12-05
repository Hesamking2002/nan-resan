import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nan_resan/services/settings_service.dart';
import 'package:nan_resan/models/settings_model.dart';
import 'package:nan_resan/theme/app_theme.dart';
import 'package:nan_resan/widgets/custom_button.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _startController = TextEditingController(text: '07:00');
  final _endController = TextEditingController(text: '09:00');
  String _selectedDay = 'همه روزها';

  final List<String> _days = [
    'همه روزها',
    'شنبه',
    'یکشنبه',
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنجشنبه',
    'جمعه',
  ];

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('تنظیمات'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'برنامه زمانی سفارش',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedDay,
              decoration: const InputDecoration(labelText: 'روز'),
              items: _days
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedDay = v!),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _startController,
                    decoration: const InputDecoration(
                      labelText: 'ساعت شروع',
                      hintText: '07:00',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _endController,
                    decoration: const InputDecoration(
                      labelText: 'ساعت پایان',
                      hintText: '09:00',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: 'ذخیره برنامه زمانی',
              onPressed: () async {
                final schedule = ScheduleModel(
                  day: _selectedDay,
                  startTime: _startController.text.trim(),
                  endTime: _endController.text.trim(),
                );
                await settings.setSchedule([schedule]);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('برنامه زمانی ذخیره شد'),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 24),
            if (settings.schedules.isNotEmpty) ...[
              const Text(
                'برنامه فعلی',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...settings.schedules.map((s) => ListTile(
                    title: Text(s.day),
                    subtitle: Text('${s.startTime} تا ${s.endTime}'),
                  )),
            ],
            const Divider(height: 40),
            const Text(
              'قیمت و مشخصات بسته (ثابت)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const ListTile(
              title: Text('قیمت هر بسته'),
              trailing: Text('۲۵٬۰۰۰ تومان', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const ListTile(
              title: Text('تعداد نان در هر بسته'),
              trailing: Text('۴ عدد', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
