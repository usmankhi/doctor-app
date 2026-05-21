import 'package:flutter/material.dart';
import '../../services/firebase_service.dart';
import '../../models/doctor.dart';

class ManageDoctorsScreen extends StatelessWidget {
  final FirebaseService _service = FirebaseService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF0F4FF),
      body: SafeArea(
        child: Column(
          children: [
            
            Container(
              padding: EdgeInsets.all(16),
              color: Color(0xFF1565C0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  SizedBox(width: 12),
                  Text('Manage Doctors',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),

            Expanded(
              child: StreamBuilder<List<Doctor>>(
                stream: _service.getAllDoctors(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.medical_services_outlined,
                              size: 70, color: Colors.grey.shade300),
                          SizedBox(height: 16),
                          Text('No doctors yet',
                              style: TextStyle(
                                  color: Colors.grey, fontSize: 16)),
                        ],
                      ),
                    );
                  }

                  List<Doctor> doctors = snapshot.data!;
                  return ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: doctors.length,
                    itemBuilder: (context, index) {
                      Doctor doctor = doctors[index];
                      String cleanName = doctor.name
                          .replaceAll("Dr. ", "")
                          .replaceAll("Dr ", "");

                      Color statusColor = doctor.status == 'approved'
                          ? Colors.green
                          : doctor.status == 'rejected'
                              ? Colors.red
                              : Colors.orange;

                      return Container(
                        margin: EdgeInsets.only(bottom: 14),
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
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: doctor.status == 'approved'
                                    ? Color(0xFFE3F2FD)
                                    : doctor.status == 'rejected'
                                        ? Colors.red.shade50
                                        : Colors.orange.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.person,
                                  color: doctor.status == 'approved'
                                      ? Color(0xFF1565C0)
                                      : doctor.status == 'rejected'
                                          ? Colors.red
                                          : Colors.orange,
                                  size: 26),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Dr. $cleanName',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15)),
                                  SizedBox(height: 2),
                                  Text(doctor.specialty,
                                      style: TextStyle(
                                          color: Color(0xFF1565C0),
                                          fontSize: 13)),
                                  SizedBox(height: 2),
                                  Text(
                                      '${doctor.experience}${doctor.rating > 0 ? ' • ⭐ ${doctor.rating}' : ''}',
                                      style: TextStyle(
                                          color: Colors.grey, fontSize: 12)),
                                  SizedBox(height: 6),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      doctor.status.toUpperCase(),
                                      style: TextStyle(
                                          color: statusColor,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: Text('Delete Doctor'),
                                    content: Text(
                                        'Are you sure you want to delete Dr. $cleanName?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context),
                                        child: Text('Cancel'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () async {
                                          await _service
                                              .deleteDoctor(doctor.id);
                                          Navigator.pop(context);
                                        },
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red),
                                        child: Text('Delete',
                                            style: TextStyle(
                                                color: Colors.white)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}