// ===================================================== // تطبيق مستقبلي - النسخة النهائية // Designed & Developed by Youssef Ali // Flutter - Android // =====================================================

import 'dart:convert'; import 'package:flutter/material.dart'; import 'package:file_picker/file_picker.dart'; import 'package:shared_preferences/shared_preferences.dart'; import 'package:syncfusion_flutter_pdf/pdf.dart';

void main() { runApp(const MostaqbalyApp()); }

// ================== APP ================== class MostaqbalyApp extends StatelessWidget { const MostaqbalyApp({super.key});

@override Widget build(BuildContext context) { return MaterialApp( debugShowCheckedModeBanner: false, title: 'مستقبلي', theme: ThemeData.dark().copyWith( scaffoldBackgroundColor: const Color(0xFF0F172A), primaryColor: const Color(0xFF22C55E), ), home: const SubjectsScreen(), ); } }

// ================== MODELS ================== class StudyDay { int day; int from; int to; bool done;

StudyDay({required this.day, required this.from, required this.to, this.done = false});

Map<String, dynamic> toJson() => { 'day': day, 'from': from, 'to': to, 'done': done, };

factory StudyDay.fromJson(Map<String, dynamic> json) => StudyDay( day: json['day'], from: json['from'], to: json['to'], done: json['done'], ); }

class Subject { String name; List<StudyDay> plan;

Subject({required this.name, required this.plan});

Map<String, dynamic> toJson() => { 'name': name, 'plan': plan.map((e) => e.toJson()).toList(), };

factory Subject.fromJson(Map<String, dynamic> json) => Subject( name: json['name'], plan: (json['plan'] as List).map((e) => StudyDay.fromJson(e)).toList(), ); }

// ================== STORAGE ================== class StorageService { static const String key = 'subjects';

static Future<List<Subject>> loadSubjects() async { final prefs = await SharedPreferences.getInstance(); final data = prefs.getString(key); if (data == null) return []; return (json.decode(data) as List).map((e) => Subject.fromJson(e)).toList(); }

static Future<void> saveSubjects(List<Subject> subjects) async { final prefs = await SharedPreferences.getInstance(); prefs.setString(key, json.encode(subjects.map((e) => e.toJson()).toList())); } }

// ================== SCREENS ================== class SubjectsScreen extends StatefulWidget { const SubjectsScreen({super.key});

@override State<SubjectsScreen> createState() => _SubjectsScreenState(); }

class _SubjectsScreenState extends State<SubjectsScreen> { List<Subject> subjects = [];

@override void initState() { super.initState(); load(); }

Future<void> load() async { subjects = await StorageService.loadSubjects(); setState(() {}); }

@override Widget build(BuildContext context) { return Scaffold( appBar: AppBar( title: const Text('مستقبلي'), centerTitle: true, ), body: Column( children: [ const Padding( padding: EdgeInsets.all(8.0), child: Text('Designed & Developed by Youssef Ali', style: TextStyle(fontSize: 12, color: Colors.white54)), ), Expanded( child: ListView.builder( itemCount: subjects.length, itemBuilder: (context, index) { final s = subjects[index]; final done = s.plan.where((d) => d.done).length; final progress = (done / s.plan.length * 100).round();

return Card(
              color: const Color(0xFF1E293B),
              margin: const EdgeInsets.all(8),
              child: ListTile(
                title: Text(s.name),
                subtitle: Text('نسبة الإنجاز: $progress%'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PlanScreen(subject: s, onUpdate: load)),
                ),
              ),
            );
          },
        ),
      ),
    ],
  ),
  floatingActionButton: FloatingActionButton(
    onPressed: () async {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddSubjectScreen()));
      load();
    },
    child: const Icon(Icons.add),
  ),
);

} }

class AddSubjectScreen extends StatefulWidget { const AddSubjectScreen({super.key});

@override State<AddSubjectScreen> createState() => _AddSubjectScreenState(); }

class _AddSubjectScreenState extends State<AddSubjectScreen> { final nameController = TextEditingController(); final daysController = TextEditingController(); int totalPages = 0;

Future<void> pickPdf() async { final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']); if (result != null) { final doc = PdfDocument(inputBytes: result.files.first.bytes); totalPages = doc.pages.count; doc.dispose(); setState(() {}); } }

Future<void> save() async { final days = int.parse(daysController.text); int perDay = (totalPages / days).ceil(); int current = 1; List<StudyDay> plan = [];

for (int i = 1; i <= days; i++) {
  int to = (current + perDay - 1);
  if (to > totalPages) to = totalPages;
  plan.add(StudyDay(day: i, from: current, to: to));
  current = to + 1;
}

final subjects = await StorageService.loadSubjects();
subjects.add(Subject(name: nameController.text, plan: plan));
await StorageService.saveSubjects(subjects);
Navigator.pop(context);

}

@override Widget build(BuildContext context) { return Scaffold( appBar: AppBar(title: const Text('إضافة مادة')), body: Padding( padding: const EdgeInsets.all(16), child: Column( children: [ TextField(controller: nameController, decoration: const InputDecoration(labelText: 'اسم المادة')), TextField(controller: daysController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'عدد الأيام')), const SizedBox(height: 16), ElevatedButton(onPressed: pickPdf, child: const Text('رفع ملف PDF')), if (totalPages > 0) Text('عدد الصفحات: $totalPages'), const Spacer(), ElevatedButton(onPressed: save, child: const Text('إنشاء الخطة')), ], ), ), ); } }

class PlanScreen extends StatefulWidget { final Subject subject; final VoidCallback onUpdate;

const PlanScreen({super.key, required this.subject, required this.onUpdate});

@override State<PlanScreen> createState() => _PlanScreenState(); }

class _PlanScreenState extends State<PlanScreen> { Future<void> toggleDone(int index) async { setState(() { widget.subject.plan[index].done = !widget.subject.plan[index].done; }); final subjects = await StorageService.loadSubjects(); final i = subjects.indexWhere((s) => s.name == widget.subject.name); subjects[i] = widget.subject; await StorageService.saveSubjects(subjects); widget.onUpdate(); }

@override Widget build(BuildContext context) { final done = widget.subject.plan.where((d) => d.done).length; final progress = (done / widget.subject.plan.length * 100).round();

return Scaffold(
  appBar: AppBar(title: Text(widget.subject.name)),
  body: Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            LinearProgressIndicator(value: done / widget.subject.plan.length),
            const SizedBox(height: 8),
            Text('نسبة الإنجاز: $progress%'),
          ],
        ),
      ),
      Expanded(
        child: ListView.builder(
          itemCount: widget.subject.plan.length,
          itemBuilder: (context, index) {
            final d = widget.subject.plan[index];
            return Card(
              color: d.done ? Colors.green.withOpacity(0.3) : const Color(0xFF1E293B),
              child: ListTile(
                title: Text('اليوم ${d.day}'),
                subtitle: Text('من صفحة ${d.from} إلى ${d.to}'),
                trailing: IconButton(
                  icon: Icon(d.done ? Icons.check_circle : Icons.radio_button_unchecked),
                  onPressed: () => toggleDone(index),
                ),
              ),
            );
          },
        ),
      ),
    ],
  ),
);

} }
