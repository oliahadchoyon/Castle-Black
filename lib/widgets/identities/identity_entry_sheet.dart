import 'package:flutter/material.dart';
import 'package:castle_black/core/theme.dart';
import 'package:castle_black/core/app_state.dart';
import 'package:castle_black/models/identity_entry.dart';
import 'package:castle_black/widgets/common/buttons.dart';

class IdentityEntrySheet extends StatefulWidget {
  final IdentityEntry? existingEntry;
  const IdentityEntrySheet({super.key, this.existingEntry});

  @override
  State<IdentityEntrySheet> createState() => _IdentityEntrySheetState();
}

class _IdentityEntrySheetState extends State<IdentityEntrySheet> {
  final _titleCtrl = TextEditingController();
  final _numCtrl = TextEditingController();
  final _expCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  
  String _type = 'Passport';
  final List<String> _types = ['Passport', 'National ID', 'Driver License', 'Social Security', 'Other'];

  IconData _getIconForType(String type) {
    switch (type) {
      case 'Passport': return Icons.flight_takeoff_rounded;
      case 'National ID': return Icons.badge_rounded;
      case 'Driver License': return Icons.directions_car_rounded;
      case 'Social Security': return Icons.security_rounded;
      default: return Icons.description_rounded;
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.existingEntry != null) {
      final e = widget.existingEntry!;
      _titleCtrl.text = e.title;
      _numCtrl.text = e.number;
      _expCtrl.text = e.expiry;
      _notesCtrl.text = e.notes;
      _type = e.type;
    }
  }

  void _save() {
    if (_titleCtrl.text.isEmpty || _numCtrl.text.isEmpty) return;

    final entry = IdentityEntry(
      id: widget.existingEntry?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleCtrl.text,
      type: _type,
      number: _numCtrl.text,
      expiry: _expCtrl.text,
      notes: _notesCtrl.text,
      icon: _getIconForType(_type),
      iconColor: _type == 'Passport' ? Colors.blueAccent : CB.cyan,
      isFavorite: widget.existingEntry?.isFavorite ?? false,
      createdAt: widget.existingEntry?.createdAt,
    );

    AppState.addIdentity(entry);
    Navigator.pop(context);
    
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: CB.success,
      content: Text(widget.existingEntry == null ? 'Identity secured in vault' : 'Identity updated'),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.existingEntry != null;
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: CB.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: CB.border, width: 2),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: CB.surface4, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 24),
            Text(isEdit ? 'UPDATE IDENTITY' : 'ADD NEW IDENTITY', 
              style: TextStyle(color: CB.textPrimary, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2)),
            const SizedBox(height: 24),
            
            Text('DOCUMENT TYPE', style: TextStyle(color: CB.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _types.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  bool selected = _type == _types[i];
                  return GestureDetector(
                    onTap: () => setState(() => _type = _types[i]),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: selected ? CB.cyan.withValues(alpha: 0.1) : CB.surface2,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: selected ? CB.cyan : Colors.transparent),
                      ),
                      child: Center(
                        child: Text(_types[i].toUpperCase(), 
                          style: TextStyle(color: selected ? CB.cyan : CB.textMuted, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            _buildField('Document Title (e.g. My Global Passport)', _titleCtrl, Icons.title_rounded),
            const SizedBox(height: 16),
            _buildField('Document Number', _numCtrl, Icons.pin_rounded),
            const SizedBox(height: 16),
            _buildField('Expiry Date (MM/YY or MM/YYYY)', _expCtrl, Icons.event_rounded),
            const SizedBox(height: 16),
            _buildField('Private Notes (Encrypted)', _notesCtrl, Icons.description_rounded, maxLines: 3),
            
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: CBPrimaryBtn(
                label: isEdit ? 'ENCRYPT UPDATES' : 'SECURE DOCUMENT', 
                icon: isEdit ? Icons.sync_lock_rounded : Icons.shield_rounded, 
                onTap: _save
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String hint, TextEditingController ctrl, IconData icon, {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: TextStyle(color: CB.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: CB.textMuted, size: 20),
        hintText: hint,
        hintStyle: TextStyle(color: CB.textMuted),
        filled: true,
        fillColor: CB.surface2,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }
}
