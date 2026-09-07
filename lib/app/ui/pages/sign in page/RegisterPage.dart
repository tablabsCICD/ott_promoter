import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/provider/register_provider.dart';
import 'package:promoter_ott/app/core/utils/title_case_text_formatter.dart';
import 'package:promoter_ott/app/core/utils/ifsc_code.dart';
import 'package:promoter_ott/app/provider/themeProvider.dart';
import 'package:promoter_ott/app/ui/pages/sign%20in%20page/LoginCard.dart';
import 'package:promoter_ott/app/widgets/custom_toast.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, FocusNode> _fieldFocusNodes = {
    for (final field in RegisterProvider.registrationFieldSteps.keys)
      field: FocusNode(),
  };
  int _currentStep = 0;
  bool _showLocationErrors = false;
  bool _showDocumentErrors = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final uri = Uri.base;
      final referralCode = uri.queryParameters['referralCode'] ??
          uri.queryParameters['ref'] ??
          uri.queryParameters['refferedBy'];

      if (referralCode != null && referralCode.trim().isNotEmpty) {
        final p = Provider.of<RegisterProvider>(context, listen: false);
        p.referredByController.text = referralCode.trim();
        CustomToast.show(
          context,
          'Referral code applied: ${referralCode.trim()}',
          isSuccess: true,
        );
      }
    });
  }

  @override
  void dispose() {
    for (final node in _fieldFocusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context, listen: false).getTheme;

    return ChangeNotifierProvider(
      create: (_) => RegisterProvider(),
      child: Consumer<RegisterProvider>(
        builder: (context, registerProvider, _) {
          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            body: Stack(
              children: [
                SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveWidget.isMobile(context) ? 14 : 24,
                    vertical: 16,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 80),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 980),
                          child: Card(
                            color: theme.cardColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            elevation: 8,
                            child: Padding(
                              padding: EdgeInsets.all(
                                ResponsiveWidget.isMobile(context) ? 16 : 22,
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildHeader(theme),
                                    const SizedBox(height: 14),
                                    _buildProgress(theme),
                                    const SizedBox(height: 8),
                                    _buildStepBody(registerProvider, theme),
                                    const SizedBox(height: 18),
                                    _buildActions(registerProvider, theme),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                /// back to login link on top right
                Positioned(
                  top: 50,
                  right: 16,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginCard()),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: theme.cardColor.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        'Login',
                        style: TextStyle(
                          color: theme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      children: [
        SizedBox(
          height: 50,
          child: Hero(
            tag: "logo",
            child: ClipRRect(
              borderRadius: BorderRadiusGeometry.circular(10),
              child: Image.asset(
                ImageConstant.logo,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Promoter Onboarding',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  color: theme.primaryColor,
                ),
              ),
              Text(
                'Simple 4-step registration',
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgress(ThemeData theme) {
    const labels = ['Basic', 'Location', 'Documents', 'Bank'];
    final progress = (_currentStep + 1) / labels.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step ${_currentStep + 1} of ${labels.length} • ${labels[_currentStep]}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          borderRadius: BorderRadius.circular(999),
          backgroundColor: theme.primaryColor.withValues(alpha: 0.15),
          color: theme.primaryColor,
        ),
      ],
    );
  }

  Widget _buildStepBody(RegisterProvider p, ThemeData theme) {
    switch (_currentStep) {
      case 0:
        return _sectionCard(
          subtitle: '',
          child: _adaptiveGrid([
            _buildTextField(
              controller: p.firstNameController,
              label: 'First Name',
              hint: 'Enter first name',
              textInputType: TextInputType.name,
              validator: (value) => _requiredField(value, 'First name'),
              isCompulsory: true,
              focusNode: _fieldFocusNodes['firstName'],
            ),
            _buildTextField(
              controller: p.lastNameController,
              label: 'Last Name',
              hint: 'Enter last name',
              textInputType: TextInputType.name,
              validator: (value) => _requiredField(value, 'Last name'),
              isCompulsory: true,
              focusNode: _fieldFocusNodes['lastName'],
            ),
            _buildDropdownField(
              label: 'Promoter Level',
              value: p.selectedLevel,
              items: ['State', 'District', 'Taluka', 'Influencer'],
              onChanged: (value) => p.setLevel(value!),
              isCompulsory: true,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please select a promoter level'
                  : null,
              focusNode: _fieldFocusNodes['level'],
            ),
            _buildDropdownField(
              label: 'Marital Status',
              value: p.selectedMaritalStatus,
              items: const ['Unmarried', 'Married', 'Other'],
              onChanged: (value) => p.setMaritalStatus(value!),
              isCompulsory: true,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please select a marital status'
                  : null,
              focusNode: _fieldFocusNodes['maritalStatus'],
            ),
            _buildTextField(
              controller: p.mobileNumberController,
              label: 'Mobile Number',
              hint: '10-digit mobile',
              textInputType: TextInputType.phone,
              maxLength: 10,
              validator: _phoneValidator,
              isCompulsory: true,
              focusNode: _fieldFocusNodes['mobileNumber'],
            ),
            _buildTextField(
              controller: p.mobileNumber2Controller,
              label: 'Alternate Mobile (Optional)',
              hint: '10-digit mobile',
              textInputType: TextInputType.phone,
              maxLength: 10,
              validator: (value) => _optionalPhoneValidator(
                value,
                p.mobileNumberController.text,
              ),
              focusNode: _fieldFocusNodes['mobileNumber2'],
            ),
            _buildTextField(
              controller: p.emailController,
              label: 'Email',
              hint: 'name@email.com',
              textInputType: TextInputType.emailAddress,
              validator: _emailValidator,
              isCompulsory: true,
              focusNode: _fieldFocusNodes['email'],
            ),
            _buildTextField(
              controller: p.passwordController,
              label: 'Password',
              hint: 'Enter password',
              textInputType: TextInputType.visiblePassword,
              obscureText: _obscurePassword,
              validator: _passwordValidator,
              isCompulsory: true,
              focusNode: _fieldFocusNodes['password'],
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
            _buildTextField(
              controller: p.confirmPasswordController,
              label: 'Confirm Password',
              hint: 'Re-enter password',
              textInputType: TextInputType.visiblePassword,
              obscureText: _obscureConfirmPassword,
              validator: (value) =>
                  _confirmPasswordValidator(value, p.passwordController.text),
              isCompulsory: true,
              focusNode: _fieldFocusNodes['confirmPassword'],
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_off
                      : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    _obscureConfirmPassword = !_obscureConfirmPassword;
                  });
                },
              ),
            ),
            _buildDateField(p, focusNode: _fieldFocusNodes['dob']),
            _buildDropdownField(
              label: 'Gender',
              value: p.selectedGender,
              items: const ['Male', 'Female', 'Other'],
              onChanged: (value) => p.setGender(value!),
              isCompulsory: true,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please select a gender'
                  : null,
              focusNode: _fieldFocusNodes['gender'],
            ),
          ]),
        );
      case 1:
        return _sectionCard(
          subtitle: '',
          child: Column(
            children: [
              _adaptiveGrid([
                _buildReadonlyField(
                    'Country', RegisterProvider.selectedCountry),
                _searchSelectField(
                  label: 'State',
                  value: p.isManualState ? 'Manual entry' : p.selectedState,
                  hint: p.isLoadingLocations
                      ? 'Loading states...'
                      : 'Search and select state',
                  onTap: p.isLoadingLocations
                      ? null
                      : () async {
                          final value = await _openSearchPicker(
                            title: 'Select State',
                            items: p.indiaStates,
                            addManualOption: true,
                          );
                          if (!mounted || value == null) return;
                          if (value == '__manual__') {
                            p.enableManualState();
                          } else {
                            p.setStateValue(value);
                          }
                        },
                  errorText: _showLocationErrors && p.finalState.isEmpty
                      ? 'State is required'
                      : null,
                  focusNode: _fieldFocusNodes['state'],
                ),
                if (p.isManualState)
                  _buildTextField(
                    controller: p.manualStateController,
                    label: 'State (Manual)',
                    hint: 'Enter state',
                    textInputType: TextInputType.text,
                    validator: _required,
                  ),
                _searchSelectField(
                  label: 'District',
                  value:
                      p.isManualDistrict ? 'Manual entry' : p.selectedDistrict,
                  hint: p.isManualState
                      ? 'Tap to enter district manually'
                      : p.selectedState.isEmpty
                          ? 'Select state first'
                          : 'Search and select district',
                  onTap: () async {
                    if (p.isManualState) {
                      p.enableManualDistrict();
                      return;
                    }
                    if (p.selectedState.isEmpty) return;
                    final value = await _openSearchPicker(
                      title: 'Select District',
                      items: p.indiaDistricts,
                      addManualOption: true,
                    );
                    if (!mounted || value == null) return;
                    if (value == '__manual__') {
                      p.enableManualDistrict();
                    } else {
                      p.setDistrict(value);
                    }
                  },
                  errorText: _showLocationErrors && p.finalDistrict.isEmpty
                      ? 'District is required'
                      : null,
                  focusNode: _fieldFocusNodes['district'],
                ),
                if (p.isManualDistrict)
                  _buildTextField(
                    controller: p.manualDistrictController,
                    label: 'District (Manual)',
                    hint: 'Enter district',
                    textInputType: TextInputType.text,
                    validator: _required,
                  ),
                _buildTextField(
                  controller: p.talukaController,
                  label: 'Taluka',
                  hint: 'Enter taluka',
                  textInputType: TextInputType.text,
                  validator: _required,
                  isCompulsory: true,
                  focusNode: _fieldFocusNodes['taluka'],
                ),
                _buildTextField(
                  controller: p.cityController,
                  label: 'City/Locality',
                  hint: 'Enter city',
                  textInputType: TextInputType.text,
                  validator: _required,
                  isCompulsory: true,
                  focusNode: _fieldFocusNodes['city'],
                ),
                _buildTextField(
                  controller: p.pincodeController,
                  label: 'Pincode',
                  hint: '6-digit pincode',
                  textInputType: TextInputType.number,
                  maxLength: 6,
                  validator: _pincodeValidator,
                  isCompulsory: true,
                  focusNode: _fieldFocusNodes['pincode'],
                ),
                _buildTextField(
                  controller: p.educationController,
                  label: 'Education',
                  hint: 'e.g. Graduation, 12th pass',
                  textInputType: TextInputType.text,
                  validator: _required,
                  isCompulsory: true,
                  focusNode: _fieldFocusNodes['education'],
                ),
                _buildTextField(
                  controller: p.workExperienceController,
                  label: 'Work Experience (Years)',
                  hint: 'e.g. 2',
                  textInputType: TextInputType.number,
                  validator: _required,
                  isCompulsory: true,
                  focusNode: _fieldFocusNodes['workExperience'],
                ),
              ]),
            ],
          ),
        );
      case 2:
        return _sectionCard(
          subtitle: 'Mandatory: Live Photo, Aadhar, PAN, Bank Proof',
          child: _adaptiveGrid([
            _docTile(
              title: 'Live Photo',
              file: p.selectedDocument('livePhoto'),
              onPick: p.pickLivePhoto,
              onRemove: () => p.clearDocument('livePhoto'),
              isCompulsory: true,
              errorText:
                  _showDocumentErrors && !p.hasSelectedDocument('livePhoto')
                      ? 'Live Photo is required'
                      : null,
              focusNode: _fieldFocusNodes['livePhoto'],
            ),
            _docTile(
              title: 'Bank Proof',
              file: p.selectedDocument('bankProof'),
              onPick: () => p.pickDocument('bankProof'),
              onRemove: () => p.clearDocument('bankProof'),
              isCompulsory: true,
              focusNode: _fieldFocusNodes['bankProof'],
              errorText:
                  _showDocumentErrors && !p.hasSelectedDocument('bankProof')
                      ? 'Bank Proof is required'
                      : null,
            ),
            _docTile(
              title: 'Aadhar Card',
              file: p.selectedDocument('aadharCard'),
              onPick: () => p.pickDocument('aadharCard'),
              onRemove: () => p.clearDocument('aadharCard'),
              isCompulsory: true,
              errorText:
                  _showDocumentErrors && !p.hasSelectedDocument('aadharCard')
                      ? 'Aadhar Card is required'
                      : null,
              focusNode: _fieldFocusNodes['aadharCard'],
            ),
            _docTile(
              title: 'PAN Card',
              file: p.selectedDocument('panCard'),
              onPick: () => p.pickDocument('panCard'),
              onRemove: () => p.clearDocument('panCard'),
              isCompulsory: true,
              errorText:
                  _showDocumentErrors && !p.hasSelectedDocument('panCard')
                      ? 'PAN Card is required'
                      : null,
              focusNode: _fieldFocusNodes['panCard'],
            ),
            _docTile(
              title: 'Identity Proof',
              file: p.selectedDocument('identityProof'),
              onPick: () => p.pickDocument('identityProof'),
              onRemove: () => p.clearDocument('identityProof'),
            ),
            _docTile(
              title: 'Address Proof',
              file: p.selectedDocument('addressProof'),
              onPick: () => p.pickDocument('addressProof'),
              onRemove: () => p.clearDocument('addressProof'),
            ),
          ]),
        );
      default:
        return _sectionCard(
          subtitle: 'Keep this concise. Optional fields can be filled later.',
          child: _adaptiveGrid([
            _buildTextField(
              controller: p.bankHolderController,
              label: 'Bank Holder Name',
              hint: 'As per account',
              textInputType: TextInputType.name,
              validator: _required,
              isCompulsory: true,
              focusNode: _fieldFocusNodes['bankHolder'],
            ),
            _buildTextField(
              controller: p.bankNameController,
              label: 'Bank Name',
              hint: 'Enter bank name',
              textInputType: TextInputType.text,
              validator: _required,
              isCompulsory: true,
              focusNode: _fieldFocusNodes['bankName'],
            ),
            _buildTextField(
              controller: p.bankAccountController,
              label: 'Account Number',
              hint: 'Enter account number',
              textInputType: TextInputType.number,
              validator: _required,
              isCompulsory: true,
              focusNode: _fieldFocusNodes['bankAccount'],
            ),
            _buildTextField(
              controller: p.bankIfscController,
              label: 'IFSC',
              hint: 'Enter IFSC',
              textInputType: TextInputType.text,
              validator: validateRequiredIfscCode,
              isCompulsory: true,
              applyTitleCase: false,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: ifscInputFormatters,
              focusNode: _fieldFocusNodes['bankIfsc'],
            ),
            _buildTextField(
              controller: p.referredByController,
              label: 'Referred By (Optional)',
              hint: 'Referral code',
              textInputType: TextInputType.text,
              validator: (_) => null,
              applyTitleCase: false,
            ),
          ]),
        );
    }
  }

  Widget _buildActions(RegisterProvider p, ThemeData theme) {
    final isLast = _currentStep == 3;

    return Row(
      children: [
        if (_currentStep > 0)
          OutlinedButton(
            onPressed: () => setState(() => _currentStep -= 1),
            child: Text(
              'Back',
              style: TextStyle(color: theme.canvasColor),
            ),
          ),
        const Spacer(),
        ElevatedButton(
          onPressed: p.isSubmitting
              ? null
              : () async {
                  if (!isLast) {
                    //  if (!_validateCurrentStep(p)) return;
                    setState(() => _currentStep += 1);
                    return;
                  }

                  if (!_validateCompleteForm(p)) return;

                  final result = await p.submitRegistration();
                  if (!mounted) return;
                  final success = result['success'] == true;
                  final message = (result['message'] ?? '').toString();
                  final mobile =
                      (result['mobileNumber'] ?? p.mobileNumberController.text)
                          .toString();

                  CustomToast.show(
                    context,
                    message,
                    isSuccess: success,
                  );

                  if (success) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LoginCard(
                          initialMobileNumber: mobile,
                          autoOpenOtp: true,
                        ),
                      ),
                    );
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.primaryColor,
            foregroundColor: Colors.white,
          ),
          child: p.isSubmitting
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(isLast ? 'Submit' : 'Continue'),
        ),
      ],
    );
  }

  bool _validateCurrentStep(RegisterProvider p) {
    switch (_currentStep) {
      case 0:
        return _validateControllers([
          p.firstNameController,
          p.lastNameController,
          p.mobileNumberController,
          p.emailController,
          p.passwordController,
          p.confirmPasswordController,
          p.dobController,
        ]);
      case 1:
        setState(() => _showLocationErrors = true);
        if (p.finalState.isEmpty || p.finalDistrict.isEmpty) {
          CustomToast.show(
            context,
            'Please select state and district.',
            isSuccess: false,
          );
          return false;
        }
        return _validateControllers([
          p.talukaController,
          p.cityController,
          p.pincodeController,
          p.educationController,
          p.workExperienceController,
        ]);
      case 2:
        setState(() => _showDocumentErrors = true);
        if (!p.hasRequiredDocuments) {
          CustomToast.show(
            context,
            'Upload mandatory documents to continue.',
            isSuccess: false,
          );
          return false;
        }
        return true;
      default:
        return _validateControllers([
          p.bankHolderController,
          p.bankNameController,
          p.bankAccountController,
          p.bankIfscController,
        ]);
    }
  }

  bool _validateCompleteForm(RegisterProvider p) {
    final validation = p.validateCompleteRegistration();
    final firstInvalidStep = validation.firstInvalidStep;
    if (validation.isValid || firstInvalidStep == null) return true;

    setState(() {
      _currentStep = firstInvalidStep;
      _showLocationErrors = true;
      _showDocumentErrors = true;
    });
    CustomToast.show(
      context,
      'Please complete all required fields before submitting your registration.',
      isSuccess: false,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _formKey.currentState?.validate();
      final firstInvalidFocus = _fieldFocusNodes[validation.firstInvalidField];
      firstInvalidFocus?.requestFocus();
      final invalidContext = firstInvalidFocus?.context;
      if (invalidContext != null) {
        Scrollable.ensureVisible(
          invalidContext,
          duration: const Duration(milliseconds: 300),
          alignment: 0.2,
        );
      }
    });
    return false;
  }

  bool _validateControllers(List<TextEditingController> controllers) {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid) return false;

    for (final controller in controllers) {
      if (controller.text.trim().isEmpty) {
        CustomToast.show(context, 'Please complete required fields.',
            isSuccess: false);
        return false;
      }
    }
    return true;
  }

  Widget _sectionCard({
    required String subtitle,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: theme.cardColor.withValues(alpha: 0.82),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(subtitle, style: TextStyle(color: Colors.grey.shade700)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _adaptiveGrid(List<Widget> fields) {
    return LayoutBuilder(
      builder: (_, constraints) {
        if (constraints.maxWidth < 760) return Column(children: fields);

        const spacing = 12.0;
        final width = (constraints.maxWidth - spacing) / 2;

        return Wrap(
          spacing: spacing,
          runSpacing: 2,
          children:
              fields.map((w) => SizedBox(width: width, child: w)).toList(),
        );
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required TextInputType textInputType,
    required String? Function(String?) validator,
    int? maxLength,
    bool isCompulsory = false,
    bool obscureText = false,
    Widget? suffixIcon,
    bool? applyTitleCase,
    TextCapitalization? textCapitalization,
    List<TextInputFormatter>? inputFormatters,
    FocusNode? focusNode,
  }) {
    final capitalizeWords = applyTitleCase ??
        (!obscureText &&
            (textInputType == TextInputType.name ||
                textInputType == TextInputType.text));
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        obscureText: obscureText,
        keyboardType: textInputType,
        textCapitalization: textCapitalization ??
            (capitalizeWords
                ? TextCapitalization.words
                : TextCapitalization.none),
        inputFormatters: inputFormatters ??
            (capitalizeWords ? const [TitleCaseTextFormatter()] : null),
        validator: validator,
        cursorColor: Theme.of(context).primaryColor,
        maxLength: maxLength,
        decoration: _inputDecoration(
          label: label,
          hint: hint,
          isCompulsory: isCompulsory,
        ).copyWith(suffixIcon: suffixIcon),
      ),
    );
  }

  Widget _buildReadonlyField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InputDecorator(
        decoration: _inputDecoration(label: label),
        child: Text(value.isEmpty ? '-' : value),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required List<String> items,
    String? value,
    String? hint,
    required ValueChanged<String?>? onChanged,
    bool isCompulsory = false,
    String? Function(String?)? validator,
    FocusNode? focusNode,
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<String>(
        initialValue: items.contains(value) ? value : null,
        onChanged: onChanged,
        validator: validator,
        focusNode: focusNode,
        dropdownColor: theme.cardColor,
        style: TextStyle(color: theme.canvasColor),
        decoration: _inputDecoration(
          label: label,
          hint: hint,
          isCompulsory: isCompulsory,
        ),
        items: items
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
      ),
    );
  }

  Widget _searchSelectField({
    required String label,
    required String value,
    required String hint,
    required VoidCallback? onTap,
    String? errorText,
    FocusNode? focusNode,
  }) {
    final display = value.isEmpty ? hint : value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        focusNode: focusNode,
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: InputDecorator(
          decoration: _inputDecoration(label: label).copyWith(
            errorText: errorText,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  display,
                  style: TextStyle(
                    color: value.isEmpty ? Colors.grey.shade600 : null,
                  ),
                ),
              ),
              const Icon(Icons.search, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Future<String?> _openSearchPicker({
    required String title,
    required List<String> items,
    bool addManualOption = false,
  }) async {
    final controller = TextEditingController();
    final localItems = List<String>.from(items);
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final query = controller.text.trim().toLowerCase();
            final filtered = localItems
                .where((item) => item.toLowerCase().contains(query))
                .toList();

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: SizedBox(
                  height: 420,
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(title,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        trailing: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: TextField(
                          controller: controller,
                          onChanged: (_) => setModalState(() {}),
                          decoration: const InputDecoration(
                            hintText: 'Search...',
                            prefixIcon: Icon(Icons.search),
                          ),
                        ),
                      ),
                      if (addManualOption)
                        ListTile(
                          leading: const Icon(Icons.edit_location_alt_outlined),
                          title: const Text('Not listed? Enter manually'),
                          onTap: () => Navigator.pop(context, '__manual__'),
                        ),
                      const Divider(height: 1),
                      Expanded(
                        child: filtered.isEmpty
                            ? const Center(child: Text('No results'))
                            : ListView.builder(
                                itemCount: filtered.length,
                                itemBuilder: (_, index) {
                                  final item = filtered[index];
                                  return ListTile(
                                    title: Text(item),
                                    onTap: () => Navigator.pop(context, item),
                                  );
                                },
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
  }

  Widget _buildDateField(RegisterProvider p, {FocusNode? focusNode}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: p.dobController,
        focusNode: focusNode,
        readOnly: true,
        validator: _dobValidator,
        onTap: () => _selectDob(p),
        cursorColor: Theme.of(context).primaryColor,
        decoration: _inputDecoration(
          label: 'Date of Birth',
          hint: 'YYYY-MM-DD',
          isCompulsory: true,
        ).copyWith(suffixIcon: const Icon(Icons.calendar_today_outlined)),
      ),
    );
  }

  Widget _docTile({
    required String title,
    required dynamic file,
    required VoidCallback onPick,
    required VoidCallback onRemove,
    bool isCompulsory = false,
    String? errorText,
    FocusNode? focusNode,
  }) {
    final theme = Theme.of(context);
    return Focus(
      focusNode: focusNode,
      child: InkWell(
        onTap: onPick,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: errorText != null
                  ? theme.primaryColor
                  : file == null
                      ? Colors.grey.shade400
                      : Colors.green,
            ),
            color: Theme.of(context).cardColor,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    file == null ? Icons.upload_file : Icons.check_circle,
                    color: file == null ? Colors.grey.shade700 : Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: file == null ? title : '$title added',
                        style: TextStyle(color: theme.canvasColor),
                        children: [
                          isCompulsory && file == null
                              ? TextSpan(
                                  text: ' *',
                                  style: TextStyle(color: theme.primaryColor),
                                )
                              : TextSpan(
                                  text: '',
                                  style: TextStyle(color: theme.primaryColor),
                                ),
                        ],
                      ),
                    ),
                  ),
                  if (file != null)
                    IconButton(
                      onPressed: onRemove,
                      icon: const Icon(Icons.close, size: 18),
                    )
                ],
              ),
              if (errorText != null) ...[
                const SizedBox(height: 6),
                Text(errorText,
                    style: TextStyle(
                        color: theme.colorScheme.error, fontSize: 12)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
      {required String label, String? hint, bool isCompulsory = false}) {
    final theme = Theme.of(context);
    return InputDecoration(
      errorStyle: TextStyle(color: theme.primaryColor.withValues(alpha: 0.7)),
      label: Text.rich(
        TextSpan(
          text: label,
          style: TextStyle(color: theme.canvasColor),
          children: [
            isCompulsory
                ? TextSpan(
                    text: ' *',
                    style: TextStyle(color: theme.primaryColor),
                  )
                : TextSpan(
                    text: '',
                    style: TextStyle(color: theme.primaryColor),
                  ),
          ],
        ),
      ),
      labelStyle:
          TextStyle(fontWeight: FontWeight.w400, color: theme.canvasColor),
      hintText: hint,
      hintStyle: TextStyle(
        color: theme.canvasColor.withValues(alpha: 0.4),
      ),
      counterText: '',
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Theme.of(context).primaryColor),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide:
            BorderSide(color: theme.primaryColor.withValues(alpha: 0.7)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: theme.primaryColor),
      ),
      filled: true,
      fillColor: Theme.of(context).cardColor,
    );
  }

  Future<void> _selectDob(RegisterProvider p) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20),
      firstDate: DateTime(1940),
      lastDate: now,
    );

    if (picked != null) {
      p.dobController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  String? _requiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return regex.hasMatch(value.trim()) ? null : 'Enter a valid email';
  }

  String? _phoneValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Mobile number is required';
    }
    return RegExp(r'^\d{10}$').hasMatch(value.trim())
        ? null
        : 'Enter 10 digits';
  }

  String? _optionalPhoneValidator(String? value, String primaryMobile) {
    if (value == null || value.trim().isEmpty) return null;
    final alternate = value.trim();
    if (!RegExp(r'^\d{10}$').hasMatch(alternate)) return 'Enter 10 digits';
    if (alternate == primaryMobile.trim()) {
      return 'Alternate mobile number must be different';
    }
    return null;
  }

  String? _dobValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Date of birth is required';
    }
    final dob = DateTime.tryParse(value.trim());
    final today = DateTime.now();
    if (dob == null || dob.isBefore(DateTime(1940)) || dob.isAfter(today)) {
      return 'Enter a valid date of birth';
    }
    return null;
  }

  String? _pincodeValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Pincode is required';
    return RegExp(r'^\d{6}$').hasMatch(value.trim()) ? null : 'Enter 6 digits';
  }

  String? _passwordValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Password is required';
    }
    if (value.trim().length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? _confirmPasswordValidator(String? value, String password) {
    if (value == null || value.trim().isEmpty) {
      return 'Confirm password is required';
    }
    if (value.trim() != password.trim()) {
      return 'Passwords do not match';
    }
    return null;
  }
}
