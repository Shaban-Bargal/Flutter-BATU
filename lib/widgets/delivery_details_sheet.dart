import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/api_session.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

Future<Map<String, dynamic>?> showDeliveryDetailsSheet(BuildContext context) {
  return showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.brXl),
    builder: (BuildContext context) => const DeliveryDetailsSheet(),
  );
}

class DeliveryDetailsSheet extends StatefulWidget {
  const DeliveryDetailsSheet({super.key});

  @override
  State<DeliveryDetailsSheet> createState() => _DeliveryDetailsSheetState();
}

class _DeliveryDetailsSheetState extends State<DeliveryDetailsSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _street;
  late final TextEditingController _city;
  late final TextEditingController _state;
  late final TextEditingController _zipcode;
  late final TextEditingController _country;

  @override
  void initState() {
    super.initState();
    final List<String> name = (ApiSession.instance.userName ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();

    _firstName = TextEditingController(
      text: name.isEmpty ? '' : name.first,
    );
    _lastName = TextEditingController(
      text: name.length > 1 ? name.sublist(1).join(' ') : '',
    );
    _email = TextEditingController(text: ApiSession.instance.userEmail ?? '');
    _phone = TextEditingController();
    _street = TextEditingController();
    _city = TextEditingController();
    _state = TextEditingController();
    _zipcode = TextEditingController();
    _country = TextEditingController(text: 'Egypt');
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _street.dispose();
    _city.dispose();
    _state.dispose();
    _zipcode.dispose();
    _country.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(context, <String, dynamic>{
      'firstName': _firstName.text.trim(),
      'lastName': _lastName.text.trim(),
      'email': _email.text.trim(),
      'phone': _phone.text.trim(),
      'street': _street.text.trim(),
      'city': _city.text.trim(),
      'state': _state.text.trim(),
      'zipcode': int.tryParse(_zipcode.text.trim()) ?? 0,
      'country': _country.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.outline,
                      borderRadius: AppRadius.brPill,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Delivery details',
                  style: context.type.headlineMedium?.copyWith(
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Where should we send this order?',
                  style: context.type.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    Expanded(child: _field(_firstName, 'First name')),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _field(_lastName, 'Last name')),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _field(
                  _email,
                  'Email',
                  keyboardType: TextInputType.emailAddress,
                  validator: _emailValidator,
                ),
                const SizedBox(height: AppSpacing.sm),
                _field(
                  _phone,
                  'Phone number',
                  keyboardType: TextInputType.phone,
                  validator: _phoneValidator,
                ),
                const SizedBox(height: AppSpacing.sm),
                _field(_street, 'Street and building'),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: <Widget>[
                    Expanded(child: _field(_city, 'City')),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _field(_state, 'Governorate')),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _field(
                        _zipcode,
                        'Postal code',
                        keyboardType: TextInputType.number,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _field(_country, 'Country')),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.brSm,
                      ),
                    ),
                    onPressed: _submit,
                    child: const Text(
                      'Place order',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textInputAction: TextInputAction.next,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.brXs,
          borderSide: BorderSide(color: AppColors.outlineSoft),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.brXs,
          borderSide: BorderSide(color: AppColors.outlineSoft),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.brXs,
          borderSide: BorderSide(color: AppColors.accent),
        ),
      ),
      validator: validator ?? _required,
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  String? _emailValidator(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return 'Required';
    if (!text.contains('@') || !text.contains('.')) return 'Enter a valid email';
    return null;
  }

  String? _phoneValidator(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return 'Required';
    if (text.replaceAll(RegExp(r'\D'), '').length < 8) return 'Too short';
    return null;
  }
}
