import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:castle_black/core/theme.dart';
import 'package:castle_black/core/app_state.dart';
import 'package:castle_black/models/user_profile.dart';
import 'package:castle_black/widgets/common/buttons.dart';

class EditProfileSheet extends StatefulWidget {
  final UserProfile profile;
  const EditProfileSheet({super.key, required this.profile});

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  late TextEditingController _nameController;
  late TextEditingController _professionController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _bioController;
  String? _base64Image;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _professionController = TextEditingController(text: widget.profile.profession);
    _phoneController = TextEditingController(text: widget.profile.phone);
    _addressController = TextEditingController(text: widget.profile.address);
    _bioController = TextEditingController(text: widget.profile.bio);
    _base64Image = widget.profile.profilePicBase64;
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _base64Image = base64Encode(bytes);
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load image: $e'), backgroundColor: CB.danger),
        );
      }
    }
  }

  void _save() async {
    setState(() => _saving = true);
    final updated = widget.profile.copyWith(
      name: _nameController.text,
      profession: _professionController.text,
      phone: _phoneController.text,
      address: _addressController.text,
      bio: _bioController.text,
      profilePicBase64: _base64Image,
    );
    await AppState.updateUserProfile(updated);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CB.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: CB.border, width: 1.5),
      ),
      padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: CB.surface4, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Text('EDIT IDENTITY PIN', style: TextStyle(color: CB.textPrimary, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2)),
            const SizedBox(height: 24),
            
            // Profile Image Picker
            GestureDetector(
              onTap: _pickImage,
              child: Stack(
                children: [
                   Container(
                    width: 100, height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: CB.cyan, width: 2),
                      boxShadow: [BoxShadow(color: CB.cyan.withValues(alpha: 0.2), blurRadius: 15)],
                      image: (_base64Image != null && _base64Image!.isNotEmpty)
                        ? DecorationImage(image: MemoryImage(base64Decode(_base64Image!)), fit: BoxFit.cover)
                        : null,
                    ),
                    child: (_base64Image == null || _base64Image!.isEmpty) ? Icon(Icons.person_outline_rounded, color: CB.textMuted, size: 40) : null,
                  ),
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: CB.cyan, shape: BoxShape.circle),
                      child: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            _buildField('FULL NAME', _nameController, Icons.badge_rounded),
            _buildField('PROFESSION', _professionController, Icons.work_rounded),
            _buildField('PHONE NUMBER', _phoneController, Icons.phone_rounded),
            _buildField('RESIDENTIAL ADDRESS', _addressController, Icons.location_on_rounded),
            _buildField('SECURE BIO', _bioController, Icons.notes_rounded, maxLines: 3),
            
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: CBPrimaryBtn(
                label: _saving ? 'SYNCING...' : 'SAVE ENCRYPTED PROFILE',
                icon: Icons.save_rounded,
                onTap: _saving ? null : _save,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: CB.textMuted, size: 12),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(color: CB.textMuted, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: maxLines,
            style: TextStyle(color: CB.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              filled: true,
              fillColor: CB.surface2,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
