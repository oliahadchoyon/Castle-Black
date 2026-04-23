import 'package:flutter/material.dart';
import 'package:castle_black/core/theme.dart';
import 'package:castle_black/core/app_state.dart';
import 'package:castle_black/models/credit_card.dart';
import 'package:castle_black/widgets/common/buttons.dart';

class CardEntrySheet extends StatefulWidget {
  final CreditCard? existingCard;
  const CardEntrySheet({super.key, this.existingCard});

  @override
  State<CardEntrySheet> createState() => _CardEntrySheetState();
}

class _CardEntrySheetState extends State<CardEntrySheet> {
  final _bankCtrl = TextEditingController();
  final _holderCtrl = TextEditingController();
  final _numCtrl = TextEditingController();
  final _expCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();

  final List<List<Color>> _presets = [
    [const Color(0xFF1A1A1A), const Color(0xFF434343)], // Dark
    [const Color(0xFF0F2027), const Color(0xFF2C5364)], // Midnight
    [const Color(0xFF373B44), const Color(0xFF4286f4)], // Blue
    [const Color(0xFF8E2DE2), const Color(0xFF4A00E0)], // Purple
    [const Color(0xFF11998e), const Color(0xFF38ef7d)], // Green
    [const Color(0xFFf12711), const Color(0xFFf5af19)], // Orange
  ];

  int _selectedPreset = 0;
  String _cardType = 'Visa';

  @override
  void initState() {
    super.initState();
    if (widget.existingCard != null) {
      final c = widget.existingCard!;
      _bankCtrl.text = c.bankName;
      _holderCtrl.text = c.cardHolder;
      _numCtrl.text = c.cardNumber;
      _expCtrl.text = c.expiry;
      _cvvCtrl.text = c.cvv;
      _cardType = c.cardType;
      
      for (int i = 0; i < _presets.length; i++) {
        if (_presets[i][0].value == c.color1.value) {
          _selectedPreset = i;
          break;
        }
      }
    }
  }

  void _save() {
    if (_bankCtrl.text.isEmpty || _numCtrl.text.isEmpty) return;

    final card = CreditCard(
      id: widget.existingCard?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      bankName: _bankCtrl.text,
      cardHolder: _holderCtrl.text,
      cardNumber: _numCtrl.text,
      expiry: _expCtrl.text,
      cvv: _cvvCtrl.text,
      cardType: _cardType,
      color1: _presets[_selectedPreset][0],
      color2: _presets[_selectedPreset][1],
    );

    AppState.addCard(card);
    Navigator.pop(context);
    
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: CB.success,
      content: Text(widget.existingCard == null ? 'Card added to vault' : 'Card updated'),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.existingCard != null;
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
            Text(isEdit ? 'UPDATE CARD' : 'ADD SECURE CARD', 
              style: TextStyle(color: CB.textPrimary, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2)),
            const SizedBox(height: 24),
            
            // CARD TYPE SELECTION
            Text('CARD NETWORK', style: TextStyle(color: CB.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildTypeTab('Visa'),
                const SizedBox(width: 12),
                _buildTypeTab('Mastercard'),
              ],
            ),
            const SizedBox(height: 24),

            _buildField('Bank Name', _bankCtrl, Icons.account_balance_rounded),
            const SizedBox(height: 16),
            _buildField('Card Holder Name', _holderCtrl, Icons.person_rounded),
            const SizedBox(height: 16),
            _buildField('Card Number', _numCtrl, Icons.credit_card_rounded),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildField('Expiry (MM/YY)', _expCtrl, Icons.event_rounded)),
                const SizedBox(width: 16),
                Expanded(child: _buildField('CVV (***)', _cvvCtrl, Icons.security_rounded)),
              ],
            ),
            const SizedBox(height: 24),
            Text('CHOOSE THEME', style: TextStyle(color: CB.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _presets.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () => setState(() => _selectedPreset = i),
                  child: Container(
                    width: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: _presets[i]),
                      shape: BoxShape.circle,
                      border: _selectedPreset == i ? Border.all(color: Colors.white, width: 2) : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: CBPrimaryBtn(
                label: isEdit ? 'UPDATE INFRASTRUCTURE' : 'INITIALIZE CARD', 
                icon: isEdit ? Icons.sync_rounded : Icons.lock_rounded, 
                onTap: _save
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeTab(String type) {
    bool selected = _cardType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _cardType = type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? CB.cyan.withValues(alpha: 0.1) : CB.surface2,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? CB.cyan : Colors.transparent),
          ),
          child: Center(
            child: Text(type.toUpperCase(), 
              style: TextStyle(color: selected ? CB.cyan : CB.textMuted, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildField(String hint, TextEditingController ctrl, IconData icon) {
    return TextField(
      controller: ctrl,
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
