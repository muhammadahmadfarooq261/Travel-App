import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/state/profile_controller.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/user_avatar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const List<Color> _avatarColors = [
    AppColors.primary,
    AppColors.navy,
    Color(0xFF22A06B),
    Color(0xFF7C5CFC),
    Color(0xFF0EA5E9),
    Color(0xFFF5A623),
    Color(0xFFE5484D),
    Color(0xFF6B7280),
  ];

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _original = ProfileController.instance.profile;

  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _location;
  late final TextEditingController _dobText;

  DateTime? _dob;
  String? _avatarPath;
  late Color _avatarColor;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: _original.name.trim());
    _email = TextEditingController(text: _original.email);
    _phone = TextEditingController(text: _original.phone);
    _location = TextEditingController(text: _original.location);
    _dob = _original.dateOfBirth;
    _dobText = TextEditingController(text: _dob == null ? '' : Formatters.date(_dob!));
    _avatarPath = _original.avatarPath;
    _avatarColor = _original.avatarColor;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _location.dispose();
    _dobText.dispose();
    super.dispose();
  }

  bool get _dirty =>
      _name.text.trim() != _original.name.trim() ||
      _email.text.trim() != _original.email ||
      _phone.text.trim() != _original.phone ||
      _location.text.trim() != _original.location ||
      _dob != _original.dateOfBirth ||
      _avatarPath != _original.avatarPath ||
      _avatarColor != _original.avatarColor;

  // ---------- actions ----------

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _pickFromGallery() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (file == null || !mounted) return; // user cancelled
      setState(() => _avatarPath = file.path);
    } catch (_) {
      if (mounted) _toast('Could not open the gallery. Please allow photo access.');
    }
  }

  Future<void> _pickDob() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 25, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime(now.year - 13, now.month, now.day),
      helpText: 'Select date of birth',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dob = DateUtils.dateOnly(picked);
      _dobText.text = Formatters.date(_dob!);
    });
  }

  Future<void> _showPhotoSheet() async {
    FocusScope.of(context).unfocus();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profile photo', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.navy),
                title: const Text('Choose from gallery'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickFromGallery();
                },
              ),
              if (_avatarPath != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                  title: const Text('Remove photo', style: TextStyle(color: AppColors.danger)),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _avatarPath = null);
                  },
                ),
              const Divider(height: 24),
              Text(
                'Avatar color (shown when there is no photo)',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _avatarColors.map((c) {
                  final selected = c == _avatarColor;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _avatarColor = c);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: selected ? Border.all(color: AppColors.navy, width: 3) : null,
                      ),
                      child: selected
                          ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    ProfileController.instance.update(
      _original.copyWith(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        location: _location.text.trim(),
        dateOfBirth: _dob,
        avatarPath: _avatarPath,
        clearAvatar: _avatarPath == null,
        avatarColor: _avatarColor,
      ),
    );

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Profile updated'), behavior: SnackBarBehavior.floating),
    );
  }

  Future<bool> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your changes have not been saved.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep editing')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  // ---------- UI ----------

  InputDecoration _decoration(String hint, IconData icon) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color),
        );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textGrey),
      prefixIcon: Icon(icon, color: AppColors.textGrey, size: 20),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      enabledBorder: border(Colors.transparent),
      focusedBorder: border(AppColors.primary),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger),
    );
  }

  Widget _labeled(String label, Widget field) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
          const SizedBox(height: 8),
          field,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Live preview of the avatar with the values being edited.
    final preview = _original.copyWith(
      name: _name.text,
      avatarPath: _avatarPath,
      clearAvatar: _avatarPath == null,
      avatarColor: _avatarColor,
    );

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (discard && mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.w800)),
          centerTitle: true,
        ),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                // Avatar
                Center(
                  child: GestureDetector(
                    onTap: _showPhotoSheet,
                    child: Stack(
                      children: [
                        UserAvatar(profile: preview, radius: 52),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 17),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: _showPhotoSheet,
                    child: const Text('Change photo'),
                  ),
                ),
                const SizedBox(height: 12),

                _labeled(
                  'Full name',
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: _decoration('Enter your name', Icons.person_outline_rounded),
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      final value = v?.trim() ?? '';
                      if (value.isEmpty) return 'Name is required';
                      if (value.length < 3) return 'Name is too short';
                      return null;
                    },
                  ),
                ),
                _labeled(
                  'Email',
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: _decoration('name@example.com', Icons.mail_outline_rounded),
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      final value = v?.trim() ?? '';
                      if (value.isEmpty) return 'Email is required';
                      final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
                      return ok ? null : 'Enter a valid email';
                    },
                  ),
                ),
                _labeled(
                  'Phone',
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]'))],
                    decoration: _decoration('+92 300 1234567', Icons.phone_outlined),
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      final digits = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                      if (digits.isEmpty) return null; // optional
                      return digits.length >= 7 ? null : 'Enter a valid phone number';
                    },
                  ),
                ),
                _labeled(
                  'Location',
                  TextFormField(
                    controller: _location,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    decoration: _decoration('City, Country', Icons.location_on_outlined),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                _labeled(
                  'Date of birth',
                  TextFormField(
                    controller: _dobText,
                    readOnly: true,
                    onTap: _pickDob,
                    decoration: _decoration('Select date', Icons.cake_outlined),
                  ),
                ),

                const SizedBox(height: 6),
                PrimaryButton(label: 'Save Changes', onPressed: _dirty ? _save : null),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
