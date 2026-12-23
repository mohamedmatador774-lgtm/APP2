import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/hospitals_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/blood_type_chip.dart';
import '../../widgets/primary_button.dart';

class LoginRegisterScreen extends StatefulWidget {
  final String initialTab;

  const LoginRegisterScreen({
    super.key,
    this.initialTab = 'register',
  });

  @override
  State<LoginRegisterScreen> createState() => _LoginRegisterScreenState();
}

class _LoginRegisterScreenState extends State<LoginRegisterScreen> {
  late int _selectedTab;

  final _registerFormKey = GlobalKey<FormState>();
  final _loginFormKey = GlobalKey<FormState>();

  // Registration controllers
  final _fullNameController = TextEditingController();
  final _registerPhoneController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _lastDonationController = TextEditingController();
  final _staffLicenseController = TextEditingController();

  // Login controllers
  final _loginPhoneController = TextEditingController();
  final _loginPasswordController = TextEditingController();

  bool _isStaffRegistration = false;
  String? _selectedCity;
  String? _selectedBloodType;
  String? _selectedStaffTitle;
  String? _selectedStaffHospital;
  String _staffDocumentBase64 = '';
  Uint8List? _staffDocumentBytes;
  DateTime? _pickedLastDonationDate;

  static const List<String> _staffTitleOptions = [
    'طبيب طوارئ',
    'مسؤول بنك دم',
    'طبيب مقيم / نائب',
    'أخصائي / استشاري',
    'رئيس قسم',
  ];

  bool _neverDonated = false;
  bool _healthPledgeAccepted = false;
  bool _hideRegisterPassword = true;
  bool _hideLoginPassword = true;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab == 'login' ? 0 : 1;
  }

  @override
  void didUpdateWidget(covariant LoginRegisterScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _selectedTab = widget.initialTab == 'login' ? 0 : 1;
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _registerPhoneController.dispose();
    _registerPasswordController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _lastDonationController.dispose();
    _staffLicenseController.dispose();
    _loginPhoneController.dispose();
    _loginPasswordController.dispose();
    super.dispose();
  }

  // ===================================================================
  // Helpers
  // ===================================================================

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _pickDonationDate() async {
    final now = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _pickedLastDonationDate ?? now,
      firstDate: DateTime(1990),
      lastDate: now,
      helpText: 'اختر تاريخ آخر تبرع',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );

    if (pickedDate != null && mounted) {
      setState(() {
        _pickedLastDonationDate = pickedDate;
        _lastDonationController.text = _formatDate(pickedDate);
      });
    }
  }

  Future<void> _pickStaffDocument(FormFieldState<String> field) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('التقاط صورة بالكاميرا'),
                subtitle: const Text('صوّر كارنيه نقابة الأطباء أو خطاب التكليف'),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('اختيار من معرض الصور'),
                subtitle: const Text('اختر صورة واضحة لإثبات الصفة الطبية'),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );

    if (source == null || !mounted) return;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 900,
        imageQuality: 65,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      final encoded = base64Encode(bytes);
      setState(() {
        _staffDocumentBytes = bytes;
        _staffDocumentBase64 = encoded;
      });
      field.didChange(encoded);
    } catch (_) {
      if (mounted) {
        _showMessage(
          'تعذر قراءة الصورة، يرجى المحاولة بصورة أخرى',
          isError: true,
        );
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    final colorScheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? colorScheme.error : AppColors.success,
        ),
      );
  }

  // ===================================================================
  // Validators
  // ===================================================================

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال رقم الهاتف';
    }
    if (!RegExp(r'^01[0-9]{9}$').hasMatch(value.trim())) {
      return 'رقم الهاتف يجب أن يبدأ بـ 01 ويتكون من 11 رقم';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }
    if (value.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }
    return null;
  }

  String? _validateLastDonation(String? value) {
    if (_neverDonated) return null;
    if (value == null || value.trim().isEmpty) {
      return 'اختر تاريخ آخر تبرع أو علّم "لم أقم بالتبرع من قبل"';
    }
    return null;
  }

  // ===================================================================
  // Submit
  // ===================================================================

  Future<void> _submitRegister() async {
    if (!_registerFormKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider?>();
    if (authProvider == null) return;

    final notificationsProvider = context.read<NotificationsProvider?>();
    await authProvider.markOnboardingSeen();

    final success = await authProvider.register(
      name: _fullNameController.text.trim(),
      phone: _registerPhoneController.text.trim(),
      password: _registerPasswordController.text,
      bloodType: _selectedBloodType!,
      city: _selectedCity!,
      area: _selectedCity!,
      age: int.parse(_ageController.text.trim()),
      weightKg: double.parse(_weightController.text.trim()),
      lastDonationDate: _neverDonated ? null : _pickedLastDonationDate,
      isStaffRequest: _isStaffRegistration,
      staffTitle: _selectedStaffTitle ?? '',
      staffLicense: _staffLicenseController.text.trim(),
      staffHospital: _selectedStaffHospital ?? '',
      staffDocument: _staffDocumentBase64,
    );

    if (!mounted) return;

    if (!success) {
      _showMessage(
        authProvider.errorMessage ?? 'تعذر إنشاء الحساب، حاول مرة أخرى',
        isError: true,
      );
      return;
    }

    final user = authProvider.currentUser;
    if (user != null) {
      await notificationsProvider?.loadForUser(user.id);
    }
    if (!mounted) return;

    _showMessage(
      _isStaffRegistration
          ? 'تم تسجيل حسابك وإرسال إثبات الصفة الطبية لمراجعة الإدارة المركزية!'
          : 'تم تسجيل حسابك بنجاح!',
    );
    context.go('/home');
  }

  Future<void> _submitLogin() async {
    if (!_loginFormKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider?>();
    if (authProvider == null) return;

    final notificationsProvider = context.read<NotificationsProvider?>();
    await authProvider.markOnboardingSeen();

    final success = await authProvider.login(
      phone: _loginPhoneController.text.trim(),
      password: _loginPasswordController.text,
    );

    if (!mounted) return;

    if (!success) {
      _showMessage(
        authProvider.errorMessage ?? 'رقم الهاتف أو كلمة المرور غير صحيحة',
        isError: true,
      );
      return;
    }

    final user = authProvider.currentUser;
    if (user != null) {
      await notificationsProvider?.loadForUser(user.id);
    }
    if (!mounted) return;

    _showMessage('تم تسجيل الدخول بنجاح!');
    context.go(authProvider.isAdmin ? '/admin' : '/home');
  }

  void _onStaffLoginPressed() {
    final authProvider = context.read<AuthProvider?>();
    if (authProvider != null && authProvider.isAdmin) {
      context.push('/admin');
      return;
    }
    setState(() => _selectedTab = 0);
    _showMessage('سجّل الدخول بحساب الإدارة المعتمد للوصول إلى لوحة التحكم');
  }

  // ===================================================================
  // Build
  // ===================================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSubmitting = context.watch<AuthProvider?>()?.isSubmitting ?? false;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/welcome');
            }
          },
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              height: 30,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.colorScheme.primary.withAlpha(50),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  'assets/images/logo_mark.jpg',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                AppConstants.appNameArabic,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'منظومة بنوك الدم التفاعلية بأسوان',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _selectedTab == 1
                  ? 'انضم إلى شبكة منقذي الحياة في أسوان'
                  : 'تسجيل الدخول لحسابك',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedTab == 1
                  ? 'سجل بياناتك للمشاركة في التبرع بالدم ومساعدة المرضى.'
                  : 'أدخل رقم الهاتف وكلمة المرور للمتابعة.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            _buildTabs(theme),
            const SizedBox(height: 20),
            if (_selectedTab == 1)
              _buildRegisterForm(theme, isSubmitting)
            else
              _buildLoginForm(theme, isSubmitting),
            const SizedBox(height: 24),
            Center(
              child: Column(
                children: [
                  Text(
                    'هل أنت ممثل مستشفى أو بنك دم حكومي؟',
                    style: theme.textTheme.bodyMedium,
                  ),
                  TextButton.icon(
                    onPressed: isSubmitting ? null : _onStaffLoginPressed,
                    icon: Icon(
                      Icons.verified_user_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    label: Text(
                      'تسجيل الدخول الطبي المعتمد',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================================================================
  // Tabs
  // ===================================================================

  Widget _buildTabs(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildTabButton(
            title: 'تسجيل الدخول',
            tabIndex: 0,
            theme: theme,
          ),
          _buildTabButton(
            title: 'إنشاء حساب جديد',
            tabIndex: 1,
            theme: theme,
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String title,
    required int tabIndex,
    required ThemeData theme,
  }) {
    final selected = _selectedTab == tabIndex;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = tabIndex),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? theme.colorScheme.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.textTheme.bodyMedium?.color,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  // ===================================================================
  // Register
  // ===================================================================

  Widget _egyptPrefix() {
    return const Padding(
      padding: EdgeInsetsDirectional.only(start: 12, end: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🇪🇬'),
          SizedBox(width: 4),
          Text('+20', textDirection: TextDirection.ltr),
        ],
      ),
    );
  }

  Widget _buildRegisterForm(ThemeData theme, bool isSubmitting) {
    final hospitalsProvider = context.watch<HospitalsProvider?>();
    final hospitalNames = hospitalsProvider != null &&
            hospitalsProvider.hospitals.isNotEmpty
        ? hospitalsProvider.hospitals.map((h) => h.name).toList()
        : AppConstants.hospitalList;

    return Form(
      key: _registerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Account Type Switcher: Donor/Requester vs Medical Staff (Doctor)
          Text(
            'نوع الحساب *',
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildAccountRoleOption(
                  theme: theme,
                  icon: Icons.favorite_outline_rounded,
                  title: 'متبرع / طالب دم',
                  selected: !_isStaffRegistration,
                  onTap: () => setState(() => _isStaffRegistration = false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildAccountRoleOption(
                  theme: theme,
                  icon: Icons.medical_information_outlined,
                  title: 'طبيب / كادر طبي',
                  selected: _isStaffRegistration,
                  onTap: () => setState(() => _isStaffRegistration = true),
                ),
              ),
            ],
          ),
          if (_isStaffRegistration) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withAlpha(110),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.primary.withAlpha(90),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'يجب إرفاق رقم القيد وصورة كارنيه نقابة الأطباء أو خطاب التكليف؛ ستراجع الإدارة الطلب لتفعيل شارة الكادر الطبي الموثق والنشر الفوري لبلاغات المستشفى.',
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),

          // Full name
          AppTextField(
            label: 'الاسم الرباعي بالكامل *',
            hint: 'مثال: أحمد محمود علي الأسواني',
            controller: _fullNameController,
            prefixIcon: const Icon(Icons.person_outline),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'يرجى إدخال الاسم بالكامل';
              }
              final words = value.trim().split(RegExp(r'\s+'));
              if (words.length < 4) {
                return 'يجب إدخال الاسم رباعياً (4 كلمات على الأقل)';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Phone (+20)
          AppTextField(
            label: 'رقم الهاتف المحمول *',
            hint: '01012345678',
            controller: _registerPhoneController,
            keyboardType: TextInputType.phone,
            prefixIcon: _egyptPrefix(),
            validator: _validatePhone,
          ),

          const SizedBox(height: 16),

          // Password
          AppTextField(
            label: 'كلمة المرور *',
            hint: '6 أحرف على الأقل',
            controller: _registerPasswordController,
            obscureText: _hideRegisterPassword,
            prefixIcon: const Icon(Icons.lock_outline_rounded),
            suffixIcon: IconButton(
              icon: Icon(
                _hideRegisterPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
              onPressed: () {
                setState(
                  () => _hideRegisterPassword = !_hideRegisterPassword,
                );
              },
            ),
            validator: _validatePassword,
          ),

          const SizedBox(height: 16),

          if (_isStaffRegistration) ...[
            _buildMedicalStaffFields(theme, hospitalNames),
            const SizedBox(height: 16),
          ],

          // City
          Text(
            'المركز / المدينة بمحافظة أسوان *',
            style: theme.textTheme.labelLarge,
          ),

          const SizedBox(height: 8),

          FormField<String>(
            initialValue: _selectedCity,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'يرجى اختيار المدينة';
              }
              return null;
            },
            builder: (field) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: field.value,
                    isExpanded: true,
                    hint: const Text('اختر المركز / المدينة'),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    items: AppConstants.aswanCities.map((city) {
                      return DropdownMenuItem(
                        value: city,
                        child: Text(city),
                      );
                    }).toList(),
                    onChanged: (value) {
                      field.didChange(value);
                      _selectedCity = value;
                    },
                  ),
                  if (field.hasError)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 6,
                        start: 12,
                      ),
                      child: Text(
                        field.errorText!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          const SizedBox(height: 18),

          // Blood type
          Text(
            'فصيلة الدم *',
            style: theme.textTheme.labelLarge,
          ),

          const SizedBox(height: 10),

          FormField<String>(
            initialValue: _selectedBloodType,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'يرجى اختيار فصيلة الدم';
              }
              return null;
            },
            builder: (field) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 10,
                    children: AppConstants.bloodTypes.map((type) {
                      return BloodTypeChip(
                        bloodType: type,
                        isSelected: field.value == type,
                        onTap: () {
                          field.didChange(type);
                          _selectedBloodType = type;
                        },
                      );
                    }).toList(),
                  ),
                  if (field.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        field.errorText!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          const SizedBox(height: 18),

          // Age and weight
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  label: 'العمر (سنة) *',
                  hint: '26',
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'مطلوب';
                    }
                    final age = int.tryParse(value.trim());
                    if (age == null || age < 18 || age > 60) {
                      return 'العمر من 18 إلى 60';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppTextField(
                  label: 'الوزن (كجم) *',
                  hint: '72',
                  controller: _weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'مطلوب';
                    }
                    final weight = double.tryParse(value.trim());
                    if (weight == null || weight < 50) {
                      return 'الوزن يجب أن يكون 50 أو أكثر';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Last donation date
          Opacity(
            opacity: _neverDonated ? 0.5 : 1,
            child: IgnorePointer(
              ignoring: _neverDonated,
              child: AppTextField(
                label: 'تاريخ آخر تبرع بالدم',
                hint: 'اختر التاريخ',
                controller: _lastDonationController,
                readOnly: true,
                onTap: _pickDonationDate,
                prefixIcon: const Icon(Icons.calendar_month_rounded),
                suffixIcon: const Icon(Icons.date_range_rounded),
                validator: _validateLastDonation,
              ),
            ),
          ),

          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _neverDonated,
            activeColor: theme.colorScheme.primary,
            title: Text(
              'لم أقم بالتبرع بالدم من قبل',
              style: theme.textTheme.bodySmall,
            ),
            onChanged: (value) {
              setState(() {
                _neverDonated = value ?? false;
                if (_neverDonated) {
                  _lastDonationController.clear();
                  _pickedLastDonationDate = null;
                }
              });
            },
          ),

          const SizedBox(height: 12),

          // Health declaration
          FormField<bool>(
            initialValue: _healthPledgeAccepted,
            validator: (_) => _healthPledgeAccepted
                ? null
                : 'يرجى الموافقة على الإقرار الصحي للمتابعة',
            builder: (field) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: field.hasError
                            ? theme.colorScheme.error
                            : theme.colorScheme.outline,
                      ),
                    ),
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _healthPledgeAccepted,
                      activeColor: theme.colorScheme.primary,
                      title: Text(
                        'أقر بأهليتي الصحية للتبرع بالدم، وأوافق على التواصل معي عند الحاجة لفصيلتي.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          height: 1.5,
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _healthPledgeAccepted = value ?? false;
                        });
                        field.didChange(value);
                      },
                    ),
                  ),
                  if (field.hasError)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 6,
                        start: 12,
                      ),
                      child: Text(
                        field.errorText!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          const SizedBox(height: 22),

          PrimaryButton(
            text: _isStaffRegistration
                ? 'إرسال طلب الاعتماد الطبي والتسجيل'
                : 'تأكيد التسجيل والانضمام للشبكة',
            icon: _isStaffRegistration
                ? Icons.verified_user_rounded
                : Icons.favorite_rounded,
            isLoading: isSubmitting,
            onPressed: _submitRegister,
          ),
        ],
      ),
    );
  }

  Widget _buildAccountRoleOption({
    required ThemeData theme,
    required IconData icon,
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primaryContainer.withAlpha(140)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outline,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected
                  ? theme.colorScheme.primary
                  : theme.textTheme.bodyMedium?.color,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 12,
                  color: selected ? theme.colorScheme.primary : null,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicalStaffFields(
    ThemeData theme,
    List<String> hospitalNames,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withAlpha(130),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.badge_outlined,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'بيانات الاعتماد الطبي',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text('المسمى الوظيفي *', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedStaffTitle,
            isExpanded: true,
            hint: const Text('اختر الصفة الطبية'),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
            items: _staffTitleOptions
                .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                .toList(),
            validator: (value) => (value == null || value.isEmpty)
                ? 'يرجى اختيار المسمى الوظيفي'
                : null,
            onChanged: (value) => setState(() => _selectedStaffTitle = value),
          ),
          const SizedBox(height: 14),
          Text('المستشفى / المركز الطبي *', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedStaffHospital,
            isExpanded: true,
            hint: const Text('اختر المستشفى التابع لها'),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
            items: hospitalNames
                .map(
                  (h) => DropdownMenuItem(
                    value: h,
                    child: Text(h, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            validator: (value) => (value == null || value.isEmpty)
                ? 'يرجى اختيار المستشفى التابع لها'
                : null,
            onChanged: (value) =>
                setState(() => _selectedStaffHospital = value),
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'رقم قيد النقابة / الترخيص المهني *',
            hint: 'مثال: نقابة الأطباء #84102',
            controller: _staffLicenseController,
            prefixIcon: const Icon(Icons.numbers_rounded),
            validator: (value) {
              if (!_isStaffRegistration) return null;
              if (value == null || value.trim().length < 4) {
                return 'يرجى إدخال رقم قيد النقابة أو الترخيص بشكل صحيح';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          Text(
            'صورة كارنيه النقابة أو خطاب التكليف *',
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          FormField<String>(
            initialValue: _staffDocumentBase64,
            validator: (value) {
              if (!_isStaffRegistration) return null;
              if (value == null || value.isEmpty) {
                return 'يرجى إرفاق صورة كارنيه النقابة أو إثبات المهنة';
              }
              return null;
            },
            builder: (field) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => _pickStaffDocument(field),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: field.hasError
                              ? theme.colorScheme.error
                              : (_staffDocumentBytes != null
                                  ? AppColors.success
                                  : theme.colorScheme.outline),
                          width: _staffDocumentBytes != null ? 1.5 : 1,
                        ),
                      ),
                      child: _staffDocumentBytes != null
                          ? Column(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.memory(
                                    _staffDocumentBytes!,
                                    height: 140,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(
                                          Icons.check_circle_rounded,
                                          size: 16,
                                          color: AppColors.success,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'تم إرفاق إثبات الصفة الطبية',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.success,
                                          ),
                                        ),
                                      ],
                                    ),
                                    TextButton.icon(
                                      onPressed: () =>
                                          _pickStaffDocument(field),
                                      icon: const Icon(
                                        Icons.refresh_rounded,
                                        size: 16,
                                      ),
                                      label: const Text('تغيير'),
                                    ),
                                  ],
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                Icon(
                                  Icons.upload_file_rounded,
                                  size: 34,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'اضغط لرفع صورة كارنيه النقابة أو خطاب التكليف',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.labelLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'كاميرا أو معرض الصور (تُراجع سرياً من الإدارة فقط)',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                    ),
                  ),
                  if (field.hasError)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 6,
                        start: 12,
                      ),
                      child: Text(
                        field.errorText!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ===================================================================
  // Login
  // ===================================================================

  Future<void> _openForgotPasswordSheet() async {
    final authProvider = context.read<AuthProvider?>();
    if (authProvider == null) return;

    final phoneCtrl = TextEditingController(
      text: _loginPhoneController.text.trim(),
    );
    final otpCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    final phoneFormKey = GlobalKey<FormState>();
    final resetFormKey = GlobalKey<FormState>();

    int step = 0; // 0: phone lookup, 1: OTP + new password
    bool loading = false;
    bool hideNewPass = true;
    String generatedOtp = '';
    String accountName = '';
    String? modalError;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final isDark = theme.brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.outline,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.lock_reset_rounded,
                              color: theme.colorScheme.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'استعادة كلمة المرور',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  step == 0
                                      ? 'أدخل رقم الهاتف المسجل لإرسال رمز التحقق'
                                      : 'أدخل رمز التحقق وكلمة المرور الجديدة',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (modalError != null) ...[
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.error.withAlpha(24),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: theme.colorScheme.error.withAlpha(110),
                            ),
                          ),
                          child: Text(
                            modalError!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (step == 0)
                        Form(
                          key: phoneFormKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppTextField(
                                label: 'رقم الهاتف المحمول *',
                                hint: '01012345678',
                                controller: phoneCtrl,
                                keyboardType: TextInputType.phone,
                                prefixIcon: _egyptPrefix(),
                                validator: _validatePhone,
                              ),
                              const SizedBox(height: 16),
                              PrimaryButton(
                                text: 'إرسال رمز التحقق (OTP)',
                                icon: Icons.sms_outlined,
                                isLoading: loading,
                                onPressed: () async {
                                  if (!phoneFormKey.currentState!.validate()) {
                                    return;
                                  }
                                  setModalState(() {
                                    loading = true;
                                    modalError = null;
                                  });
                                  final found =
                                      await authProvider.findAccountByPhone(
                                    phoneCtrl.text.trim(),
                                  );
                                  if (!ctx.mounted) return;
                                  if (found == null) {
                                    setModalState(() {
                                      loading = false;
                                      modalError = authProvider.errorMessage ??
                                          'رقم الهاتف غير مسجل في النظام';
                                    });
                                    return;
                                  }
                                  final code = (100000 + Random().nextInt(900000))
                                      .toString();
                                  setModalState(() {
                                    loading = false;
                                    generatedOtp = code;
                                    accountName = found.name;
                                    step = 1;
                                  });
                                },
                              ),
                            ],
                          ),
                        )
                      else
                        Form(
                          key: resetFormKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.successContainer,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.success.withAlpha(110),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.mark_chat_read_outlined,
                                      color: AppColors.success,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'حساب: $accountName',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color:
                                                  AppColors.onSuccessContainer,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'رسالة تحقق (SMS) إلى ${phoneCtrl.text.trim()} — الكود: $generatedOtp',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.success,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                label: 'رمز التحقق (6 أرقام) *',
                                hint: generatedOtp,
                                controller: otpCtrl,
                                keyboardType: TextInputType.number,
                                prefixIcon:
                                    const Icon(Icons.pin_outlined),
                                validator: (v) {
                                  if (v == null || v.trim() != generatedOtp) {
                                    return 'رمز التحقق غير مطابق للكود المرسل';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                label: 'كلمة المرور الجديدة *',
                                hint: '6 أحرف على الأقل',
                                controller: newPassCtrl,
                                obscureText: hideNewPass,
                                prefixIcon:
                                    const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    hideNewPass
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                  onPressed: () => setModalState(
                                    () => hideNewPass = !hideNewPass,
                                  ),
                                ),
                                validator: _validatePassword,
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                label: 'تأكيد كلمة المرور الجديدة *',
                                hint: 'أعد كتابة كلمة المرور',
                                controller: confirmPassCtrl,
                                obscureText: hideNewPass,
                                prefixIcon:
                                    const Icon(Icons.lock_reset_rounded),
                                validator: (v) {
                                  if (v != newPassCtrl.text) {
                                    return 'كلمتا المرور غير متطابقتين';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              PrimaryButton(
                                text: 'حفظ كلمة المرور الجديدة',
                                icon: Icons.check_circle_outline_rounded,
                                isLoading: loading,
                                onPressed: () async {
                                  if (!resetFormKey.currentState!.validate()) {
                                    return;
                                  }
                                  setModalState(() {
                                    loading = true;
                                    modalError = null;
                                  });
                                  final ok = await authProvider.resetPassword(
                                    phone: phoneCtrl.text.trim(),
                                    newPassword: newPassCtrl.text,
                                  );
                                  if (!sheetContext.mounted) return;
                                  if (!ok) {
                                    setModalState(() {
                                      loading = false;
                                      modalError = authProvider.errorMessage ??
                                          'تعذر تغيير كلمة المرور';
                                    });
                                    return;
                                  }
                                  Navigator.pop(sheetContext);
                                  if (!mounted) return;
                                  _loginPhoneController.text =
                                      phoneCtrl.text.trim();
                                  _loginPasswordController.clear();
                                  _showMessage(
                                    'تم تغيير كلمة المرور بنجاح! يمكنك تسجيل الدخول الآن.',
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    phoneCtrl.dispose();
    otpCtrl.dispose();
    newPassCtrl.dispose();
    confirmPassCtrl.dispose();
  }

  Widget _buildLoginForm(ThemeData theme, bool isSubmitting) {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            label: 'رقم الهاتف المحمول *',
            hint: '01012345678',
            controller: _loginPhoneController,
            keyboardType: TextInputType.phone,
            prefixIcon: _egyptPrefix(),
            validator: _validatePhone,
          ),

          const SizedBox(height: 16),

          AppTextField(
            label: 'كلمة المرور *',
            hint: '••••••••',
            controller: _loginPasswordController,
            obscureText: _hideLoginPassword,
            prefixIcon: const Icon(Icons.lock_outline_rounded),
            suffixIcon: IconButton(
              icon: Icon(
                _hideLoginPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
              onPressed: () {
                setState(() => _hideLoginPassword = !_hideLoginPassword);
              },
            ),
            validator: _validatePassword,
          ),

          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: isSubmitting ? null : _openForgotPasswordSheet,
              child: const Text('نسيت كلمة المرور؟'),
            ),
          ),

          const SizedBox(height: 12),

          PrimaryButton(
            text: 'تسجيل الدخول',
            icon: Icons.login_rounded,
            isLoading: isSubmitting,
            onPressed: _submitLogin,
          ),

          const SizedBox(height: 10),

          Center(
            child: TextButton(
              onPressed: isSubmitting
                  ? null
                  : () {
                      context.read<AuthProvider?>()?.markOnboardingSeen();
                      context.go('/home');
                    },
              child: const Text('التصفح كزائر للطوارئ'),
            ),
          ),
        ],
      ),
    );
  }
}
