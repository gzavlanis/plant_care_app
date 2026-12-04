// lib/screens/account_screen.dart
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../controllers/auth_controller.dart';
import '../l10n/generated/app_localizations.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final _nameController = TextEditingController();
  bool _isSaving = false;
  bool _initialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickProfilePhoto(ImageSource source) async {
    if (kIsWeb) return;
    final l10n = AppLocalizations.of(context)!;
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() => _isSaving = true);
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final uid = ref.read(authServiceProvider).currentUser?.uid ?? 'user';
      final ext = p.extension(picked.path).isNotEmpty
          ? p.extension(picked.path)
          : '.jpg';
      final destPath = p.join(
        appDir.path,
        'avatar_${uid}_${DateTime.now().millisecondsSinceEpoch}$ext',
      );
      await File(picked.path).copy(destPath);

      await ref.read(authServiceProvider).updateProfile(photoUrl: destPath);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.accountPhotoUpdated)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.accountPhotoError(e.toString())),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showPhotoOptions(bool hasPhoto) {
    final l10n = AppLocalizations.of(context)!;
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;

    // Σε desktop, αν δεν υπάρχει φωτογραφία, άνοιξε απευθείας τον file picker
    if (isDesktop && !hasPhoto) {
      _pickProfilePhoto(ImageSource.gallery);
      return;
    }

    if (isDesktop) {
      showDialog(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text(l10n.accountTitle),
          children: [
            SimpleDialogOption(
              onPressed: () {
                Navigator.of(ctx).pop();
                _pickProfilePhoto(ImageSource.gallery);
              },
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(l10n.accountChooseGallery),
              ),
            ),
            SimpleDialogOption(
              onPressed: () async {
                Navigator.of(ctx).pop();
                setState(() => _isSaving = true);
                await ref
                    .read(authServiceProvider)
                    .updateProfile(removePhoto: true);
                if (mounted) setState(() => _isSaving = false);
              },
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.delete_outline, color: Colors.red.shade700),
                title: Text(
                  l10n.accountRemovePhoto,
                  style: TextStyle(color: Colors.red.shade700),
                ),
              ),
            ),
          ],
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.accountChooseGallery),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickProfilePhoto(ImageSource.gallery);
              },
            ),
            if (!kIsWeb && (Platform.isAndroid || Platform.isIOS))
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: Text(l10n.accountTakePhoto),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickProfilePhoto(ImageSource.camera);
                },
              ),
            if (hasPhoto)
              ListTile(
                leading: Icon(Icons.delete_outline, color: Colors.red.shade700),
                title: Text(
                  l10n.accountRemovePhoto,
                  style: TextStyle(color: Colors.red.shade700),
                ),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  setState(() => _isSaving = true);
                  await ref
                      .read(authServiceProvider)
                      .updateProfile(removePhoto: true);
                  if (mounted) setState(() => _isSaving = false);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _saveName() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isSaving = true);
    try {
      await ref
          .read(authServiceProvider)
          .updateProfile(displayName: _nameController.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.accountDetailsSaved)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.accountSaveError(e.toString())),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _showChangePasswordDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.accountChangePasswordTitle),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: currentCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.accountCurrentPassword,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.isEmpty)
                      ? l10n.accountRequiredField
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: newCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.accountNewPasswordHint,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.length < 6) ? l10n.accountMinChars : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              try {
                await ref
                    .read(authServiceProvider)
                    .changePassword(
                      currentPassword: currentCtrl.text,
                      newPassword: newCtrl.text,
                    );
                if (!ctx.mounted) return;
                Navigator.of(ctx).pop();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.accountPasswordChanged)),
                );
              } on FirebaseAuthException catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      e.code == 'wrong-password' ||
                              e.code == 'invalid-credential'
                          ? l10n.accountWrongCurrentPassword
                          : (e.message ?? l10n.accountPasswordChangeError),
                    ),
                    backgroundColor: Colors.red.shade700,
                  ),
                );
              }
            },
            child: Text(l10n.accountSave),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteAccountDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final passwordCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isDeleting = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red.shade700),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.accountDeleteTitle)),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.accountDeleteWarning,
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: passwordCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: l10n.accountConfirmPassword,
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.isEmpty)
                        ? l10n.accountEnterPassword
                        : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isDeleting ? null : () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,
              ),
              onPressed: isDeleting
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isDeleting = true);
                      try {
                        await ref
                            .read(authServiceProvider)
                            .deleteAccount(currentPassword: passwordCtrl.text);
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (!mounted) return;
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.accountDeletedSuccess)),
                        );
                      } on FirebaseAuthException catch (e) {
                        setDialogState(() => isDeleting = false);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              e.code == 'wrong-password' ||
                                      e.code == 'invalid-credential'
                                  ? l10n.accountWrongPassword
                                  : (e.message ?? l10n.accountDeleteFailed),
                            ),
                            backgroundColor: Colors.red.shade700,
                          ),
                        );
                      }
                    },
              child: isDeleting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(l10n.accountDeleteConfirmBtn),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;

    if (user != null && !_initialized) {
      _nameController.text = user.displayName ?? '';
      _initialized = true;
    }

    final photoPath = user?.photoURL;
    final hasLocalFile =
        photoPath != null &&
        !photoPath.startsWith('http') &&
        File(photoPath).existsSync();
    final hasNetworkPhoto = photoPath != null && photoPath.startsWith('http');
    final hasPhoto = hasLocalFile || hasNetworkPhoto;

    final profileCard = _buildProfileCard(
      context,
      user: user,
      isDark: isDark,
      l10n: l10n,
      photoPath: photoPath,
      hasLocalFile: hasLocalFile,
      hasNetworkPhoto: hasNetworkPhoto,
      hasPhoto: hasPhoto,
      avatarRadius: isDesktop ? 56 : 48,
    );

    final personalInfoCard = _buildPersonalInfoCard(
      context,
      user: user,
      isDark: isDark,
      l10n: l10n,
    );

    final securityCard = _buildSecurityCard(
      context,
      isDark: isDark,
      l10n: l10n,
    );

    final deleteButton = _buildDeleteButton(l10n);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.accountTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: !isDesktop,
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isDesktop ? 24 : 20),
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Αριστερή στήλη: Προφίλ, Avatar & Διαγραφή Λογαριασμού
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            profileCard,
                            const SizedBox(height: 16),
                            deleteButton,
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      // Δεξιά στήλη: Προσωπικά Στοιχεία & Ασφάλεια
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            personalInfoCard,
                            const SizedBox(height: 20),
                            securityCard,
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      profileCard,
                      const SizedBox(height: 20),
                      personalInfoCard,
                      const SizedBox(height: 20),
                      securityCard,
                      const SizedBox(height: 24),
                      deleteButton,
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context, {
    required User? user,
    required bool isDark,
    required AppLocalizations l10n,
    required String? photoPath,
    required bool hasLocalFile,
    required bool hasNetworkPhoto,
    required bool hasPhoto,
    required double avatarRadius,
  }) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: avatarRadius,
                  backgroundColor: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.15),
                  backgroundImage: hasLocalFile
                      ? FileImage(File(photoPath!))
                      : (hasNetworkPhoto
                            ? NetworkImage(photoPath!) as ImageProvider
                            : null),
                  child: !hasPhoto
                      ? Icon(
                          Icons.person,
                          size: avatarRadius,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                ),
                Material(
                  color: Theme.of(context).colorScheme.primary,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _isSaving ? null : () => _showPhotoOptions(hasPhoto),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.camera_alt,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              (user?.displayName != null &&
                      user!.displayName!.trim().isNotEmpty)
                  ? user.displayName!
                  : l10n.accountDefaultUser,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.cloud_done_outlined,
                  size: 16,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    user?.email ?? '',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoCard(
    BuildContext context, {
    required User? user,
    required bool isDark,
    required AppLocalizations l10n,
  }) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.accountPersonalInfo,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.accountDisplayName,
                prefixIcon: const Icon(Icons.badge_outlined),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: user?.email ?? '',
              readOnly: true,
              enabled: false,
              decoration: InputDecoration(
                labelText: l10n.accountEmailLabel,
                prefixIcon: const Icon(Icons.email_outlined),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _saveName,
                icon: const Icon(Icons.save_outlined),
                label: Text(l10n.accountSaveChanges),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityCard(
    BuildContext context, {
    required bool isDark,
    required AppLocalizations l10n,
  }) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        ),
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.password_outlined),
            title: Text(l10n.accountChangePasswordTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showChangePasswordDialog,
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l10n.accountLogout),
            subtitle: Text(l10n.accountLogoutSubtitle),
            onTap: () async {
              await ref.read(authServiceProvider).signOut();
              if (!context.mounted) return;
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDeleteButton(AppLocalizations l10n) {
    return OutlinedButton.icon(
      onPressed: _showDeleteAccountDialog,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.red.shade700,
        side: BorderSide(color: Colors.red.shade400),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: const Icon(Icons.delete_forever_outlined),
      label: Text(
        l10n.accountDeleteBtn,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}
