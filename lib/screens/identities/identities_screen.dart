import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:castle_black/core/theme.dart';
import 'package:castle_black/core/app_state.dart';
import 'package:castle_black/models/identity_entry.dart';
import 'package:castle_black/widgets/common/buttons.dart';
import 'package:castle_black/widgets/identities/identity_entry_sheet.dart';

class IdentitiesScreen extends StatefulWidget {
  const IdentitiesScreen({super.key});
  @override State<IdentitiesScreen> createState() => _IdentitiesScreenState();
}

class _IdentitiesScreenState extends State<IdentitiesScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _buildHeader(),
          _buildSearchBar(),
          Expanded(child: _buildIdentitiesList()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SECURE IDENTITIES', style: TextStyle(color: CB.textPrimary, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 4)),
                Text('Official Credentials Vault', style: TextStyle(color: CB.textMuted, fontSize: 12)),
              ],
            ),
          ),
          CBIconBtn(
            icon: Icons.add_rounded,
            primary: true,
            onTap: () => _openSheet(context),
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
          hintText: 'Search documents by title...',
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

  Widget _buildIdentitiesList() {
    return StreamBuilder<List<IdentityEntry>>(
      stream: AppState.identitiesList,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        final list = snapshot.data!.where((e) => 
          e.title.toLowerCase().contains(_search.toLowerCase()) || 
          e.type.toLowerCase().contains(_search.toLowerCase())
        ).toList();

        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.badge_outlined, size: 48, color: CB.surface3),
                const SizedBox(height: 16),
                Text(_search.isEmpty ? 'Safe is empty' : 'No document matches found', style: TextStyle(color: CB.textMuted)),
                if (_search.isEmpty) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => _openSheet(context),
                    child: Text('Initialize First Identity', style: TextStyle(color: CB.cyan)),
                  ),
                ],
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(24),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, i) => _CyberIDTile(
            entry: list[i],
            onEdit: () => _openSheet(context, entry: list[i]),
          ),
        );
      },
    );
  }

  void _openSheet(BuildContext context, {IdentityEntry? entry}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => IdentityEntrySheet(existingEntry: entry),
    );
  }
}

class _CyberIDTile extends StatefulWidget {
  final IdentityEntry entry;
  final VoidCallback onEdit;
  const _CyberIDTile({required this.entry, required this.onEdit});
  @override State<_CyberIDTile> createState() => _CyberIDTileState();
}

class _CyberIDTileState extends State<_CyberIDTile> {
  bool _revealed = false;
  bool _expanded = false;

  void _copy() {
    Clipboard.setData(ClipboardData(text: widget.entry.number));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      backgroundColor: CB.success,
      content: Text('Document number copied to clipboard'),
      duration: Duration(seconds: 1),
    ));
  }

  @override
  Widget build(BuildContext context) {
    bool expiring = widget.entry.isExpiringSoon;
    Color alertColor = expiring ? Colors.redAccent : CB.cyan;
    Color secondaryGlow = expiring ? Colors.red[900]!.withValues(alpha: 0.2) : CB.cyan.withValues(alpha: 0.1);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      height: _expanded ? 290 : 130,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: CB.surface,
        border: Border.all(color: alertColor.withValues(alpha: 0.2), width: 1.5),
        boxShadow: [
          BoxShadow(color: alertColor.withValues(alpha: 0.1), blurRadius: 15, spreadRadius: 1),
          BoxShadow(color: secondaryGlow, blurRadius: 40, spreadRadius: -15),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Mesh Glow
            Positioned(
              right: -20, top: -20,
              child: Container(
                width: 140, height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [alertColor.withValues(alpha: 0.2), Colors.transparent],
                    stops: const [0.0, 1.0],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Document Icon Glass
                      Container(
                        width: 54, height: 54,
                        decoration: BoxDecoration(
                          color: widget.entry.iconColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: alertColor.withValues(alpha: 0.3)),
                          boxShadow: [BoxShadow(color: alertColor.withValues(alpha: 0.1), blurRadius: 10)],
                        ),
                        child: Icon(widget.entry.icon, color: widget.entry.iconColor, size: 28),
                      ),
                      const SizedBox(width: 20),
                      
                      // Content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(widget.entry.title.toUpperCase(), 
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                            const SizedBox(height: 4),
                            Text(_revealed ? widget.entry.number : '${widget.entry.type} • Secured', 
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _revealed ? Colors.white : CB.textMuted, 
                                fontSize: 11, 
                                fontWeight: _revealed ? FontWeight.bold : FontWeight.normal,
                                fontFamily: _revealed ? 'monospace' : null,
                              )),
                          ],
                        ),
                      ),

                      // Hovers
                      _HoverAction(
                        label: _revealed ? 'HIDE' : 'REVEAL', 
                        icon: _revealed ? Icons.visibility_off_rounded : Icons.visibility_rounded, 
                        onTap: () => setState(() => _revealed = !_revealed),
                        active: _revealed,
                      ),
                      _HoverAction(
                        label: 'COPY', 
                        icon: Icons.copy_rounded, 
                        onTap: _copy,
                      ),
                      _HoverAction(
                        label: 'EXPORT', 
                        icon: Icons.ios_share_rounded, 
                        onTap: () => AppState.exportItem(widget.entry.toJson(), 'Export ID: ${widget.entry.title}'),
                      ),
                      _HoverAction(
                        label: _expanded ? 'CLOSE' : 'VIEW ALL', 
                        icon: _expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded, 
                        onTap: () => setState(() => _expanded = !_expanded),
                      ),
                      _HoverAction(
                        label: 'EDIT', 
                        icon: Icons.edit_note_rounded, 
                        onTap: widget.onEdit,
                      ),
                      _HoverAction(
                        label: 'DELETE', 
                        icon: Icons.delete_outline_rounded, 
                        color: Colors.redAccent,
                        onTap: () => AppState.removeIdentity(widget.entry.id),
                      ),
                    ],
                  ),
                  
                  if (_expanded) ...[
                    const SizedBox(height: 20),
                    const Divider(color: Colors.white10),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Row(
                        children: [
                          _buildIDDetail('EXPIRY', widget.entry.expiry, expiring ? Icons.warning_amber_rounded : Icons.event_available_rounded, 
                            color: expiring ? Colors.redAccent : Colors.greenAccent),
                          const SizedBox(width: 24),
                          _buildIDDetail('NOTES', widget.entry.notes.isEmpty ? 'No extra data' : widget.entry.notes, Icons.description_rounded),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIDDetail(String label, String value, IconData icon, {Color? color}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color ?? CB.textMuted, size: 12),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(color: CB.textMuted, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ],
          ),
          const SizedBox(height: 6),
          Text(value, 
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color ?? Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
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
          margin: const EdgeInsets.only(left: 4),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: _isHovered ? Colors.white.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: _isHovered ? 1.2 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(widget.icon, color: widget.active ? CB.cyan : (widget.color ?? CB.steelMid), size: 20),
              ),
              ClipRect(
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 250),
                  alignment: Alignment.centerLeft,
                  widthFactor: _isHovered ? 1.0 : 0.0,
                  curve: Curves.easeOutCubic,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      widget.label, 
                      style: TextStyle(
                          color: widget.color ?? Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5)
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
