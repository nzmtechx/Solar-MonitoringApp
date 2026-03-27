// lib/screens/om/om_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:solar_plant_app/screens/om/om_add_screen.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

// ─── Models ────────────────────────────────────────────────────────
enum TicketType { cm, pm, general }
enum TicketStatus { open, resolved }

class OmTicket {
  final String id;
  final String title;
  final String description;
  final String location;
  final String permitNumber;
  final String actionTaken;
  final TicketType type;
  final TicketStatus status;
  final String plant;
  final Color plantColor;
  final DateTime createdAt;

  const OmTicket({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.permitNumber,
    required this.actionTaken,
    required this.type,
    required this.status,
    required this.plant,
    required this.plantColor,
    required this.createdAt,
  });

  OmTicket copyWith({TicketStatus? status}) => OmTicket(
        id: id,
        title: title,
        description: description,
        location: location,
        permitNumber: permitNumber,
        actionTaken: actionTaken,
        type: type,
        status: status ?? this.status,
        plant: plant,
        plantColor: plantColor,
        createdAt: createdAt,
      );
}

// ─── Provider ──────────────────────────────────────────────────────
final omTicketsProvider =
    StateNotifierProvider<OmTicketsNotifier, List<OmTicket>>((ref) {
  return OmTicketsNotifier();
});

class OmTicketsNotifier extends StateNotifier<List<OmTicket>> {
  OmTicketsNotifier() : super(_mockTickets);

  void addTicket(OmTicket ticket) {
    state = [ticket, ...state];
  }

  void toggleStatus(String id) {
    state = state.map((t) {
      if (t.id == id) {
        return t.copyWith(
          status: t.status == TicketStatus.open
              ? TicketStatus.resolved
              : TicketStatus.open,
        );
      }
      return t;
    }).toList();
  }
}

final _mockTickets = [
  OmTicket(
    id: 'TKT-2024',
    title: 'Overcurrent Alarm — Inverter 3',
    description:
        'Overcurrent protection triggered on inverter 3. Unit tripped automatically. Visual inspection done, pending part replacement.',
    location: 'Inverter Room 3',
    permitNumber: 'PTW-2024-089',
    actionTaken: 'Visual inspection done, pending part replacement.',
    type: TicketType.cm,
    status: TicketStatus.open,
    plant: 'HNDS',
    plantColor: AppColors.hnds,
    createdAt: DateTime(2026, 3, 25, 8, 42),
  ),
  OmTicket(
    id: 'TKT-2023',
    title: 'Faulty PCB Card — String 7',
    description:
        'PCB card on string combiner 7 replaced. System restored to normal operation.',
    location: 'String Combiner Box 7',
    permitNumber: 'PTW-2024-088',
    actionTaken: 'PCB card replaced. Post-maintenance reading confirmed stable.',
    type: TicketType.cm,
    status: TicketStatus.resolved,
    plant: 'Meridian',
    plantColor: AppColors.meridian,
    createdAt: DateTime(2026, 3, 25, 7, 15),
  ),
  OmTicket(
    id: 'TKT-2022',
    title: 'Monthly Panel Cleaning',
    description:
        'Scheduled cleaning of all PV modules completed. Dust accumulation was high.',
    location: 'All Arrays',
    permitNumber: 'PTW-2024-087',
    actionTaken: 'All panels cleaned. Efficiency improvement expected.',
    type: TicketType.pm,
    status: TicketStatus.resolved,
    plant: 'Helios',
    plantColor: AppColors.helios,
    createdAt: DateTime(2026, 3, 25, 6, 0),
  ),
  OmTicket(
    id: 'TKT-2021',
    title: 'Communication Loss — SCADA',
    description:
        'Temporary SCADA communication loss due to network switch failure.',
    location: 'Control Room',
    permitNumber: 'PTW-2024-086',
    actionTaken: 'Switch replaced and data sync restored.',
    type: TicketType.general,
    status: TicketStatus.resolved,
    plant: 'Helios',
    plantColor: AppColors.helios,
    createdAt: DateTime(2026, 3, 24, 14, 30),
  ),
];

// ─── Filter Options ────────────────────────────────────────────────
enum OmFilter { all, cm, pm, general, open, resolved }

// ─── Screen ────────────────────────────────────────────────────────
class OmListScreen extends ConsumerStatefulWidget {
  const OmListScreen({super.key});

  @override
  ConsumerState<OmListScreen> createState() => _OmListScreenState();
}

class _OmListScreenState extends ConsumerState<OmListScreen> {
  OmFilter _selectedFilter = OmFilter.all;

  List<OmTicket> _applyFilter(List<OmTicket> tickets) {
    switch (_selectedFilter) {
      case OmFilter.cm:
        return tickets.where((t) => t.type == TicketType.cm).toList();
      case OmFilter.pm:
        return tickets.where((t) => t.type == TicketType.pm).toList();
      case OmFilter.general:
        return tickets.where((t) => t.type == TicketType.general).toList();
      case OmFilter.open:
        return tickets.where((t) => t.status == TicketStatus.open).toList();
      case OmFilter.resolved:
        return tickets.where((t) => t.status == TicketStatus.resolved).toList();
      case OmFilter.all:
        return tickets;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tickets = ref.watch(omTicketsProvider);
    final filtered = _applyFilter(tickets);

    // Group by date
    final Map<String, List<OmTicket>> grouped = {};
    for (final t in filtered) {
      final key = _dateLabel(t.createdAt);
      grouped.putIfAbsent(key, () => []).add(t);
    }

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('O&M Tickets',
                      style: AppTextStyles.headingLarge(context)),
                  _NewTicketButton(isDark: isDark),
                ],
              ),
            ),

            // ── Filter Chips ─────────────────────────────────────
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: OmFilter.values.map((f) {
                  final isActive = f == _selectedFilter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedFilter = f),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isActive
                                ? AppColors.primary
                                : (isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder),
                          ),
                        ),
                        child: Text(
                          _filterLabel(f),
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isActive
                                ? Colors.white
                                : (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 14),

            // ── Ticket List ──────────────────────────────────────
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text('No tickets found',
                          style: AppTextStyles.bodyMedium(context)),
                    )
                  : ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: grouped.entries.map((entry) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 8, top: 4),
                              child: Text(
                                entry.key,
                                style: AppTextStyles.labelText(context),
                              ),
                            ),
                            ...entry.value.map(
                              (ticket) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _TicketCard(
                                  ticket: ticket,
                                  isDark: isDark,
                                  onToggle: () => ref
                                      .read(omTicketsProvider.notifier)
                                      .toggleStatus(ticket.id),
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _filterLabel(OmFilter f) {
    switch (f) {
      case OmFilter.all: return 'All';
      case OmFilter.cm: return 'CM';
      case OmFilter.pm: return 'PM';
      case OmFilter.general: return 'General';
      case OmFilter.open: return 'Open';
      case OmFilter.resolved: return 'Resolved';
    }
  }

  String _dateLabel(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(date).inDays;
    if (diff == 0) return 'Today — ${_fmt(dt)}';
    if (diff == 1) return 'Yesterday — ${_fmt(dt)}';
    return _fmt(dt);
  }

  String _fmt(DateTime dt) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}

// ─── New Ticket Button ─────────────────────────────────────────────
class _NewTicketButton extends ConsumerWidget {
  final bool isDark;
  const _NewTicketButton({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => CreateTicketSheet(
          onSubmit: (ticket) =>
              ref.read(omTicketsProvider.notifier).addTicket(ticket),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.add, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              'New Ticket',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Ticket Card ───────────────────────────────────────────────────
class _TicketCard extends StatelessWidget {
  final OmTicket ticket;
  final bool isDark;
  final VoidCallback onToggle;

  const _TicketCard({
    required this.ticket,
    required this.isDark,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _TypeBadge(type: ticket.type),
                  const SizedBox(width: 8),
                  Text(
                    '#${ticket.id}',
                    style: AppTextStyles.caption(context),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onToggle,
                child: _StatusBadge(status: ticket.status),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Title
          Text(ticket.title, style: AppTextStyles.headingSmall(context)),
          const SizedBox(height: 4),

          // Description
          Text(
            ticket.description,
            style: AppTextStyles.bodySmall(context),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),

          // Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: ticket.plantColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(ticket.plant,
                      style: AppTextStyles.caption(context)),
                ],
              ),
              Text(
                _timeLabel(ticket.createdAt),
                style: AppTextStyles.caption(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _timeLabel(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(dt.year, dt.month, dt.day);
    if (today == date) {
      // ignore: unused_local_variable
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      final ampm = dt.hour < 12 ? 'AM' : 'PM';
      final hour = dt.hour > 12 ? dt.hour - 12 : dt.hour;
      return '$hour:$m $ampm';
    }
    return '${dt.day} Mar';
  }
}

class _TypeBadge extends StatelessWidget {
  final TicketType type;
  const _TypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color bg;
    Color fg;
    String label;

    switch (type) {
      case TicketType.cm:
        label = 'CM';
        bg = isDark
            ? AppColors.error.withOpacity(0.2)
            : AppColors.error.withOpacity(0.1);
        fg = AppColors.error;
        break;
      case TicketType.pm:
        label = 'PM';
        bg = isDark
            ? AppColors.primary.withOpacity(0.2)
            : AppColors.primary.withOpacity(0.1);
        fg = AppColors.primary;
        break;
      case TicketType.general:
        label = 'General';
        bg = isDark
            ? AppColors.darkBorder
            : const Color(0xFFF3F4F6);
        fg = isDark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final TicketStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isOpen = status == TicketStatus.open;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isOpen
            ? AppColors.warning.withOpacity(isDark ? 0.2 : 0.12)
            : AppColors.success.withOpacity(isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        isOpen ? 'Open' : 'Resolved',
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: isOpen ? AppColors.warning : AppColors.success,
        ),
      ),
    );
  }
}