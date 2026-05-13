import 'package:flutter/material.dart';
import '../../services/firebase_service.dart';
import '../../models/appointment.dart';

class ManageAppointmentsScreen extends StatelessWidget {
  final FirebaseService _service = FirebaseService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FF),
      appBar: AppBar(
        title: Text('Manage Appointments'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<List<Appointment>>(
        stream: _service.getAllAppointments(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No appointments yet'));
          }
          List<Appointment> appointments = snapshot.data!;
          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              Appointment apt = appointments[index];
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(apt.doctorName,
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold)),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: apt.status == 'confirmed'
                                ? Colors.green.shade100
                                : apt.status == 'cancelled'
                                    ? Colors.red.shade100
                                    : Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            apt.status.toUpperCase(),
                            style: TextStyle(
                              color: apt.status == 'confirmed'
                                  ? Colors.green
                                  : apt.status == 'cancelled'
                                      ? Colors.red
                                      : Colors.orange,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text('Patient: ${apt.userName}',
                        style: TextStyle(color: Colors.grey)),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.calendar_today,
                            size: 14, color: Colors.grey),
                        SizedBox(width: 6),
                        Text(apt.date,
                            style: TextStyle(color: Colors.grey)),
                        SizedBox(width: 16),
                        Icon(Icons.access_time,
                            size: 14, color: Colors.grey),
                        SizedBox(width: 6),
                        Text(apt.time,
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                    SizedBox(height: 12),
                    // Status buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: apt.status == 'confirmed'
                                ? null
                                : () async {
                                    await _service
                                        .updateAppointmentStatus(
                                            apt.id, 'confirmed');
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(8)),
                            ),
                            child: Text('Confirm',
                                style:
                                    TextStyle(color: Colors.white)),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: apt.status == 'cancelled'
                                ? null
                                : () async {
                                    await _service
                                        .updateAppointmentStatus(
                                            apt.id, 'cancelled');
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(8)),
                            ),
                            child: Text('Cancel',
                                style:
                                    TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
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