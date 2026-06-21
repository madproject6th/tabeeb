
class DoctorModel {
  final String id;
  final String name;
  final String specialization;
  final String hospital;
  final double rating;
  final int reviewCount;
  final int experienceYears;
  final int onlineFee;
  final int inPersonFee;
  final String imageUrl;
  final String imageSemanticLabel;
  final String about;
  final Map<String, List<String>> slots; // Day -> List of slots
  final bool isAvailableOnline;
  final bool isAvailableInPerson;
  final String education;
  final Map<String, String> schedule;

  const DoctorModel({
    required this.id,
    required this.name,
    required this.specialization,
    required this.hospital,
    required this.rating,
    required this.reviewCount,
    required this.experienceYears,
    required this.onlineFee,
    required this.inPersonFee,
    required this.imageUrl,
    required this.imageSemanticLabel,
    required this.about,
    required this.slots,
    required this.isAvailableOnline,
    required this.isAvailableInPerson,
    required this.education,
    required this.schedule,
  });

  factory DoctorModel.fromMap(Map<String, dynamic> map) {
    Map<String, List<String>> parsedSlots = {};
    if (map['slots'] != null) {
      (map['slots'] as Map<String, dynamic>).forEach((key, value) {
        parsedSlots[key] = List<String>.from(value ?? []);
      });
    } else {
      final defaultSlots = ['09:00 AM', '10:00 AM', '11:00 AM', '02:00 PM', '03:00 PM', '04:00 PM'];
      parsedSlots = {
        'Monday': defaultSlots,
        'Tuesday': defaultSlots,
        'Wednesday': defaultSlots,
        'Thursday': defaultSlots,
        'Friday': defaultSlots,
        'Saturday': [],
        'Sunday': [],
      };
    }

    return DoctorModel(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? 'Doctor').toString(),
      specialization: (map['specialization'] ?? 'Specialist').toString(),
      hospital: (map['hospital'] ?? 'Hospital').toString(),
      rating: (map['rating'] ?? 5.0).toDouble(),
      reviewCount: (map['reviewCount'] ?? 0).toInt(),
      experienceYears: (map['experienceYears'] ?? 0).toInt(),
      onlineFee: (map['onlineFee'] ?? 0).toInt(),
      inPersonFee: (map['inPersonFee'] ?? 0).toInt(),
      imageUrl: (map['imageUrl'] ?? '').toString(),
      imageSemanticLabel: (map['imageSemanticLabel'] ?? 'Doctor photo').toString(),
      about: (map['about'] ?? '').toString(),
      slots: parsedSlots,
      isAvailableOnline: map['isAvailableOnline'] ?? false,
      isAvailableInPerson: map['isAvailableInPerson'] ?? true,
      education: (map['education'] ?? '').toString(),
      schedule: Map<String, String>.from(map['schedule'] ?? {
        'Monday': '09:00 AM - 05:00 PM',
        'Tuesday': '09:00 AM - 05:00 PM',
        'Wednesday': '09:00 AM - 05:00 PM',
        'Thursday': '09:00 AM - 05:00 PM',
        'Friday': '09:00 AM - 12:00 PM',
        'Saturday': 'Closed',
        'Sunday': 'Closed',
      }),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'specialization': specialization,
    'hospital': hospital,
    'rating': rating,
    'reviewCount': reviewCount,
    'experienceYears': experienceYears,
    'onlineFee': onlineFee,
    'inPersonFee': inPersonFee,
    'imageUrl': imageUrl,
    'imageSemanticLabel': imageSemanticLabel,
    'about': about,
    'slots': slots,
    'isAvailableOnline': isAvailableOnline,
    'isAvailableInPerson': isAvailableInPerson,
    'education': education,
    'schedule': schedule,
  };
}
