import '../models/api_models.dart';

/// Sample corporate & business events (Delhi NCR) for map + discover demo.
abstract final class DemoEvents {
  static final List<EventSummary> catalog = [
    _e(
      id: 'demo-1',
      title: 'India SaaS Leadership Summit 2026',
      category: 'Conference',
      minPrice: 4999,
      venueName: 'India Habitat Centre',
      address: 'Lodhi Road, New Delhi',
      lat: 28.5899,
      lng: 77.2290,
      startDaysFromNow: 3,
      speakers: ['Rajesh Iyer', 'Priya Menon'],
      offer: 'Early bird · 15% off',
    ),
    _e(
      id: 'demo-2',
      title: 'HR Tech & People Summit | Gurugram',
      category: 'Conference',
      minPrice: 3499,
      venueName: 'DLF Cyber Hub Convention',
      address: 'DLF Cyber City, Gurugram',
      lat: 28.4950,
      lng: 77.0890,
      startDaysFromNow: 5,
      speakers: ['Anita Sharma', 'David Chen'],
      offer: 'Corporate delegate rate',
    ),
    _e(
      id: 'demo-3',
      title: 'Enterprise AI Product Launch',
      category: 'Product Launch',
      minPrice: 0,
      venueName: 'Yashobhoomi Convention Centre',
      address: 'Dwarka, Delhi NCR',
      lat: 28.5524,
      lng: 77.0590,
      startDaysFromNow: 6,
      speakers: ['Meera Tech Leadership'],
      multiple: true,
    ),
    _e(
      id: 'demo-4',
      title: 'Annual Sales Kickoff FY26',
      category: 'Offsite',
      minPrice: 0,
      venueName: 'The Leela Ambience',
      address: 'Gurugram',
      lat: 28.4810,
      lng: 77.0950,
      startDaysFromNow: 7,
      speakers: ['Chief Revenue Officer'],
      offer: 'Invite only',
    ),
    _e(
      id: 'demo-5',
      title: 'FinTech Compliance & Risk Workshop',
      category: 'Workshop',
      minPrice: 8999,
      venueName: 'Worldmark Aerocity',
      address: 'Aerocity, New Delhi',
      lat: 28.5562,
      lng: 77.1200,
      startDaysFromNow: 4,
      speakers: ['Compliance Institute'],
    ),
    _e(
      id: 'demo-6',
      title: 'CXO Networking Evening — B2B Leaders',
      category: 'Networking',
      minPrice: 2499,
      venueName: 'Roseate House',
      address: 'Aerocity, New Delhi',
      lat: 28.5510,
      lng: 77.1180,
      startDaysFromNow: 2,
      speakers: ['Industry Council'],
    ),
    _e(
      id: 'demo-7',
      title: 'Leadership Offsite: Strategy & Culture',
      category: 'Offsite',
      minPrice: 12500,
      venueName: 'Manesar Retreat Campus',
      address: 'Manesar, Haryana',
      lat: 28.3670,
      lng: 76.9400,
      startDaysFromNow: 10,
      speakers: ['Executive Coaches Collective'],
      multiple: true,
    ),
    _e(
      id: 'demo-8',
      title: 'Company Town Hall — Q4 Business Review',
      category: 'Town Hall',
      isFree: true,
      venueName: 'Corporate HQ Auditorium',
      address: 'Noida Sector 62',
      lat: 28.6289,
      lng: 77.3649,
      startDaysFromNow: 1,
      speakers: ['CEO', 'CFO'],
    ),
  ];

  static EventSummary? byId(String id) {
    for (final e in catalog) {
      if (e.id == id) return e;
    }
    return null;
  }

  static EventSummary _e({
    required String id,
    required String title,
    required String category,
    double? minPrice,
    bool isFree = false,
    required String venueName,
    required String address,
    required double lat,
    required double lng,
    required int startDaysFromNow,
    List<String> speakers = const [],
    String? offer,
    bool multiple = false,
  }) {
    final start = DateTime.now().add(Duration(days: startDaysFromNow, hours: 9));
    return EventSummary(
      id: id,
      title: title,
      status: 'PUBLISHED',
      description:
          '$title — a corporate program on Summit. Register delegates, manage RSVPs, and check in with your digital pass.',
      startAt: start,
      endAt: start.add(const Duration(hours: 8)),
      category: category,
      minPrice: isFree ? 0 : minPrice,
      isFree: isFree,
      offerText: offer,
      multipleDates: multiple,
      artists: speakers,
      inviteToken: 'summit-demo-$id',
      venue: {
        'name': venueName,
        'address': address,
        'lat': lat,
        'lng': lng,
      },
      coverImageUrl: 'assets/images/events/$id.jpg',
    );
  }
}
