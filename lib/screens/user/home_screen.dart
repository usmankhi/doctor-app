import 'package:flutter/material.dart';
import '../../services/firebase_service.dart';
import '../../models/doctor.dart';
import 'doctor_detail_screen.dart';
import 'my_appointments_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _service = FirebaseService();
  String selectedSpecialty = 'All';
  List<String> specialties = ['All'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF0F4FF),
      body: SafeArea(
        child: Column(
          children: [
            
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF1565C0),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Good Day 👋',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 13)),
                          SizedBox(height: 2),
                          Text('Find a Doctor',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      IconButton(
                        icon: Icon(Icons.logout, color: Colors.white),
                        onPressed: () async {
                          await _service.logout();
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  // Search bar
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: Colors.grey, size: 20),
                        SizedBox(width: 8),
                        Text('Search doctors, specialties...',
                            style: TextStyle(color: Colors.grey, fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: StreamBuilder<List<Doctor>>(
                stream: _service.getApprovedDoctors(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(child: Text('No doctors available'));
                  }

                  List<Doctor> doctors = snapshot.data!;

                  
                  List<String> allSpecialties = ['All'];
                  for (var d in doctors) {
                    if (!allSpecialties.contains(d.specialty)) {
                      allSpecialties.add(d.specialty);
                    }
                  }

                  
                  List<Doctor> filtered = selectedSpecialty == 'All'
                      ? doctors
                      : doctors
                          .where((d) => d.specialty == selectedSpecialty)
                          .toList();

                  return Column(
                    children: [
                      
                      Container(
                        height: 48,
                        color: Color(0xFF1565C0),
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          itemCount: allSpecialties.length,
                          itemBuilder: (context, index) {
                            bool isSelected =
                                selectedSpecialty == allSpecialties[index];
                            return GestureDetector(
                              onTap: () => setState(() =>
                                  selectedSpecialty = allSpecialties[index]),
                              child: Container(
                                margin: EdgeInsets.only(right: 8),
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  allSpecialties[index],
                                  style: TextStyle(
                                    color: isSelected
                                        ? Color(0xFF1565C0)
                                        : Colors.white,
                                    fontSize: 12,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                    
                      Expanded(
                        child: ListView.builder(
                          padding: EdgeInsets.all(16),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            Doctor doctor = filtered[index];
                            return GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      DoctorDetailScreen(doctor: doctor),
                                ),
                              ),
                              child: Container(
                                margin: EdgeInsets.only(bottom: 14),
                                padding: EdgeInsets.all(14),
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
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        color: Color(0xFFE3F2FD),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(Icons.person,
                                          size: 28,
                                          color: Color(0xFF1565C0)),
                                    ),
                                    SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Dr. ${doctor.name.replaceAll("Dr. ", "").replaceAll("Dr ", "")}',
                                            style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold),
                                          ),
                                          SizedBox(height: 3),
                                          Text(doctor.specialty,
                                              style: TextStyle(
                                                  color: Color(0xFF1565C0),
                                                  fontSize: 13)),
                                          SizedBox(height: 3),
                                          Text('${doctor.experience}',
                                              style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 12)),
                                          SizedBox(height: 6),
                                          Row(
                                            children: [
                                              if (doctor.rating > 0) ...[
                                                Icon(Icons.star,
                                                    color: Colors.amber,
                                                    size: 14),
                                                Text(' ${doctor.rating}',
                                                    style: TextStyle(
                                                        fontSize: 12)),
                                                SizedBox(width: 8),
                                              ],
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 8, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: doctor.isAvailable
                                                      ? Colors.green.shade50
                                                      : Colors.red.shade50,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  doctor.isAvailable
                                                      ? 'Available'
                                                      : 'Unavailable',
                                                  style: TextStyle(
                                                    color: doctor.isAvailable
                                                        ? Colors.green
                                                        : Colors.red,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(Icons.chevron_right,
                                        color: Colors.grey),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: Color(0xFF1565C0),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => MyAppointmentsScreen()));
          }
        },
        items: [
          BottomNavigationBarItem(
              icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today), label: 'Appointments'),
        ],
      ),
    );
  }
}