import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:promoter_ott/app/core/constant/image_constant.dart';
import 'package:promoter_ott/app/provider/register_provider.dart';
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
  int _currentStep = 0;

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
              validator: _required,
              isCompulsory: true,
            ),
            _buildTextField(
              controller: p.lastNameController,
              label: 'Last Name',
              hint: 'Enter last name',
              textInputType: TextInputType.name,
              validator: _required,
              isCompulsory: true,
            ),
            _buildDropdownField(
              label: 'Promoter Level',
              value: p.selectedLevel,
              items: const ['State', 'District', 'Taluka'],
              onChanged: (value) => p.setLevel(value!),
            ),
            _buildDropdownField(
              label: 'Marital Status',
              value: p.selectedMaritalStatus,
              items: const ['Unmarried', 'Married', 'Other'],
              onChanged: (value) => p.setMaritalStatus(value!),
            ),
            _buildTextField(
              controller: p.mobileNumberController,
              label: 'Mobile Number',
              hint: '10-digit mobile',
              textInputType: TextInputType.phone,
              maxLength: 10,
              validator: _phoneValidator,
              isCompulsory: true,
            ),
            _buildTextField(
              controller: p.mobileNumber2Controller,
              label: 'Alternate Mobile (Optional)',
              hint: '10-digit mobile',
              textInputType: TextInputType.phone,
              maxLength: 10,
              validator: _optionalPhoneValidator,
            ),
            _buildTextField(
              controller: p.emailController,
              label: 'Email',
              hint: 'name@email.com',
              textInputType: TextInputType.emailAddress,
              validator: _emailValidator,
              isCompulsory: true,
            ),
            _buildDateField(p),
            _buildDropdownField(
              label: 'Gender',
              value: p.selectedGender,
              items: const ['Male', 'Female', 'Other'],
              onChanged: (value) => p.setGender(value!),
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
                ),
                _buildTextField(
                  controller: p.cityController,
                  label: 'City/Locality',
                  hint: 'Enter city',
                  textInputType: TextInputType.text,
                  validator: _required,
                  isCompulsory: true,
                ),
                _buildTextField(
                  controller: p.pincodeController,
                  label: 'Pincode',
                  hint: '6-digit pincode',
                  textInputType: TextInputType.number,
                  maxLength: 6,
                  validator: _pincodeValidator,
                  isCompulsory: true,
                ),
                _buildTextField(
                  controller: p.educationController,
                  label: 'Education',
                  hint: 'e.g. Graduation, 12th pass',
                  textInputType: TextInputType.text,
                  validator: _required,
                  isCompulsory: true,
                ),
                _buildTextField(
                  controller: p.workExperienceController,
                  label: 'Work Experience (Years)',
                  hint: 'e.g. 2',
                  textInputType: TextInputType.number,
                  validator: _required,
                  isCompulsory: true,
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
              file: p.livePhoto,
              onPick: p.pickLivePhoto,
              onRemove: () => p.clearDocument('livePhoto'),
              isCompulsory: true,
            ),
            _docTile(
              title: 'Bank Proof',
              file: p.bankProof,
              onPick: () => p.pickDocument('bankProof'),
              onRemove: () => p.clearDocument('bankProof'),
              isCompulsory: true,
            ),
            _docTile(
              title: 'Aadhar Card',
              file: p.aadharCard,
              onPick: () => p.pickDocument('aadharCard'),
              onRemove: () => p.clearDocument('aadharCard'),
              isCompulsory: true,
            ),
            _docTile(
              title: 'PAN Card',
              file: p.panCard,
              onPick: () => p.pickDocument('panCard'),
              onRemove: () => p.clearDocument('panCard'),
              isCompulsory: true,
            ),
            _docTile(
              title: 'Identity Proof',
              file: p.identityProof,
              onPick: () => p.pickDocument('identityProof'),
              onRemove: () => p.clearDocument('identityProof'),
            ),
            _docTile(
              title: 'Address Proof',
              file: p.addressProof,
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
            ),
            _buildTextField(
              controller: p.bankNameController,
              label: 'Bank Name',
              hint: 'Enter bank name',
              textInputType: TextInputType.text,
              validator: _required,
              isCompulsory: true,
            ),
            _buildTextField(
              controller: p.bankAccountController,
              label: 'Account Number',
              hint: 'Enter account number',
              textInputType: TextInputType.number,
              validator: _required,
              isCompulsory: true,
            ),
            _buildTextField(
              controller: p.bankIfscController,
              label: 'IFSC',
              hint: 'Enter IFSC',
              textInputType: TextInputType.text,
              validator: _required,
              isCompulsory: true,
            ),
            _buildTextField(
              controller: p.referredByController,
              label: 'Referred By (Optional)',
              hint: 'Referral code',
              textInputType: TextInputType.text,
              validator: (_) => null,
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
                  if (!_validateCurrentStep(p)) return;

                  if (!isLast) {
                    setState(() => _currentStep += 1);
                    return;
                  }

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
          p.dobController,
        ]);
      case 1:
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
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: textInputType,
        validator: validator,
        cursorColor: Theme.of(context).primaryColor,
        maxLength: maxLength,
        decoration: _inputDecoration(
            label: label, hint: hint, isCompulsory: isCompulsory),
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
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        onChanged: onChanged,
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
  }) {
    final display = value.isEmpty ? hint : value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: InputDecorator(
          decoration: _inputDecoration(label: label),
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

  Widget _buildDateField(RegisterProvider p) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: p.dobController,
        readOnly: true,
        validator: _required,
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
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: file == null ? Colors.grey.shade400 : Colors.green,
          ),
          color: Theme.of(context).cardColor,
        ),
        child: Row(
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
      ),
    );
  }

  InputDecoration _inputDecoration(
      {required String label, String? hint, bool isCompulsory = false}) {
    final theme = Theme.of(context);
    return InputDecoration(
      errorStyle: TextStyle(color: theme.primaryColor.withOpacity(0.7)),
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
        borderSide: BorderSide(color: theme.primaryColor.withOpacity(0.7)),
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

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return regex.hasMatch(value.trim()) ? null : 'Enter a valid email';
  }

  String? _phoneValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Mobile is required';
    return RegExp(r'^\d{10}$').hasMatch(value.trim())
        ? null
        : 'Enter 10 digits';
  }

  String? _optionalPhoneValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return RegExp(r'^\d{10}$').hasMatch(value.trim())
        ? null
        : 'Enter 10 digits';
  }

  String? _pincodeValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Pincode is required';
    return RegExp(r'^\d{6}$').hasMatch(value.trim()) ? null : 'Enter 6 digits';
  }
}
