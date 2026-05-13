import 'package:flutter/material.dart';
import '../../services/firebase_service.dart';
import '../../models/doctor.dart';

class ManageDoctorsScreen extends StatefulWidget {
  @override
  State<ManageDoctorsScreen> createState() => _ManageDoctorsScreenState();
}

class _ManageDoctorsScreenState extends State<ManageDoctorsScreen> {
  final FirebaseService _service = FirebaseService();
  final nameController = TextEditingController();
  final specialtyController = TextEditingController();
  final experienceController = TextEditingController();
  final ratingController = TextEditingController();

  void showAddDoctorDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Add Doctor'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Doctor Name',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: specialtyController,
                decoration: InputDecoration(
                  labelText: 'Specialty',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: experienceController,
                decoration: InputDecoration(
                  labelText: 'Experience (e.g. 5 years)',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: ratingController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Rating (e.g. 4.5)',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Doctor doctor = Doctor(
                id: '',
                name: nameController.text.trim(),
                specialty: specialtyController.text.trim(),
                experience: experienceController.text.trim(),
                image: '',
                rating: double.tryParse(ratingController.text) ?? 0.0,
                isAvailable: true,
              );
              await _service.addDoctor(doctor);
              nameController.clear();
              specialtyController.clear();
              experienceController.clear();
              ratingController.clear();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue),
            child: Text('Add', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FF),
      appBar: AppBar(
        title: Text('Manage Doctors'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddDoctorDialog,
        backgroundColor: Colors.blue,
        child: Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<List<Doctor>>(
        stream: _service.getDoctors(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No doctors added yet'));
          }
          List<Doctor> doctors = snapshot.data!;
          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: doctors.length,
            itemBuilder: (context, index) {
              Doctor doctor = doctors[index];
              return Container(
                margin: EdgeInsets.only(bottom: 16),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 2)),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.blue.shade100,
                      child: Icon(Icons.person, color: Colors.blue),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(doctor.name,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15)),
                          Text(doctor.specialty,
                              style: TextStyle(
                                  color: Colors.blue, fontSize: 13)),
                          Text('${doctor.experience} • ⭐ ${doctor.rating}',
                              style: TextStyle(
                                  color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        await _service.deleteDoctor(doctor.id);
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}