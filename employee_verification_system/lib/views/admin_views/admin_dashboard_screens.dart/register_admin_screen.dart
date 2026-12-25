import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:employee_verification_system/viewmodels/admin_viewmodels/register_admin_viewmodel.dart';
import 'package:employee_verification_system/views/login_screen.dart';
import 'package:employee_verification_system/views/role_selection_screen.dart';
import 'package:employee_verification_system/views/terms_and_conditions.dart';

class RegisterAdminScreen extends StatelessWidget {
  const RegisterAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RegisterAdminViewModel(),
      child: const _RegisterAdminForm(),
    );
  }
}

class _RegisterAdminForm extends StatefulWidget {
  const _RegisterAdminForm();

  @override
  State<_RegisterAdminForm> createState() => _RegisterAdminFormState();
}

class _RegisterAdminFormState extends State<_RegisterAdminForm> {
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    Provider.of<RegisterAdminViewModel>(
      context,
      listen: false,
    ).disposeControllers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<RegisterAdminViewModel>(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        title: const Text(
          'Admin Registration',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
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
              _header(),
              const SizedBox(height: 40),
              _textField(vm.nameController, 'Name', Icons.person),
              _textField(vm.surnameController, 'Surname', Icons.person),
              _textField(
                vm.idNumberController,
                'South African ID Number',
                Icons.perm_identity,
                validator: _idNumberValidator,
              ),
              _textField(
                vm.phoneController,
                'Phone Number',
                Icons.phone,
                validator: _phoneValidator,
              ),
              _textField(
                vm.emailController,
                'Email Address',
                Icons.email,
                validator: _emailValidator,
              ),

              _passwordField(vm),
              _confirmPasswordField(vm),
              _termsCheckbox(vm),
              const SizedBox(height: 20),
              _submitButton(vm),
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
                child: const Text(
                  'Already have an account? Log in',
                  style: TextStyle(
                    color: Colors.indigo,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Image.asset('assets/images/user-icon.jpeg', width: 60, height: 60),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'National Treasury',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
              ),
              SizedBox(height: 4),
              Text(
                'Republic of South Africa',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              SizedBox(height: 4),
              Text(
                'Employee Verification System',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
    IconData icon, {
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        decoration: _inputDecoration(label, icon),
        validator: validator,
      ),
    );
  }

  Widget _passwordField(RegisterAdminViewModel vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: vm.passwordController,
        obscureText: vm.obscurePassword,
        decoration: _inputDecorationWithToggle(
          'Password',
          vm.obscurePassword,
          vm.togglePasswordVisibility,
        ),
        validator: (val) =>
            val == null || val.trim().isEmpty ? "Enter password" : null,
      ),
    );
  }

  Widget _confirmPasswordField(RegisterAdminViewModel vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: vm.confirmPasswordController,
        obscureText: vm.obscureConfirmPassword,
        decoration: _inputDecorationWithToggle(
          'Confirm Password',
          vm.obscureConfirmPassword,
          vm.toggleConfirmPasswordVisibility,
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

  Widget _termsCheckbox(RegisterAdminViewModel vm) {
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
                child: const Text(
                  'Terms & Conditions',
                  style: TextStyle(
                    color: Colors.indigo,
                    decoration: TextDecoration.underline,
                    fontWeight: FontWeight.bold,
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

  Widget _submitButton(RegisterAdminViewModel vm) {
    return ElevatedButton(
      onPressed: vm.isLoading
          ? null
          : () async {
              if (!_formKey.currentState!.validate()) return;
              final result = await vm.registerAdmin();
              if (result == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Admin Registration successful!"),
                  ),
                );
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE6E6FA),
        foregroundColor: Colors.black,
        side: const BorderSide(color: Colors.black, width: 2),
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
          : const Text('Register', style: TextStyle(color: Colors.black)),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.indigo, width: 2),
      ),
    );
  }

  InputDecoration _inputDecorationWithToggle(
    String label,
    bool obscure,
    VoidCallback toggle,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: const Icon(Icons.lock),
      suffixIcon: IconButton(
        icon: Icon(obscure ? Icons.visibility_off : Icons.visibility),
        onPressed: toggle,
      ),
      labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.indigo, width: 2),
      ),
    );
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

  String? _idNumberValidator(String? val) {
    if (val == null || val.trim().isEmpty) return "Enter your ID number";
    if (!RegExp(r'^\d{13}$').hasMatch(val.trim())) {
      return "ID number must be exactly 13 digits";
    }
    return null;
  }
}
