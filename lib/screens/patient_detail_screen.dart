import 'package:flutter/material.dart';
import '../models/patient_model.dart';
import '../database/db_helper.dart';

class PatientDetailScreen extends StatefulWidget {
  final Patient patient;

  const PatientDetailScreen({
    super.key,
    required this.patient,
  });

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  bool isEditing = false;
  late Patient currentPatient;

  late TextEditingController nameController;
  late TextEditingController ageController;
  late TextEditingController genderController;
  late TextEditingController phoneController;
  late TextEditingController diseaseController;
  late TextEditingController medicineController;
  late TextEditingController visitDateController;

  @override
  void initState() {
    super.initState();

    currentPatient = widget.patient;

    nameController = TextEditingController(text: currentPatient.name);
    ageController = TextEditingController(text: currentPatient.age);
    genderController = TextEditingController(text: currentPatient.gender);
    phoneController = TextEditingController(text: currentPatient.phone);
    diseaseController = TextEditingController(text: currentPatient.disease);
    medicineController = TextEditingController(text: currentPatient.medicine);
    visitDateController = TextEditingController(text: currentPatient.visitDate);
  }

  Future<void> saveChanges() async {
    if (nameController.text.trim().isEmpty ||
        ageController.text.trim().isEmpty ||
        genderController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        diseaseController.text.trim().isEmpty ||
        medicineController.text.trim().isEmpty ||
        visitDateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    Patient updatedPatient = Patient(
      id: currentPatient.id,
      name: nameController.text.trim(),
      age: ageController.text.trim(),
      gender: genderController.text.trim(),
      phone: phoneController.text.trim(),
      disease: diseaseController.text.trim(),
      medicine: medicineController.text.trim(),
      visitDate: visitDateController.text.trim(),
    );

    await DBHelper.updatePatient(updatedPatient);

    setState(() {
      currentPatient = updatedPatient;
      isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Patient updated successfully')),
    );
  }

  Widget detailRow(String title, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon, color: Colors.deepPurple),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          value.isEmpty ? 'Not provided' : value,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Widget editField(
      String label,
      TextEditingController controller,
      IconData icon, {
        TextInputType keyboardType = TextInputType.text,
      }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.deepPurple),
          labelText: label,
          border: const OutlineInputBorder(
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
        ),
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
    visitDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, true);
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xfffcf4ff),
        appBar: AppBar(
          title: const Text('Patient Details'),
          centerTitle: true,
          backgroundColor: const Color(0xfffcf4ff),
          elevation: 0,
          foregroundColor: Colors.black,
          actions: [
            IconButton(
              icon: Icon(isEditing ? Icons.close : Icons.edit),
              onPressed: () {
                setState(() {
                  isEditing = !isEditing;

                  if (!isEditing) {
                    nameController.text = currentPatient.name;
                    ageController.text = currentPatient.age;
                    genderController.text = currentPatient.gender;
                    phoneController.text = currentPatient.phone;
                    diseaseController.text = currentPatient.disease;
                    medicineController.text = currentPatient.medicine;
                    visitDateController.text = currentPatient.visitDate;
                  }
                });
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 45,
                backgroundColor: Color(0xffe6d6ff),
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: Colors.deepPurple,
                ),
              ),

              const SizedBox(height: 15),

              isEditing
                  ? editField('Patient Name', nameController, Icons.person)
                  : Text(
                currentPatient.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              detailRow(
                'Patient ID',
                currentPatient.id.toString(),
                Icons.badge,
              ),

              isEditing
                  ? Column(
                children: [
                  editField(
                    'Age',
                    ageController,
                    Icons.cake,
                    keyboardType: TextInputType.number,
                  ),
                  editField('Gender', genderController, Icons.wc),
                  editField(
                    'Phone Number',
                    phoneController,
                    Icons.phone,
                    keyboardType: TextInputType.phone,
                  ),
                  editField(
                    'Disease',
                    diseaseController,
                    Icons.medical_services,
                  ),
                  editField(
                    'Medicine',
                    medicineController,
                    Icons.local_pharmacy,
                  ),
                  editField(
                    'Visit Date',
                    visitDateController,
                    Icons.calendar_month,
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: saveChanges,
                      icon: const Icon(Icons.save),
                      label: const Text(
                        'Save Changes',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                ],
              )
                  : Column(
                children: [
                  detailRow('Age', currentPatient.age, Icons.cake),
                  detailRow('Gender', currentPatient.gender, Icons.wc),
                  detailRow(
                    'Phone Number',
                    currentPatient.phone,
                    Icons.phone,
                  ),
                  detailRow(
                    'Disease',
                    currentPatient.disease,
                    Icons.medical_services,
                  ),
                  detailRow(
                    'Medicine',
                    currentPatient.medicine,
                    Icons.local_pharmacy,
                  ),
                  detailRow(
                    'Visit Date',
                    currentPatient.visitDate,
                    Icons.calendar_month,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}