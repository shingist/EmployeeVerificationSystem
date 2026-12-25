import 'package:employee_verification_system/viewmodels/employee_viewmodels/register_employee_viemodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:employee_verification_system/views/login_screen.dart';
import 'package:employee_verification_system/views/role_selection_screen.dart';
import 'package:employee_verification_system/views/terms_and_conditions.dart';

class RegisterEmployeeScreen extends StatelessWidget {
  const RegisterEmployeeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RegisterEmployeeViewModel(),
      child: const _RegisterEmployeeForm(),
    );
  }
}

class _RegisterEmployeeForm extends StatefulWidget {
  const _RegisterEmployeeForm();

  @override
  State<_RegisterEmployeeForm> createState() => _RegisterEmployeeFormState();
}

class _RegisterEmployeeFormState extends State<_RegisterEmployeeForm> {
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    Provider.of<RegisterEmployeeViewModel>(
      context,
      listen: false,
    ).disposeControllers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<RegisterEmployeeViewModel>(context);
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Registration'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            children: [
              _header(textColor),
              const SizedBox(height: 40),
              _textField(vm.nameController, 'Name', Icons.person, theme),
              _textField(vm.surnameController, 'Surname', Icons.person, theme),
              _textField(
                vm.employeeIdController,
                'South African ID Number',
                Icons.perm_identity,
                theme,
                validator: _idValidator,
              ),
              _textField(
                vm.emailController,
                'Email Address',
                Icons.email,
                theme,
                validator: _emailValidator,
              ),
              _textField(
                vm.phoneController,
                'Phone Number',
                Icons.phone,
                theme,
                validator: _phoneValidator,
              ),
              _dropdown(
                vm.departments,
                vm.selectedDepartment,
                vm.setDepartment,
                'Department',
                Icons.business,
                theme,
              ),
              _dropdown(
                vm.positions,
                vm.selectedPosition,
                vm.setPosition,
                'Position',
                Icons.work,
                theme,
              ),

              _passwordField(vm, theme),
              _confirmPasswordField(vm, theme),
              _termsCheckbox(vm, theme),
              const SizedBox(height: 20),
              _submitButton(vm, theme),
              if (vm.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    vm.error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              TextButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
                child: Text(
                  'Already have an account? Log in',
                  style: TextStyle(color: theme.colorScheme.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(Color? textColor) {
    return Row(
      children: [
        Image.asset('assets/images/user-icon.jpeg', width: 60, height: 60),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'National Treasury',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 25,
                  color: textColor,
                ),
              ),
              Text(
                'Republic of South Africa',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: textColor,
                ),
              ),
              Text(
                'Employee Verification System',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label,
    IconData icon,
    ThemeData theme, {
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        decoration: _inputDecoration(label, icon, theme),
        validator: validator,
      ),
    );
  }

  Widget _dropdown(
    List<String> items,
    String? selected,
    void Function(String?) onChanged,
    String label,
    IconData icon,
    ThemeData theme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        value: selected,
        items: items
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
        onChanged: onChanged,
        decoration: _inputDecoration(label, icon, theme),
        validator: (val) => val == null ? 'Select $label' : null,
      ),
    );
  }

  Widget _passwordField(RegisterEmployeeViewModel vm, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: vm.passwordController,
        obscureText: vm.obscurePassword,
        decoration: _inputDecorationWithToggle(
          'Password',
          vm.obscurePassword,
          vm.togglePasswordVisibility,
          theme,
        ),
        validator: (val) =>
            val == null || val.trim().isEmpty ? "Enter password" : null,
      ),
    );
  }

  Widget _confirmPasswordField(RegisterEmployeeViewModel vm, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: vm.confirmPasswordController,
        obscureText: vm.obscureConfirmPassword,
        decoration: _inputDecorationWithToggle(
          'Confirm Password',
          vm.obscureConfirmPassword,
          vm.toggleConfirmPasswordVisibility,
          theme,
        ),
        validator: (val) {
          if (val == null || val.trim().isEmpty) return "Confirm your password";
          if (val.trim() != vm.passwordController.text.trim())
            return "Passwords do not match";
          return null;
        },
      ),
    );
  }

  Widget _termsCheckbox(RegisterEmployeeViewModel vm, ThemeData theme) {
    return Row(
      children: [
        Checkbox(
          value: vm.agreedToTerms,
          onChanged: (val) => vm.setAgreedToTerms(val!),
        ),
        Expanded(
          child: Wrap(
            children: [
              const Text('I agree to the '),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TermsAndConditionsScreen(),
                  ),
                ),
                child: Text(
                  'Terms & Conditions',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const Text(' and system rules.'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _submitButton(RegisterEmployeeViewModel vm, ThemeData theme) {
    return ElevatedButton(
      onPressed: vm.isLoading
          ? null
          : () async {
              if (!_formKey.currentState!.validate()) return;
              final result = await vm.registerEmployee();
              if (result == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Registration successful!")),
                );
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
      style: ElevatedButton.styleFrom(
        backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
        foregroundColor: theme.colorScheme.onPrimary,
        side: BorderSide(color: theme.colorScheme.primary, width: 2),
        minimumSize: const Size(200, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      child: vm.isLoading
          ? const SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
              ),
            )
          : const Text('Register'),
    );
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon,
    ThemeData theme,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      fillColor: theme.cardColor,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
      ),
    );
  }

  InputDecoration _inputDecorationWithToggle(
    String label,
    bool obscure,
    VoidCallback toggle,
    ThemeData theme,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: const Icon(Icons.lock),
      suffixIcon: IconButton(
        icon: Icon(obscure ? Icons.visibility_off : Icons.visibility),
        onPressed: toggle,
      ),
      labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      fillColor: theme.cardColor,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
      ),
    );
  }
}

String? _emailValidator(String? val) {
  if (val == null || val.trim().isEmpty) return "Enter your email address";
  if (!RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(val.trim())) {
    return "Enter a valid email address";
  }
  return null;
}

String? _phoneValidator(String? val) {
  if (val == null || val.trim().isEmpty) return "Enter your phone number";
  if (!RegExp(r'^0\d{9}$').hasMatch(val.trim())) {
    return "Phone number must be 10 digits and start with 0";
  }
  return null;
}

String? _idValidator(String? val) {
  if (val == null || val.trim().isEmpty) return "Enter your ID number";
  if (!RegExp(r'^\d{13}$').hasMatch(val.trim())) {
    return "ID number must be exactly 13 digits";
  }
  return null;
}
