class CampusEvent {
  final int id;
  final String title;
  final String description;
  final String location;
  final DateTime? date;
  final String timeStart;
  final String timeEnd;
  final String category;
  final String status;
  final int capacity;
  final bool isFree;
  final String? contactEmail;
  final DateTime? registrationDeadline;
  final int rsvpCount;
  final int seatsAvailable;
  final bool isFull;
  final String organizerName;

  const CampusEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    this.date,
    required this.timeStart,
    required this.timeEnd,
    required this.category,
    required this.status,
    required this.capacity,
    required this.isFree,
    this.contactEmail,
    this.registrationDeadline,
    required this.rsvpCount,
    required this.seatsAvailable,
    required this.isFull,
    required this.organizerName,
  });

  factory CampusEvent.fromJson(Map<String, dynamic> json) {
    final organizer = json['organizer'] as Map<String, dynamic>?;
    final capacity = (json['capacity'] as num?)?.toInt() ?? 0;
    final rsvpCount = (json['rsvp_count'] as num?)?.toInt() ?? 0;
    final seatsAvailable =
        (json['seats_available'] as num?)?.toInt() ?? (capacity - rsvpCount).clamp(0, capacity);

    return CampusEvent(
      id: (json['id'] as num).toInt(),
      title: (json['title'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      location: (json['location'] ?? '') as String,
      date: json['date'] != null ? DateTime.tryParse(json['date'].toString()) : null,
      timeStart: (json['time_start'] ?? '') as String,
      timeEnd: (json['time_end'] ?? '') as String,
      category: (json['category'] ?? 'General') as String,
      status: (json['status'] ?? 'upcoming') as String,
      capacity: capacity,
      isFree: json['is_free'] == true || json['is_free'] == 1,
      contactEmail: json['contact_email'] as String?,
      registrationDeadline: json['registration_deadline'] != null
          ? DateTime.tryParse(json['registration_deadline'].toString())
          : null,
      rsvpCount: rsvpCount,
      seatsAvailable: seatsAvailable,
      isFull: json['is_full'] == true || json['is_full'] == 1 || seatsAvailable <= 0,
      organizerName: (organizer?['name'] ?? 'Campus Organizer') as String,
    );
  }

  CampusEvent copyWith({
    int? rsvpCount,
    int? seatsAvailable,
    bool? isFull,
  }) {
    return CampusEvent(
      id: id,
      title: title,
      description: description,
      location: location,
      date: date,
      timeStart: timeStart,
      timeEnd: timeEnd,
      category: category,
      status: status,
      capacity: capacity,
      isFree: isFree,
      contactEmail: contactEmail,
      registrationDeadline: registrationDeadline,
      rsvpCount: rsvpCount ?? this.rsvpCount,
      seatsAvailable: seatsAvailable ?? this.seatsAvailable,
      isFull: isFull ?? this.isFull,
      organizerName: organizerName,
    );
  }
}
