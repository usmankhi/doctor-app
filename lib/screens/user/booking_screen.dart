import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/doctor.dart';
import '../../models/appointment.dart';
import '../../services/firebase_service.dart';

class BookingScreen extends StatefulWidget {
  final Doctor doctor;
  BookingScreen({required this.doctor});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final FirebaseService _service = FirebaseService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  DateTime? selectedDate;
  String? selectedTime;
  List<String> availableSlots = [];
  bool loadingSlots = false;
  bool booking = false;

  String get cleanName =>
      widget.doctor.name.replaceAll("Dr. ", "").replaceAll("Dr ", "");

  List<String> generateSlots(String start, String end) {
    List<String> allTimes = [
      '08:00 AM', '08:30 AM', '09:00 AM', '09:30 AM',
      '10:00 AM', '10:30 AM', '11:00 AM', '11:30 AM',
      '12:00 PM', '12:30 PM', '01:00 PM', '01:30 PM',
      '02:00 PM', '02:30 PM', '03:00 PM', '03:30 PM',
      '04:00 PM', '04:30 PM', '05:00 PM', '05:30 PM',
      '06:00 PM', '06:30 PM', '07:00 PM',
    ];
    int startIdx = allTimes.indexOf(start);
    int endIdx = allTimes.indexOf(end);
    if (startIdx == -1 || endIdx == -1) return [];
    return allTimes.sublist(startIdx, endIdx);
  }

  bool isDayAvailable(DateTime date) {
    List<String> days = [
      'Monday', 'Tuesday', 'Wednesday',
      'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    String dayName = days[date.weekday - 1];
    return widget.doctor.availableDays.contains(dayName);
  }

  void onDateSelected(DateTime date) async {
    if (!isDayAvailable(date)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Doctor is not available on this day'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() {
      selectedDate = date;
      selectedTime = null;
      loadingSlots = true;
    });

    String dateStr = '${date.day}/${date.month}/${date.year}';
    List<Appointment> booked = await _service.getBookedAppointments(
        widget.doctor.id, dateStr);
    List<String> bookedTimes = booked.map((a) => a.time).toList();
    List<String> allSlots =
        generateSlots(widget.doctor.startTime, widget.doctor.endTime);
    List<String> free =
        allSlots.where((s) => !bookedTimes.contains(s)).toList();

    setState(() {
      availableSlots = free;
      loadingSlots = false;
    });
  }

  void bookAppointment() async {
    if (selectedDate == null || selectedTime == null) return;
    setState(() => booking = true);

    User? user = _service.getCurrentUser();
    DocumentSnapshot userDoc =
        await _firestore.collection('users').doc(user!.uid).get();

    String dateStr =
        '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}';

    Appointment appointment = Appointment(
      id: '',
      doctorId: widget.doctor.id,
      doctorName: widget.doctor.name,
      userId: user.uid,
      userName: userDoc['name'],
      date: dateStr,
      time: selectedTime!,
      status: 'pending',
    );

    await _service.bookAppointment(appointment);
    setState(() => booking = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Appointment booked successfully!'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context);
  }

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
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      SizedBox(width: 12),
                      Text('Book Appointment',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                  SizedBox(height: 14),
                  // Doctor mini card
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.person,
                              color: Colors.white, size: 24),
                        ),
                        SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Dr. $cleanName',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                            Text(widget.doctor.specialty,
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 12)),
                            Text(
                              widget.doctor.availableDays.isEmpty
                                  ? 'No schedule'
                                  : widget.doctor.availableDays
                                      .map((d) => d.substring(0, 3))
                                      .join(', '),
                              style: TextStyle(
                                  color: Colors.white60, fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: widget.doctor.availableDays.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.warning_amber,
                              size: 60, color: Colors.orange),
                          SizedBox(height: 16),
                          Text('Doctor has not set schedule yet',
                              style: TextStyle(
                                  color: Colors.grey, fontSize: 16)),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Select Date',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                          SizedBox(height: 12),

                          
                          Container(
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
                            child: CalendarDatePicker(
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now(),
                              lastDate:
                                  DateTime.now().add(Duration(days: 30)),
                              onDateChanged: onDateSelected,
                            ),
                          ),

                          if (selectedDate != null) ...[
                            SizedBox(height: 8),
                            if (!isDayAvailable(selectedDate!))
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.red),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.block, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Doctor not available on this day',
                                        style:
                                            TextStyle(color: Colors.red)),
                                  ],
                                ),
                              ),
                          ],

                          if (selectedDate != null &&
                              isDayAvailable(selectedDate!)) ...[
                            SizedBox(height: 20),
                            Text('Available Slots',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            SizedBox(height: 12),
                            loadingSlots
                                ? Center(
                                    child: CircularProgressIndicator())
                                : availableSlots.isEmpty
                                    ? Container(
                                        padding: EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade50,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Center(
                                            child: Text(
                                                'No slots available',
                                                style: TextStyle(
                                                    color: Colors.red))),
                                      )
                                    : GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 3,
                                          crossAxisSpacing: 8,
                                          mainAxisSpacing: 8,
                                          childAspectRatio: 2.4,
                                        ),
                                        itemCount: availableSlots.length,
                                        itemBuilder: (context, index) {
                                          String time =
                                              availableSlots[index];
                                          bool isSelected =
                                              selectedTime == time;
                                          return GestureDetector(
                                            onTap: () => setState(
                                                () => selectedTime = time),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: isSelected
                                                    ? Color(0xFF1565C0)
                                                    : Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        10),
                                                border: Border.all(
                                                    color: Color(0xFF1565C0)),
                                                boxShadow: [
                                                  BoxShadow(
                                                      color: Colors.black12,
                                                      blurRadius: 4,
                                                      offset: Offset(0, 2)),
                                                ],
                                              ),
                                              child: Center(
                                                child: Text(
                                                  time,
                                                  style: TextStyle(
                                                    color: isSelected
                                                        ? Colors.white
                                                        : Color(0xFF1565C0),
                                                    fontSize: 11,
                                                    fontWeight:
                                                        FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                            SizedBox(height: 24),
                            if (selectedTime != null)
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: booking ? null : bookAppointment,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color(0xFF1565C0),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                    elevation: 2,
                                  ),
                                  child: booking
                                      ? CircularProgressIndicator(
                                          color: Colors.white)
                                      : Text('Confirm Booking',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white)),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}