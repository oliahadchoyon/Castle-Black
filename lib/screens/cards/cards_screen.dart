import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:castle_black/core/theme.dart';
import 'package:castle_black/core/app_state.dart';
import 'package:castle_black/models/credit_card.dart';
import 'package:castle_black/widgets/common/buttons.dart';
import 'package:castle_black/widgets/cards/card_entry_sheet.dart';

class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key});
  @override State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          _buildSearchBar(),
          Expanded(child: _buildMeshDeck()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SECURE WALLET', style: TextStyle(color: CB.textPrimary, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 4)),
                Text('Advanced Mesh Infrastructure', style: TextStyle(color: CB.textMuted, fontSize: 12)),
              ],
            ),
          ),
          CBIconBtn(
            icon: Icons.add_rounded,
            primary: true,
            onTap: () => _openAddSheet(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: TextField(
        onChanged: (v) => setState(() => _search = v),
        style: TextStyle(color: CB.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search cards by bank name...',
          hintStyle: TextStyle(color: CB.textMuted),
          prefixIcon: Icon(Icons.search_rounded, color: CB.textMuted, size: 20),
          filled: true,
          fillColor: CB.surface2,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }

  void _openAddSheet({CreditCard? card}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CardEntrySheet(existingCard: card),
    );
  }

  Widget _buildMeshDeck() {
    return StreamBuilder<List<CreditCard>>(
      stream: AppState.cardsList,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        final list = snapshot.data!.where((c) => 
          c.bankName.toLowerCase().contains(_search.toLowerCase())
        ).toList();
        
        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.credit_card_off_rounded, size: 48, color: CB.surface3),
                const SizedBox(height: 16),
                Text(_search.isEmpty ? 'Safe is empty' : 'No matching cards found', style: TextStyle(color: CB.textMuted)),
                if (_search.isEmpty) ...[
                  const SizedBox(height: 12),
                  TextButton(onPressed: () => _openAddSheet(), child: Text('Initialize First Card', style: TextStyle(color: CB.cyan))),
                ],
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 32),
          itemBuilder: (context, i) {
            return _DesignfullCard(
              card: list[i],
              onEdit: () => _openAddSheet(card: list[i]),
            );
          },
        );
      },
    );
  }
}

class _DesignfullCard extends StatefulWidget {
  final CreditCard card;
  final VoidCallback onEdit;
  const _DesignfullCard({required this.card, required this.onEdit});

  @override
  State<_DesignfullCard> createState() => _DesignfullCardState();
}

class _DesignfullCardState extends State<_DesignfullCard> {
  bool _revealed = false;

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      backgroundColor: CB.success,
      content: Text('Copied to encrypted clipboard'),
      duration: Duration(seconds: 1),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 240,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: CB.surface, // Base color
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 40, offset: const Offset(0, 20)),
          BoxShadow(color: widget.card.color1.withValues(alpha: 0.2), blurRadius: 60, spreadRadius: -20),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            // --- MESH BACKGROUND (DESIGN-FULL) ---
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(color: widget.card.color1.withValues(alpha: 0.8)),
                child: Stack(
                  children: [
                    // Dynamic blurred shapes
                    Positioned(
                      top: -100, right: -100,
                      child: _MeshCircle(color: widget.card.color2, size: 300),
                    ),
                    const Positioned(
                      bottom: -50, left: -50,
                      child: _MeshCircle(color: Colors.white, size: 200, opacity: 0.15),
                    ),
                    Positioned(
                      top: 50, left: 100,
                      child: _MeshCircle(color: widget.card.color2, size: 150, opacity: 0.2),
                    ),
                  ],
                ),
              ),
            ),

            // Holographic Strip
            Positioned(
              right: 80, top: 0, bottom: 0, width: 40,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: 0.05), Colors.white.withValues(alpha: 0)],
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // Frosted Content Panel
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.card.bankName.toUpperCase(), 
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 2, shadows: [Shadow(blurRadius: 4, color: Colors.black26)])),
                          Text(widget.card.cardType.toUpperCase(), 
                            style: const TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Icon(Icons.wifi_rounded, color: Colors.white.withValues(alpha: 0.5), size: 24),
                    ],
                  ),
                  const Spacer(),
                  
                  // Chip Area
                  Container(
                    width: 54, height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.orange[300]!, Colors.orange[600]!], begin: Alignment.topLeft),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(4, 4))],
                    ),
                    child: Center(child: Icon(Icons.grid_3x3_rounded, size: 30, color: Colors.black.withValues(alpha: 0.15))),
                  ),
                  const SizedBox(height: 20),

                  // Card Number Panel
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        child: GestureDetector(
                          onTap: () => _copy(widget.card.cardNumber),
                          child: Text(
                            _revealed ? widget.card.cardNumber : '••••  ••••  ••••  ${widget.card.cardNumber.substring(widget.card.cardNumber.length - 4)}',
                            style: const TextStyle(
                              color: Colors.white, 
                              fontSize: 20, 
                              fontWeight: FontWeight.bold, 
                              letterSpacing: 2,
                              fontFamily: 'monospace',
                              shadows: [Shadow(color: Colors.black38, blurRadius: 2, offset: Offset(1,1))]
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),
                  
                  // Bottom Row: Stats & Hover Actions
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('HOLDER', style: TextStyle(color: Colors.white70, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1)),
                            Text(widget.card.cardHolder.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('EXP', style: TextStyle(color: Colors.white70, fontSize: 8, fontWeight: FontWeight.bold)),
                          Text(widget.card.expiry, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('CVV', style: TextStyle(color: Colors.white70, fontSize: 8, fontWeight: FontWeight.bold)),
                          Text(_revealed ? widget.card.cvv : '***', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(width: 12),
                      
                      // --- HOVER ACTIONS ---
                      _HoverAction(
                        label: _revealed ? 'HIDE' : 'REVEAL', 
                        icon: _revealed ? Icons.visibility_off_rounded : Icons.visibility_rounded, 
                        onTap: () => setState(() => _revealed = !_revealed),
                        active: _revealed,
                      ),
                      _HoverAction(
                        label: 'COPY', 
                        icon: Icons.copy_rounded, 
                        onTap: () => _copy(widget.card.cardNumber),
                      ),
                      _HoverAction(
                        label: 'EXPORT', 
                        icon: Icons.ios_share_rounded, 
                        onTap: () => AppState.exportItem(widget.card.toJson(), 'Export Card: ${widget.card.bankName}'),
                      ),
                      _HoverAction(
                        label: 'EDIT', 
                        icon: Icons.edit_rounded, 
                        onTap: widget.onEdit,
                      ),
                      _HoverAction(
                        label: 'DELETE', 
                        icon: Icons.delete_outline_rounded, 
                        color: Colors.redAccent,
                        onTap: () => AppState.removeCard(widget.card.id),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MeshCircle extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;
  const _MeshCircle({required this.color, required this.size, this.opacity = 0.5});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
        child: Container(color: Colors.transparent),
      ),
    );
  }
}

class _HoverAction extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final Color? color;
  const _HoverAction({required this.label, required this.icon, required this.onTap, this.active = false, this.color});

  @override
  State<_HoverAction> createState() => _HoverActionState();
}

class _HoverActionState extends State<_HoverAction> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _isHovered ? (widget.color ?? Colors.white).withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _isHovered ? (widget.color ?? Colors.white).withValues(alpha: 0.2) : Colors.transparent),
          ),
          child: Row(
            children: [
              AnimatedScale(
                scale: _isHovered ? 1.15 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(widget.icon, color: widget.active ? CB.cyan : (widget.color ?? Colors.white70), size: 20),
              ),
              ClipRect(
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 300),
                  alignment: Alignment.centerLeft,
                  widthFactor: _isHovered ? 1.0 : 0.0,
                  curve: Curves.easeOutCubic,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      widget.label, 
                      style: TextStyle(
                        color: widget.color ?? Colors.white, 
                        fontSize: 10, 
                        fontWeight: FontWeight.bold, 
                        letterSpacing: 1
                      )
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
