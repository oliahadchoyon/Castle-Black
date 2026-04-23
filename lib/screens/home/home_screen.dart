import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:castle_black/core/theme.dart';
import 'package:castle_black/core/app_state.dart';
import 'package:castle_black/core/auth_service.dart';
import 'package:castle_black/widgets/common/brand.dart';
import 'package:castle_black/widgets/common/buttons.dart';
import 'package:castle_black/models/password_entry.dart';
import 'package:castle_black/models/user_profile.dart';
import 'package:castle_black/models/activity_log.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 32),
            _buildHealthCard(),
            const SizedBox(height: 32),
            const SectionHead(title: 'Your Pillars'),
            const SizedBox(height: 16),
            _buildPillarGrid(),
            const SizedBox(height: 32),
            const SectionHead(title: 'Recent Activity'),
            const SizedBox(height: 16),
            _buildActivityList(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return StreamBuilder<UserProfile>(
      stream: AppState.userProfile,
      builder: (context, snapshot) {
        final profile = snapshot.data;
        final name = profile?.name.isNotEmpty == true ? profile!.name.toUpperCase() : 'AGENT';
        
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    // Quick jump to settings/profile could be nice, 
                    // but for now just aesthetic
                  },
                  child: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: CB.cyan.withValues(alpha: 0.5), width: 1.5),
                      image: (profile?.profilePicBase64 != null && profile!.profilePicBase64!.isNotEmpty)
                        ? DecorationImage(
                            image: MemoryImage(base64Decode(profile.profilePicBase64!)), 
                            fit: BoxFit.cover
                          )
                        : null,
                    ),
                    child: (profile?.profilePicBase64 == null || profile!.profilePicBase64!.isEmpty) 
                      ? Icon(Icons.person_outline_rounded, color: CB.textMuted, size: 20) 
                      : null,
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('WELCOME BACK', style: TextStyle(color: CB.textMuted, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
                    Text(name, style: TextStyle(color: CB.textPrimary, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  ],
                ),
              ],
            ),
            CBIconBtn(icon: Icons.logout_rounded, onTap: () => AuthService.signOut()),
          ],
        );
      }
    );
  }

  Widget _buildHealthCard() {
    return StreamBuilder<List<PasswordEntry>>(
      stream: AppState.passwordsList,
      builder: (context, snapshot) {
        final score = AppState.calculateSecurityScore(snapshot.data ?? []);
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: CB.heroGrad,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: CB.border),
            boxShadow: [
              BoxShadow(color: (score > 60 ? CB.neonGreen : CB.danger).withValues(alpha: 0.05), blurRadius: 40, spreadRadius: -10)
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SYSTEM HEALTH', style: TextStyle(color: CB.textMuted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    const SizedBox(height: 12),
                    Text('${score.toInt()}%', 
                      style: TextStyle(
                        color: score > 70 ? CB.neonGreen : (score > 40 ? CB.warning : CB.danger), 
                        fontSize: 48, 
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2,
                      )),
                    const SizedBox(height: 4),
                    Text(score > 70 ? 'Your fortress is strong' : 'Security improvements needed', 
                      style: TextStyle(color: CB.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              Icon(Icons.shield_rounded, size: 64, color: (score > 70 ? CB.neonGreen : CB.warning).withValues(alpha: 0.2)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPillarGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        _PillarTile('Passwords', Icons.lock_rounded, AppState.passwordsList.map((l) => l.length)),
        _PillarTile('Credit Cards', Icons.credit_card_rounded, AppState.cardsList.map((l) => l.length)),
        _PillarTile('Identities', Icons.badge_rounded, AppState.identitiesList.map((l) => l.length)),
        _PillarTile('Security Logs', Icons.history_rounded, AppState.auditLogs.map((l) => l.length)),
      ],
    );
  }

  Widget _buildActivityList() {
    return StreamBuilder<List<ActivityLog>>(
      stream: AppState.auditLogs,
      builder: (context, snapshot) {
        final logs = (snapshot.data ?? [])..sort((a, b) => b.timestamp.compareTo(a.timestamp));
        if (logs.isEmpty) {
          return Center(child: Padding(padding: const EdgeInsets.all(32), child: Text('No activity recorded', style: TextStyle(color: CB.textMuted, fontSize: 12))));
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: logs.length.clamp(0, 5),
          itemBuilder: (context, i) {
            final log = logs[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(color: CB.steelMid, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(log.action, style: TextStyle(color: CB.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                        Text(log.details, style: TextStyle(color: CB.textMuted, fontSize: 11)),
                      ],
                    ),
                  ),
                  Text('${log.timestamp.hour}:${log.timestamp.minute.toString().padLeft(2, '0')}', 
                    style: TextStyle(color: CB.textMuted, fontSize: 11)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _PillarTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Stream<int> countStream;
  const _PillarTile(this.title, this.icon, this.countStream);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CB.surface, 
        borderRadius: BorderRadius.circular(20), 
        border: Border.all(color: CB.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: CB.cyan, size: 20),
          const Spacer(),
          Text(title, style: TextStyle(color: CB.textMuted, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
          StreamBuilder<int>(
            stream: countStream,
            builder: (context, snap) => Text('${snap.data ?? 0}', style: TextStyle(color: CB.textPrimary, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -1)),
          ),
        ],
      ),
    );
  }
}
