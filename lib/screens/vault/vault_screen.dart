import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:castle_black/core/theme.dart';
import 'package:castle_black/core/app_state.dart';
import 'package:castle_black/models/password_entry.dart';
import 'package:castle_black/widgets/common/buttons.dart';
import 'package:castle_black/widgets/vault/password_entry_sheet.dart';

class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});
  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _buildHeader(),
          _buildSearchBar(),
          Expanded(child: _buildVaultList()),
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
                Text('SECURE VAULT',
                    style: TextStyle(
                        color: CB.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4)),
                Text('Cyber-Level Asset Management',
                    style: TextStyle(color: CB.textMuted, fontSize: 12)),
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
          hintText: 'Search encrypted records...',
          hintStyle: TextStyle(color: CB.textMuted),
          prefixIcon: Icon(Icons.search_rounded, color: CB.textMuted, size: 20),
          filled: true,
          fillColor: CB.surface2,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildVaultList() {
    return StreamBuilder<List<PasswordEntry>>(
      stream: AppState.passwordsList,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final list = snapshot.data!
            .where((p) =>
                p.title.toLowerCase().contains(_search.toLowerCase()) ||
                p.username.toLowerCase().contains(_search.toLowerCase()))
            .toList();

        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_open_rounded, size: 48, color: CB.surface3),
                const SizedBox(height: 16),
                Text(
                    _search.isEmpty
                        ? 'Safe is empty'
                        : 'No encrypted matches found',
                    style: TextStyle(color: CB.textMuted)),
                if (_search.isEmpty) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => _openSheet(context),
                    child: Text('Initialize First Password',
                        style: TextStyle(color: CB.cyan)),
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
          itemBuilder: (context, i) => _CyberTile(
            entry: list[i],
            onEdit: () => _openSheet(context, entry: list[i]),
          ),
        );
      },
    );
  }

  void _openSheet(BuildContext context, {PasswordEntry? entry}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PasswordEntrySheet(existingEntry: entry),
    );
  }
}

class _CyberTile extends StatefulWidget {
  final PasswordEntry entry;
  final VoidCallback onEdit;
  const _CyberTile({required this.entry, required this.onEdit});
  @override
  State<_CyberTile> createState() => _CyberTileState();
}

class _CyberTileState extends State<_CyberTile> {
  bool _revealed = false;
  bool _expanded = false;

  void _copy() {
    Clipboard.setData(ClipboardData(text: widget.entry.password));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      backgroundColor: CB.success,
      content: Text('Asset copied to encrypted clipboard'),
      duration: Duration(seconds: 1),
    ));
  }

  @override
  Widget build(BuildContext context) {
    Color strengthColor;
    Color secondaryGlow;
    switch (widget.entry.strength) {
      case PasswordStrength.weak:
        strengthColor = Colors.redAccent;
        secondaryGlow = Colors.red.withValues(alpha: 0.3);
        break;
      case PasswordStrength.medium:
        strengthColor = Colors.yellowAccent; // PURE YELLOW for medium
        secondaryGlow = Colors.yellow.withValues(alpha: 0.2);
        break;
      case PasswordStrength.strong:
        strengthColor = CB.success;
        secondaryGlow = CB.neonGreen.withValues(alpha: 0.2);
        break;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      height: _expanded ? 220 : 96,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: CB.surface,
        border: Border.all(
            color: strengthColor.withValues(alpha: 0.2),
            width: 1.5), // BORDER GLOW
        boxShadow: [
          // Border Glow Shadow
          BoxShadow(
              color: strengthColor.withValues(alpha: 0.1),
              blurRadius: 10,
              spreadRadius: 1),
          // Beautiful Halo Glow
          BoxShadow(
              color: secondaryGlow.withValues(alpha: 0.05),
              blurRadius: 40,
              spreadRadius: -10),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Mesh Glow 1
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      strengthColor.withValues(alpha: 0.2),
                      Colors.transparent
                    ],
                    stops: const [0.0, 1.0],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Glass Icon Panel with BORDER GLOW
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: widget.entry.iconColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: strengthColor.withValues(alpha: 0.3),
                              width: 1.5),
                          boxShadow: [
                            BoxShadow(
                                color: strengthColor.withValues(alpha: 0.15),
                                blurRadius: 8,
                                spreadRadius: 1),
                          ],
                        ),
                        child: Icon(widget.entry.icon,
                            color: widget.entry.iconColor, size: 24),
                      ),
                      const SizedBox(width: 16),

                      // Content Area
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(widget.entry.title.toUpperCase(),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1)),
                            const SizedBox(height: 2),
                            Text(
                                _revealed
                                    ? widget.entry.password
                                    : widget.entry.username,
                                style: TextStyle(
                                  color: _revealed ? CB.cyan : CB.textMuted,
                                  fontSize: 12,
                                  fontWeight: _revealed
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontFamily: _revealed ? 'monospace' : null,
                                  letterSpacing: _revealed ? 1 : 0,
                                )),
                          ],
                        ),
                      ),

                      // Interactive Hovers
                      _HoverAction(
                        label: _revealed ? 'HIDE' : 'REVEAL',
                        icon: _revealed
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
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
                        onTap: () => AppState.exportItem(widget.entry.toJson(),
                            'Export: ${widget.entry.title}'),
                      ),
                      _HoverAction(
                        label: _expanded ? 'CLOSE' : 'VIEW ALL',
                        icon: _expanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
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
                        onTap: () => AppState.removePassword(widget.entry.id),
                      ),
                    ],
                  ),
                  if (_expanded) ...[
                    const SizedBox(height: 16),
                    const Divider(color: Colors.white10),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Row(
                        children: [
                          _buildDetail(
                              'URL',
                              widget.entry.url.isEmpty
                                  ? 'Not linked'
                                  : widget.entry.url,
                              Icons.link_rounded),
                          const SizedBox(width: 24),
                          _buildDetail(
                              'NOTES',
                              widget.entry.notes.isEmpty
                                  ? 'No notes'
                                  : widget.entry.notes,
                              Icons.description_rounded),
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

  Widget _buildDetail(String label, String value, IconData icon) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: CB.textMuted, size: 12),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      color: CB.textMuted,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1)),
            ],
          ),
          const SizedBox(height: 4),
          Text(value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.normal)),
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
  const _HoverAction(
      {required this.label,
      required this.icon,
      required this.onTap,
      this.active = false,
      this.color});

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
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: _isHovered
                ? (widget.color ?? Colors.white).withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: _isHovered ? 1.2 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(widget.icon,
                    color:
                        widget.active ? CB.cyan : (widget.color ?? CB.steelMid),
                    size: 18),
              ),
              ClipRect(
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 250),
                  alignment: Alignment.centerLeft,
                  widthFactor: _isHovered ? 1.0 : 0.0,
                  curve: Curves.easeOutCubic,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Text(widget.label,
                        style: TextStyle(
                            color: widget.color ?? Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5)),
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
