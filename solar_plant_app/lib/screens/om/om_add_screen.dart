import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:solar_plant_app/screens/om/om_list_screen.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

class CreateTicketSheet extends StatefulWidget {
  final Function(OmTicket) onSubmit;
  const CreateTicketSheet({super.key, required this.onSubmit});

  @override
  State<CreateTicketSheet> createState() => _CreateTicketSheetState();
}

class _CreateTicketSheetState extends State<CreateTicketSheet> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _permitCtrl = TextEditingController();
  final _actionCtrl = TextEditingController();

  TicketType _type = TicketType.cm;
  String _plant = 'Helios';

  final List<String> _plants = ['Helios', 'Meridian', 'HNDS'];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locationCtrl.dispose();
    _permitCtrl.dispose();
    _actionCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_titleCtrl.text.trim().isEmpty) return;

    final plantColor = _plant == 'Helios'
        ? AppColors.helios
        : _plant == 'Meridian'
            ? AppColors.meridian
            : AppColors.hnds;

    final ticket = OmTicket(
      id: 'TKT-${DateTime.now().millisecondsSinceEpoch % 10000}',
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      permitNumber: _permitCtrl.text.trim(),
      actionTaken: _actionCtrl.text.trim(),
      type: _type,
      status: TicketStatus.open,
      plant: _plant,
      plantColor: plantColor,
      createdAt: DateTime.now(),
    );

    widget.onSubmit(ticket);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Text('New Ticket', style: AppTextStyles.headingMedium(context)),
            const SizedBox(height: 20),

            // Type selector
            Text('Type', style: AppTextStyles.labelText(context)),
            const SizedBox(height: 8),
            Row(
              children: TicketType.values.map((t) {
                final isSelected = t == _type;
                final label =
                    t == TicketType.cm ? 'CM' : t == TicketType.pm ? 'PM' : 'General';
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _type = t),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder),
                        ),
                      ),
                      child: Text(
                        label,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isSelected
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
            const SizedBox(height: 16),

            // Plant selector
            Text('Plant', style: AppTextStyles.labelText(context)),
            const SizedBox(height: 8),
            Row(
              children: _plants.map((p) {
                final isSelected = p == _plant;
                final color = p == 'Helios'
                    ? AppColors.helios
                    : p == 'Meridian'
                        ? AppColors.meridian
                        : AppColors.hnds;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _plant = p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            // ignore: deprecated_member_use
                            ? color.withOpacity(0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? color
                              : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            p,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? color
                                  : (isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Fields
            _Field(label: 'Title', controller: _titleCtrl,
                hint: 'e.g. Inverter trip on string 4', isDark: isDark),
            const SizedBox(height: 12),
            _Field(label: 'Permit Number', controller: _permitCtrl,
                hint: 'PTW-2024-XXX', isDark: isDark),
            const SizedBox(height: 12),
            _Field(label: 'Location', controller: _locationCtrl,
                hint: 'e.g. Inverter Room 2', isDark: isDark),
            const SizedBox(height: 12),
            _Field(label: 'Description', controller: _descCtrl,
                hint: 'Describe the issue...', maxLines: 3, isDark: isDark),
            const SizedBox(height: 12),
            _Field(label: 'Action Taken', controller: _actionCtrl,
                hint: 'What was done to resolve...', maxLines: 3, isDark: isDark),
            const SizedBox(height: 24),

            // Submit
            SizedBox(
              width: double.infinity,
              child: GestureDetector(
                onTap: _submit,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      'Create Ticket',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final int maxLines;
  final bool isDark;

  const _Field({
    required this.label,
    required this.hint,
    required this.controller,
    required this.isDark,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelText(context)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: AppTextStyles.bodyMedium(context).copyWith(
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.bodySmall(context),
          ),
        ),
      ],
    );
  }
}