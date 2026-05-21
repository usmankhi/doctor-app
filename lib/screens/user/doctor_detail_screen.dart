import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import 'booking_screen.dart';

class DoctorDetailScreen extends StatelessWidget {
  final Doctor doctor;
  DoctorDetailScreen({required this.doctor});

  String get cleanName =>
      doctor.name.replaceAll("Dr. ", "").replaceAll("Dr ", "");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF0F4FF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Color(0xFF1565C0),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Icon(Icons.arrow_back, color: Colors.white),
                          ),
                          SizedBox(width: 12),
                          Text('Doctor Detail',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white.withOpacity(0.5), width: 3),
                      ),
                      child: Icon(Icons.person, size: 40, color: Colors.white),
                    ),
                    SizedBox(height: 12),
                    Text('Dr. $cleanName',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text(doctor.specialty,
                        style: TextStyle(
                            color: Colors.white70, fontSize: 14)),
                    SizedBox(height: 20),
                  ],
                ),
              ),

              
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16),
                transform: Matrix4.translationValues(0, -20, 0),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 4)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statItem(doctor.experience, 'Experience'),
                    Container(width: 1, height: 40, color: Colors.grey.shade200),
                    _statItem(
                        doctor.rating > 0 ? '${doctor.rating}⭐' : 'N/A',
                        'Rating'),
                    Container(width: 1, height: 40, color: Colors.grey.shade200),
                    _statItem(
                        doctor.isAvailable ? 'Available' : 'Unavailable',
                        'Status',
                        color: doctor.isAvailable ? Colors.green : Colors.red),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children: [
                    
                    Container(
                      width: double.infinity,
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Available Days',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold)),
                          SizedBox(height: 12),
                          doctor.availableDays.isEmpty
                              ? Text('No schedule set yet',
                                  style: TextStyle(color: Colors.grey))
                              : Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
                                  ].map((short) {
                                    Map<String, String> map = {
                                      'Mon': 'Monday',
                                      'Tue': 'Tuesday',
                                      'Wed': 'Wednesday',
                                      'Thu': 'Thursday',
                                      'Fri': 'Friday',
                                      'Sat': 'Saturday',
                                      'Sun': 'Sunday',
                                    };
                                    bool isAvailable = doctor.availableDays
                                        .contains(map[short]);
                                    return Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 7),
                                      decoration: BoxDecoration(
                                        color: isAvailable
                                            ? Color(0xFF1565C0)
                                            : Color(0xFFF0F4FF),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(short,
                                          style: TextStyle(
                                              color: isAvailable
                                                  ? Colors.white
                                                  : Colors.grey,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500)),
                                    );
                                  }).toList(),
                                ),
                        ],
                      ),
                    ),
                    SizedBox(height: 14),

                
                    Container(
                      width: double.infinity,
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
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Color(0xFFE3F2FD),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.access_time,
                                color: Color(0xFF1565C0), size: 22),
                          ),
                          SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Working Hours',
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold)),
                              SizedBox(height: 4),
                              Text(
                                doctor.availableDays.isEmpty
                                    ? 'Not set'
                                    : '${doctor.startTime} — ${doctor.endTime}',
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 13),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),

                    
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: doctor.isAvailable &&
                                doctor.availableDays.isNotEmpty
                            ? () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        BookingScreen(doctor: doctor),
                                  ),
                                )
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF1565C0),
                          disabledBackgroundColor: Colors.grey.shade300,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          elevation: 2,
                        ),
                        child: Text(
                          doctor.availableDays.isEmpty
                              ? 'Schedule Not Set'
                              : !doctor.isAvailable
                                  ? 'Not Available'
                                  : 'Book Appointment',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statItem(String value, String label, {Color? color}) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color ?? Color(0xFF1565C0))),
        SizedBox(height: 4),
        Text(label,
            style: TextStyle(color: Colors.grey, fontSize: 11)),
      ],
    );
  }
}