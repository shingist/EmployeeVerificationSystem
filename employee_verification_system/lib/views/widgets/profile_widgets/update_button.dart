import 'package:employee_verification_system/viewmodels/profile_viewmodel.dart';
import 'package:employee_verification_system/views/widgets/profile_widgets/editable_profile_form.dart';
import 'package:flutter/material.dart';

class UpdateButton extends StatelessWidget {
  final ProfileViewModel profileViewModel;
  const UpdateButton({required this.profileViewModel});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => EditableProfileForm()),
        );
      },
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: Text('Update Details'),
    );
  }
}
