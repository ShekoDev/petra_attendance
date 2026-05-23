import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/database_service.dart';
import '../../models/equipment_model.dart';
import '../../core/theme/app_theme.dart';

class EquipmentScreen extends StatefulWidget {
  const EquipmentScreen({super.key});

  @override
  State<EquipmentScreen> createState() => _EquipmentScreenState();
}

class _EquipmentScreenState extends State<EquipmentScreen> {
  final DatabaseService _dbService = DatabaseService();

  void _showEquipmentDialog({Equipment? equipment}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EquipmentFormDialog(
        equipment: equipment,
        onSave: () {
          if (mounted) setState(() {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.proGrey,
      appBar: AppBar(
        elevation: 0,
        title: Text('أسطول المعدات', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: AppTheme.petraGold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.petraGold),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: FutureBuilder<List<Equipment>>(
              future: _dbService.fetchEquipment(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.petraGold));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.handyman_rounded, size: 80, color: Colors.grey.withOpacity(0.3)),
                        const SizedBox(height: 16),
                        Text('لا توجد معدات مسجلة حالياً', style: GoogleFonts.cairo(color: Colors.grey, fontSize: 18)),
                      ],
                    )
                  );
                }

                final equipments = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: equipments.length,
                  itemBuilder: (context, index) {
                    final eq = equipments[index];
                    return _buildEquipmentCard(eq);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showEquipmentDialog(),
        backgroundColor: AppTheme.petraGold,
        icon: const Icon(Icons.add_rounded, color: AppTheme.darkGreen),
        label: Text('إضافة معدة', style: GoogleFonts.cairo(color: AppTheme.darkGreen, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(25, 10, 25, 35),
      decoration: const BoxDecoration(
        color: AppTheme.darkGreen,
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(35), bottomRight: Radius.circular(35)),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('تتبع جاهزية المعدات', style: GoogleFonts.cairo(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text('مراقبة حالة ماكينات الكور والقص والأجهزة الفنية', style: GoogleFonts.cairo(color: Colors.white60, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildEquipmentCard(Equipment eq) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 6))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: eq.isWorking ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.settings_suggest_rounded,
            color: eq.isWorking ? Colors.green : Colors.red,
            size: 28,
          ),
        ),
        title: Text(
          eq.name,
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.darkGreen),
        ),
        subtitle: Row(
          children: [
            Container(
              width: 10, height: 10,
              decoration: BoxDecoration(color: eq.isWorking ? Colors.green : Colors.red, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(
              eq.isWorking ? 'جاهزة للعمل فوراً' : 'خارج الخدمة / صيانة',
              style: GoogleFonts.cairo(color: eq.isWorking ? Colors.green[700] : Colors.red[700], fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit_note_rounded, color: AppTheme.petraGold, size: 28),
          onPressed: () => _showEquipmentDialog(equipment: eq),
        ),
      ),
    );
  }
}

class EquipmentFormDialog extends StatefulWidget {
  final Equipment? equipment;
  final VoidCallback onSave;

  const EquipmentFormDialog({super.key, this.equipment, required this.onSave});

  @override
  State<EquipmentFormDialog> createState() => _EquipmentFormDialogState();
}

class _EquipmentFormDialogState extends State<EquipmentFormDialog> {
  final DatabaseService _dbService = DatabaseService();
  final _nameController = TextEditingController();
  bool _isWorking = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.equipment != null) {
      _nameController.text = widget.equipment!.name;
      _isWorking = widget.equipment!.isWorking;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(35))),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 25),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
          const SizedBox(height: 25),
          Text(widget.equipment == null ? 'تسجيل معدة جديدة' : 'تحديث بيانات المعدة', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 20, color: AppTheme.darkGreen)),
          const SizedBox(height: 25),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: 'اسم المعدة / الكود',
              labelStyle: GoogleFonts.cairo(),
              prefixIcon: const Icon(Icons.build_circle_rounded, color: AppTheme.darkGreen),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            ),
          ),
          const SizedBox(height: 20),
          SwitchListTile(
            title: Text('الحالة التشغيلية (جاهزة؟)', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
            subtitle: Text(
              _isWorking ? 'المعدة تعمل بكفاءة تامة' : 'المعدة تحتاج فحص أو صيانة',
              style: GoogleFonts.cairo(fontSize: 12, color: _isWorking ? Colors.green : Colors.red),
            ),
            value: _isWorking,
            activeColor: Colors.green,
            onChanged: (val) => setState(() => _isWorking = val),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 35),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.darkGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              onPressed: _isLoading ? null : () async {
                if (_nameController.text.isEmpty) return;
                setState(() => _isLoading = true);
                try {
                  final eq = Equipment(
                    id: widget.equipment?.id,
                    name: _nameController.text.trim(),
                    isWorking: _isWorking,
                  );
                  if (widget.equipment == null) {
                    await _dbService.addEquipment(eq);
                  } else {
                    await _dbService.updateEquipment(eq);
                  }
                  widget.onSave();
                  if (mounted) Navigator.pop(context);
                } catch (e) {
                  debugPrint('Error: $e');
                } finally {
                  if (mounted) setState(() => _isLoading = false);
                }
              },
              child: _isLoading 
                ? const CircularProgressIndicator(color: Colors.white) 
                : Text('حفظ البيانات', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
          const SizedBox(height: 35),
        ],
      ),
    );
  }
}
