// lib/screens/account_screen.dart
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/auth_controller.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/backup_service.dart';
import '../utils/image_helper.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final _nameController = TextEditingController();
  bool _isSaving = false;
  bool _isBackingUp = false;
  bool _initialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _connectedProvidersLabel(User? user, String langCode) {
    if (user == null) return '';
    final hasGoogle = user.providerData.any(
      (p) => p.providerId == 'google.com',
    );
    final hasPassword = user.providerData.any(
      (p) => p.providerId == 'password',
    );

    if (hasGoogle && hasPassword) {
      return switch (langCode) {
        'el' => 'Συνδεδεμένο με Google & Email',
        'fr' => 'Connecté avec Google et E-mail',
        'de' => 'Verbunden mit Google & E-Mail',
        'it' => 'Collegato con Google ed Email',
        'es' => 'Conectado con Google y Correo',
        _ => 'Linked with Google & Email',
      };
    }
    if (hasGoogle) {
      return switch (langCode) {
        'el' => 'Λογαριασμός Google',
        'fr' => 'Compte Google',
        'de' => 'Google-Konto',
        'it' => 'Account Google',
        'es' => 'Cuenta de Google',
        _ => 'Google Account',
      };
    }
    return '';
  }

  Future<void> _pickProfilePhoto(ImageSource source) async {
    final l10n = AppLocalizations.of(context)!;
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 400,
      maxHeight: 400,
      imageQuality: 75,
    );
    if (picked == null) return;

    setState(() => _isSaving = true);
    try {
      final dataUri = await ImageHelper.xFileToBase64DataUri(picked);
      if (dataUri == null) {
        throw Exception('Image file is too large.');
      }

      await ref.read(authServiceProvider).updateProfile(photoDataUri: dataUri);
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
    final hasPassword = ref.read(authServiceProvider).hasPasswordProvider;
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
                  if (hasPassword) ...[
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
                      if (hasPassword && !formKey.currentState!.validate()) {
                        return;
                      }
                      setDialogState(() => isDeleting = true);
                      try {
                        await ref
                            .read(authServiceProvider)
                            .deleteAccount(
                              currentPassword: hasPassword
                                  ? passwordCtrl.text
                                  : null,
                            );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (!mounted) return;
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.accountDeletedSuccess)),
                        );
                      } on GoogleSignInException catch (e) {
                        setDialogState(() => isDeleting = false);
                        if (e.code == GoogleSignInExceptionCode.canceled) {
                          return;
                        }
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.accountDeleteFailed),
                            backgroundColor: Colors.red.shade700,
                          ),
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
    final profileData = ref.watch(userProfileProvider).value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;

    final effectiveDisplayName =
        (profileData?['displayName'] as String?) ?? user?.displayName ?? '';

    if (user != null && !_initialized) {
      _nameController.text = effectiveDisplayName;
      _initialized = true;
    }

    final effectivePhoto =
        (profileData?['photoData'] as String?) ?? user?.photoURL;
    final avatarProvider = ImageHelper.getImageProvider(effectivePhoto);
    final hasPhoto = avatarProvider != null;
    final hasPasswordProvider =
        user?.providerData.any((p) => p.providerId == 'password') ?? false;
    final providerBadgeLabel = _connectedProvidersLabel(user, langCode);

    final profileCard = _buildProfileCard(
      context,
      user: user,
      isDark: isDark,
      l10n: l10n,
      avatarProvider: avatarProvider,
      hasPhoto: hasPhoto,
      avatarRadius: isDesktop ? 56 : 48,
      providerBadgeLabel: providerBadgeLabel,
    );

    final personalInfoCard = _buildPersonalInfoCard(
      context,
      user: user,
      isDark: isDark,
      l10n: l10n,
    );

    final backupCard = _buildBackupCard(
      context,
      isDark: isDark,
      langCode: langCode,
    );

    final securityCard = _buildSecurityCard(
      context,
      isDark: isDark,
      l10n: l10n,
      showChangePassword: hasPasswordProvider,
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
                      // Δεξιά στήλη: Προσωπικά Στοιχεία, Αντίγραφα Ασφαλείας & Ασφάλεια
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            personalInfoCard,
                            const SizedBox(height: 20),
                            backupCard,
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
                      backupCard,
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
    required ImageProvider? avatarProvider,
    required bool hasPhoto,
    required double avatarRadius,
    required String providerBadgeLabel,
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
                  backgroundImage: avatarProvider,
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
            if (providerBadgeLabel.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 14,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      providerBadgeLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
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

  Widget _buildBackupCard(
    BuildContext context, {
    required bool isDark,
    required String langCode,
  }) {
    final title = switch (langCode) {
      'el' => 'Αντίγραφα ασφαλείας δεδομένων',
      'fr' => 'Sauvegarde des données',
      'de' => 'Datensicherung',
      'it' => 'Backup dei dati',
      'es' => 'Copia de seguridad',
      _ => 'Data Backup',
    };

    final exportTitle = switch (langCode) {
      'el' => 'Εξαγωγή δεδομένων (Backup)',
      'fr' => 'Exporter les données',
      'de' => 'Daten exportieren',
      'it' => 'Esporta dati',
      'es' => 'Exportar datos',
      _ => 'Export data (Backup)',
    };

    final exportSubtitle = switch (langCode) {
      'el' => 'Αποθήκευση φυτών και ιστορικού φροντίδας σε αρχείο JSON',
      'fr' => 'Enregistrer vos plantes et soins dans un fichier JSON',
      'de' => 'Pflanzen und Pflegeverlauf als JSON-Datei speichern',
      'it' => 'Salva piante e cronologia cure in un file JSON',
      'es' => 'Guardar plantas e historial en un archivo JSON',
      _ => 'Save plants and care history to a JSON file',
    };

    final importTitle = switch (langCode) {
      'el' => 'Επαναφορά από αρχείο',
      'fr' => 'Restaurer depuis un fichier',
      'de' => 'Aus Datei wiederherstellen',
      'it' => 'Ripristina da file',
      'es' => 'Restaurar desde archivo',
      _ => 'Restore from backup',
    };

    final importSubtitle = switch (langCode) {
      'el' => 'Εισαγωγή δεδομένων από αποθηκευμένο αρχείο .json',
      'fr' => 'Importer des données depuis un fichier .json',
      'de' => 'Daten aus einer gespeicherten .json-Datei importieren',
      'it' => 'Importa dati da un file .json salvato',
      'es' => 'Importar datos desde un archivo .json guardado',
      _ => 'Import data from a saved .json file',
    };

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (_isBackingUp)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
          ListTile(
            enabled: !_isBackingUp,
            leading: Icon(
              Icons.download_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text(exportTitle),
            subtitle: Text(exportSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              setState(() => _isBackingUp = true);
              try {
                await BackupService().exportUserBackup();
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Export error: $e'),
                    backgroundColor: Colors.red.shade700,
                  ),
                );
              } finally {
                if (mounted) setState(() => _isBackingUp = false);
              }
            },
          ),
          const Divider(height: 1),
          ListTile(
            enabled: !_isBackingUp,
            leading: Icon(
              Icons.upload_file_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text(importTitle),
            subtitle: Text(importSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              setState(() => _isBackingUp = true);
              try {
                final count = await BackupService().importUserBackup();
                if (!context.mounted || count == 0) return;
                final msg = switch (langCode) {
                  'el' => 'Επαναφέρθηκαν επιτυχώς $count εγγραφές!',
                  'fr' => '$count éléments restaurés avec succès !',
                  'de' => '$count Einträge erfolgreich wiederhergestellt!',
                  'it' => '$count elementi ripristinati con successo!',
                  'es' => '¡Se restauraron $count elementos con éxito!',
                  _ => 'Successfully restored $count items!',
                };
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(msg)),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Restore error: $e'),
                    backgroundColor: Colors.red.shade700,
                  ),
                );
              } finally {
                if (mounted) setState(() => _isBackingUp = false);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityCard(
    BuildContext context, {
    required bool isDark,
    required AppLocalizations l10n,
    required bool showChangePassword,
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
          if (showChangePassword) ...[
            ListTile(
              leading: const Icon(Icons.password_outlined),
              title: Text(l10n.accountChangePasswordTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showChangePasswordDialog,
            ),
            const Divider(height: 1),
          ],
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
