import '../../../shared/widgets/summit_host/ef_rsvp_badge.dart';

class GuestItem {
  const GuestItem({
    required this.initials,
    required this.name,
    required this.groupLabel,
    required this.status,
    this.avatarColor,
    this.isVip = false,
  });

  final String initials;
  final String name;
  final String groupLabel;
  final EfRsvpStatus status;
  final int? avatarColor;
  final bool isVip;
}

const defaultGuests = [
  GuestItem(
    initials: 'JD',
    name: 'Jane Doe',
    groupLabel: 'VIP',
    status: EfRsvpStatus.confirmed,
    avatarColor: 0xFF5B6CF9,
    isVip: true,
  ),
  GuestItem(
    initials: 'MK',
    name: 'Marcus King',
    groupLabel: 'Speaker',
    status: EfRsvpStatus.pending,
    avatarColor: 0xFF34343D,
  ),
  GuestItem(
    initials: 'SL',
    name: 'Sarah Lewis',
    groupLabel: 'General',
    status: EfRsvpStatus.declined,
    avatarColor: 0xFF2A2A32,
  ),
  GuestItem(
    initials: 'RT',
    name: 'Robert Thompson',
    groupLabel: 'Executive',
    status: EfRsvpStatus.confirmed,
    avatarColor: 0xFF5B6CF9,
  ),
  GuestItem(
    initials: 'AW',
    name: 'Alice Wong',
    groupLabel: 'VIP',
    status: EfRsvpStatus.pending,
    avatarColor: 0xFF34343D,
  ),
  GuestItem(
    initials: 'JL',
    name: 'James Logan',
    groupLabel: 'General',
    status: EfRsvpStatus.confirmed,
    avatarColor: 0xFF2A2A32,
  ),
];

const guestGroupFilters = ['All', 'VIP', 'Speakers', 'Executives'];
