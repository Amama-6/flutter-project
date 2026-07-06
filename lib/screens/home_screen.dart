import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/patient_model.dart';
import 'add_patient_screen.dart';
import 'patient_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Patient> patients = [];
  final TextEditingController searchController = TextEditingController();

  int selectedTab = 0;
  String selectedGenderFilter = 'All';

  @override
  void initState() {
    super.initState();
    loadPatients();
  }

  Future<void> loadPatients() async {
    final data = await DBHelper.getPatients();

    if (!mounted) return;

    setState(() {
      patients = data;
    });
  }

  Future<void> deletePatient(int id) async {
    await DBHelper.deletePatient(id);
    loadPatients();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Patient deleted successfully')),
    );
  }
  Future<void> confirmDeletePatient(Patient patient) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Patient'),
          content: Text(
            'Are you sure you want to delete ${patient.name} record?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await deletePatient(patient.id!);
    }
  }
  List<Patient> get filteredPatients {
    final query = searchController.text.toLowerCase().trim();

    return patients.where((patient) {
      final matchesSearch = query.isEmpty ||
          patient.name.toLowerCase().contains(query) ||
          patient.disease.toLowerCase().contains(query) ||
          patient.phone.toLowerCase().contains(query) ||
          patient.visitDate.toLowerCase().contains(query);

      final matchesGender = selectedGenderFilter == 'All' ||
          patient.gender.toLowerCase() == selectedGenderFilter.toLowerCase();

      return matchesSearch && matchesGender;
    }).toList();
  }

  String todayDate() {
    return DateTime.now().toString().substring(0, 10);
  }

  Future<void> openAddPatientScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddPatientScreen(),
      ),
    );

    loadPatients();
  }
  void showGenderFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filter by Gender'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: const Text('All'),
                value: 'All',
                groupValue: selectedGenderFilter,
                onChanged: (value) {
                  setState(() {
                    selectedGenderFilter = value!;
                  });
                  Navigator.pop(context);
                },
              ),
              RadioListTile<String>(
                title: const Text('Male'),
                value: 'Male',
                groupValue: selectedGenderFilter,
                onChanged: (value) {
                  setState(() {
                    selectedGenderFilter = value!;
                  });
                  Navigator.pop(context);
                },
              ),
              RadioListTile<String>(
                title: const Text('Female'),
                value: 'Female',
                groupValue: selectedGenderFilter,
                onChanged: (value) {
                  setState(() {
                    selectedGenderFilter = value!;
                  });
                  Navigator.pop(context);
                },
              ),
              RadioListTile<String>(
                title: const Text('Other'),
                value: 'Other',
                groupValue: selectedGenderFilter,
                onChanged: (value) {
                  setState(() {
                    selectedGenderFilter = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget tabButton(String title, int index) {
    final bool active = selectedTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedTab = index;
          });
        },
        child: Container(
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? const Color(0xffdccbff) : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              color: Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  Widget statCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      height: 61,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xfff7e8ee),
            Color(0xffded1ff),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.14),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xffe7b6a9),
            child: Icon(
              icon,
              color: const Color(0xff1d1b4f),
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xff1d1b4f),
            ),
          ),
        ],
      ),
    );
  }

  Widget recentActivityCard() {
    final recentPatients = patients.take(3).toList();

    return Container(
      height: 205,
      decoration: BoxDecoration(
        color: const Color(0xfffff8ff),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xffc79d9d)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Colored top bar
            Container(
              width: double.infinity,
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.centerLeft,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xffd09a8c),
                    Color(0xfff0d6d0),
                  ],
                ),
              ),
              child: const Text(
                'Recent Activity',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),

            // Body area
            Expanded(
              child: recentPatients.isEmpty
                  ? const Center(
                child: Text(
                  'No recent activity',
                  style: TextStyle(fontSize: 14),
                ),
              )
                  : Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 8),
                child: ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recentPatients.length,
                  itemBuilder: (context, index) {
                    final patient = recentPatients[index];

                    return SizedBox(
                      height: 45,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              const CircleAvatar(
                                radius: 7,
                                backgroundColor: Color(0xffb98585),
                              ),
                              if (index != recentPatients.length - 1)
                                Container(
                                  width: 2,
                                  height: 30,
                                  color: const Color(0xffb98585),
                                ),
                            ],
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              'New Record for ${patient.name}\n${patient.visitDate}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                height: 1.25,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget dashboardSection() {
    final totalPatients = patients.length.toString();

    final todaysVisits = patients
        .where((patient) => patient.visitDate == todayDate())
        .length
        .toString();

    final newCases = patients
        .where((patient) => patient.visitDate == todayDate())
        .length
        .toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dashboard Overview',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 14),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: recentActivityCard(),
            ),

            const SizedBox(width: 12),

            Expanded(
              flex: 5,
              child: Column(
                children: [
                  statCard(
                    title: 'Total Patients',
                    value: totalPatients,
                    icon: Icons.monitor_heart,
                  ),

                  statCard(
                    title: 'Scheduled Visits',
                    value: todaysVisits,
                    icon: Icons.calendar_month,
                  ),

                  statCard(
                    title: 'New Cases',
                    value: newCases,
                    icon: Icons.lightbulb,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget searchSection() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xffeadcff),
              borderRadius: BorderRadius.circular(28),
            ),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {});
              },
              decoration: const InputDecoration(
                hintText: 'Search patient...',
                border: InputBorder.none,
                icon: Icon(
                  Icons.search,
                  color: Color(0xff1d1b4f),
                  size: 28,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: showGenderFilterDialog,
          child: Container(
            height: 52,
            width: 52,
            decoration: const BoxDecoration(
              color: Color(0xffeadcff),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.filter_alt_outlined,
              color: Color(0xff1d1b4f),
              size: 28,
            ),
          ),
        ),
      ],
    );
  }

  Widget patientCard(Patient patient, int index) {
    final List<IconData> icons = [
      Icons.person,
      Icons.person,
      Icons.psychology,
    ];

    final icon = icons[index % icons.length];

    return GestureDetector(
      onTap: () async {
        await DBHelper.markPatientAsRecent(patient.id!);

        await loadPatients();

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PatientDetailScreen(patient: patient),
          ),
        );

        loadPatients();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xfffff8ff),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xffd1a8a8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 7,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xffe3d7ff),
              child: Icon(
                icon,
                color: const Color(0xff1d1b4f),
                size: 30,
              ),
            ),
            const SizedBox(width: 18),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient.name,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (patient.disease.trim().isNotEmpty)
                    Text(
                      'Disease: ${patient.disease}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15),
                    ),
                  Text(
                    'Date: ${patient.visitDate}',
                    style: const TextStyle(fontSize: 15),
                  ),
                ],
              ),
            ),

            IconButton(
              icon: const Icon(
                Icons.delete,
                color: Colors.grey,
                size: 26,
              ),
              onPressed: () {
                confirmDeletePatient(patient);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget patientListSection() {
    final data = filteredPatients;

    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 60),
        child: Center(
          child: Text(
            'No patient record found',
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }

    return Column(
      children: List.generate(data.length, (index) {
        return patientCard(data[index], index);
      }),
    );
  }

  Widget activitySection() {
    if (patients.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 60),
        child: Center(
          child: Text(
            'No activity found',
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }

    return Column(
      children: patients.map((patient) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xfffff8ff),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xffd1a8a8)),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xffe3d7ff),
                child: Icon(
                  Icons.history,
                  color: Color(0xff1d1b4f),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Record added for ${patient.name}\nDate: ${patient.visitDate}',
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xfffff8ff),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'Clinic Patient Records',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 22),

              Container(
                height: 46,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xffb9a7c9)),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: [
                    tabButton('Overview', 0),
                    tabButton('List', 1),
                    tabButton('Activity', 2),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              if (selectedTab == 0) ...[
                dashboardSection(),
                const SizedBox(height: 24),
                searchSection(),
                const SizedBox(height: 20),
                patientListSection(),
              ],

              if (selectedTab == 1) ...[
                searchSection(),
                const SizedBox(height: 20),
                patientListSection(),
              ],

              if (selectedTab == 2) ...[
                const Text(
                  'Recent Activity',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 18),
                activitySection(),
              ],
            ],
          ),
        ),
      ),

      floatingActionButton: GestureDetector(
        onTap: openAddPatientScreen,
        child: Container(
          height: 64,
          width: MediaQuery.of(context).size.width * 0.68,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xffcabdff),
                Color(0xffffd1d1),
                Color(0xffd99a89),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.22),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              Text(
                'Add New Record',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(
                Icons.add,
                size: 32,
                color: Color(0xff1d1b4f),
              ),
            ],
          ),
        ),
      ),
    );
  }
}