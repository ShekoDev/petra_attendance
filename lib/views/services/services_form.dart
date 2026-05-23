import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/service_skill_model.dart';

class ServiceForm extends StatefulWidget {
  final ServiceSkill? initialService;
  final Function(ServiceSkill) onSave;

  const ServiceForm({super.key, this.initialService, required this.onSave});

  @override
  State<ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<ServiceForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _categoryController;
  String _selectedLevel = 'Basic';

  final List<String> _skillLevels = ['Basic', 'Professional', 'Master'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialService?.name ?? '');
    _categoryController = TextEditingController(text: widget.initialService?.category ?? '');
    _selectedLevel = widget.initialService?.skillLevelRequired ?? 'Basic';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.initialService == null ? 'إضافة خدمة/مهارة جديدة' : 'تعديل الخدمة/المهارة',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'Amiri',
                color: AppTheme.primaryGreen,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الخدمة/المهارة',
                hintText: 'مثال: قص خرسانة، لحام...',
              ),
              validator: (value) => value == null || value.isEmpty ? 'يرجى إدخال الاسم' : null,
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _categoryController,
              decoration: const InputDecoration(
                labelText: 'التصنيف',
                hintText: 'مثال: إصلاح، حفر، مهارات عمال...',
              ),
              validator: (value) => value == null || value.isEmpty ? 'يرجى إدخال التصنيف' : null,
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _selectedLevel,
              decoration: const InputDecoration(labelText: 'مستوى المهارة المطلوب'),
              items: _skillLevels.map((level) {
                return DropdownMenuItem(
                  value: level,
                  child: Text(level, style: const TextStyle(fontFamily: 'Amiri')),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _selectedLevel = value);
              },
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  widget.onSave(ServiceSkill(
                    id: widget.initialService?.id,
                    name: _nameController.text,
                    category: _categoryController.text,
                    skillLevelRequired: _selectedLevel,
                  ));
                }
              },
              child: const Text('حفظ البيانات'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
