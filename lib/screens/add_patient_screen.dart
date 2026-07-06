import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/patient_model.dart';
import 'package:flutter/services.dart';
class AddPatientScreen extends StatefulWidget {
  const AddPatientScreen({super.key});

  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final genderController = TextEditingController();
  final phoneController = TextEditingController();
  final diseaseController = TextEditingController();
  final medicineController = TextEditingController();

  Future<void> savePatient() async {
    if (nameController.text.trim().isEmpty ||
        ageController.text.trim().isEmpty ||
        genderController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        diseaseController.text.trim().isEmpty ||
        medicineController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    if (phoneController.text.trim().length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Phone number must be exactly 10 digits after +92'),
        ),
      );
      return;
    }

    Patient patient = Patient(
      name: nameController.text.trim(),
      age: ageController.text.trim(),
      gender: genderController.text.trim(),
      phone: '+92${phoneController.text.trim()}',
      disease: diseaseController.text.trim(),
      medicine: medicineController.text.trim(),
      visitDate: DateTime.now().toString().substring(0, 10),
    );

    await DBHelper.insertPatient(patient);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Patient saved successfully')),
    );

    Navigator.pop(context);
  }

  Widget buildTextField(
      String label,
      TextEditingController controller, {
        TextInputType keyboardType = TextInputType.text,
        int? maxLength,
        List<TextInputFormatter>? inputFormatters,
        String? prefixText,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          labelText: label,
          prefixText: prefixText,
          border: const OutlineInputBorder(),
          counterText: '',
        ),
      ),
    );
  }
  Widget buildGenderDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: genderController.text.isEmpty ? null : genderController.text,
        decoration: const InputDecoration(
          labelText: 'Gender',
          border: OutlineInputBorder(),
        ),
        items: const [
          DropdownMenuItem(
            value: 'Male',
            child: Text('Male'),
          ),
          DropdownMenuItem(
            value: 'Female',
            child: Text('Female'),
          ),
          DropdownMenuItem(
            value: 'Other',
            child: Text('Other'),
          ),
        ],
        onChanged: (value) {
          setState(() {
            genderController.text = value!;
          });
        },
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    genderController.dispose();
    phoneController.dispose();
    diseaseController.dispose();
    medicineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Patient'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildTextField('Patient Name', nameController),
            buildTextField('Age', ageController),
            buildGenderDropdown(),
            buildTextField(
              'Phone Number',
              phoneController,
              keyboardType: TextInputType.number,
              maxLength: 10,
              prefixText: '+92 ',
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
            ),
            buildTextField('Disease', diseaseController),
            buildTextField('Medicine', medicineController),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: savePatient,
                child: const Text(
                  'Save Patient',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}