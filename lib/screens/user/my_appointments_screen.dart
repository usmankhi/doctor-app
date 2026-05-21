import 'package:flutter/material.dart';
import '../../services/firebase_service.dart';
import '../../models/appointment.dart';

class MyAppointmentsScreen extends StatefulWidget {
  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  final FirebaseService _service = FirebaseService();
  String selectedFilter = 'All';

  bool isDatePassed(String dateStr) {
    try {
      List<String> parts = dateStr.split('/');
      DateTime aptDate = DateTime(
        int.parse(parts[2]),
        int.parse(parts[1]),
        int.parse(parts[0]),
      );
      return DateTime.now().isAfter(aptDate);
    } catch (e) {
      return false;
    }
  }

  void showRatingDialog(Appointment apt) {
    double selectedRating = 0;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Rate Dr. ${apt.doctorName}',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('How was your experience?',
                  style: TextStyle(color: Colors.grey)),
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () =>
                        setDialogState(() => selectedRating = index + 1.0),
                    child: Icon(
                      index < selectedRating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 36,
                    ),
                  );
                }),
              ),
              SizedBox(height: 8),
              Text(
                selectedRating == 0
                    ? 'Tap to rate'
                    : '${selectedRating.toInt()} / 5',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: selectedRating == 0
                  ? null
                  : () async {
                      await _service.rateDoctor(
                          apt.id, apt.doctorId, selectedRating);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Rating submitted!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF1565C0),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('Submit',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String userId = _service.getCurrentUser()!.uid;

    return Scaffold(
      backgroundColor: Color(0xFFF0F4FF),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              color: Color(0xFF1565C0),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      SizedBox(width: 12),
                      Text('My Appointments',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                  SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', 'Pending', 'Confirmed', 'Cancelled']
                          .map((filter) {
                        bool isSelected = selectedFilter == filter;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => selectedFilter = filter),
                          child: Container(
                            margin: EdgeInsets.only(right: 8),
                            padding: EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              filter,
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
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<List<Appointment>>(
                stream: _service.getUserAppointments(userId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.calendar_today,
                              size: 70, color: Colors.grey.shade300),
                          SizedBox(height: 16),
                          Text('No appointments yet',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 16)),
                        ],
                      ),
                    );
                  }

                  List<Appointment> appointments = snapshot.data!;
                  List<Appointment> filtered = selectedFilter == 'All'
                      ? appointments
                      : appointments
                          .where((a) =>
                              a.status.toLowerCase() ==
                              selectedFilter.toLowerCase())
                          .toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Text(
                          'No ${selectedFilter.toLowerCase()} appointments',
                          style: TextStyle(color: Colors.grey)),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      Appointment apt = filtered[index];
                      Color statusColor = apt.status == 'confirmed'
                          ? Colors.green
                          : apt.status == 'cancelled'
                              ? Colors.red
                              : Colors.orange;

                      bool canRate = apt.status == 'confirmed' &&
                          isDatePassed(apt.date) &&
                          !apt.rated;

                      return Container(
                        margin: EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border(
                            left: BorderSide(color: statusColor, width: 4),
                          ),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black12,
                                blurRadius: 8,
                                offset: Offset(0, 2)),
                          ],
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(14),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: Color(0xFFE3F2FD),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(Icons.person,
                                            color: Color(0xFF1565C0),
                                            size: 22),
                                      ),
                                      SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(apt.doctorName,
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14)),
                                          SizedBox(height: 2),
                                          Row(
                                            children: [
                                              Icon(Icons.calendar_today,
                                                  size: 11,
                                                  color: Colors.grey),
                                              SizedBox(width: 3),
                                              Text(apt.date,
                                                  style: TextStyle(
                                                      color: Colors.grey,
                                                      fontSize: 11)),
                                              SizedBox(width: 8),
                                              Icon(Icons.access_time,
                                                  size: 11,
                                                  color: Colors.grey),
                                              SizedBox(width: 3),
                                              Text(apt.time,
                                                  style: TextStyle(
                                                      color: Colors.grey,
                                                      fontSize: 11)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      apt.status.toUpperCase(),
                                      style: TextStyle(
                                          color: statusColor,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              if (apt.rated) ...[
                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.star,
                                        color: Colors.amber, size: 14),
                                    SizedBox(width: 4),
                                    Text('You rated this appointment',
                                        style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 11)),
                                  ],
                                ),
                              ],
                              if (canRate) ...[
                                SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        showRatingDialog(apt),
                                    icon: Icon(Icons.star_outline,
                                        color: Color(0xFF1565C0), size: 16),
                                    label: Text('Rate your experience',
                                        style: TextStyle(
                                            color: Color(0xFF1565C0),
                                            fontSize: 13)),
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(
                                          color: Color(0xFF1565C0)),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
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