import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../bookings/domain/entities/booking.dart';
import '../../../bookings/presentation/providers/booking_provider.dart';
import '../../../catalog/domain/entities/service_listing.dart';
import '../../../catalog/presentation/providers/catalog_provider.dart';
import '../../../catalog/presentation/widgets/service_card.dart';

/// Book a visit: pick a day, a time slot and the address.
class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key, required this.serviceId});

  final String serviceId;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  /// Bookable hours: 8 AM … 7 PM.
  static const _slotHours = [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19];

  /// How many days ahead a customer can book from the day strip.
  static const _daysAhead = 21;

  final _formKey = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _notes = TextEditingController();

  late DateTime _day = _today.add(const Duration(days: 1));
  int? _hour = 10;
  bool _submitting = false;

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime _at(DateTime day, int hour) =>
      DateTime(day.year, day.month, day.day, hour);

  /// A slot can be booked if it starts at least 30 minutes from now.
  bool _isAvailable(DateTime day, int hour) => _at(day, hour)
      .isAfter(DateTime.now().add(const Duration(minutes: 30)));

  @override
  void dispose() {
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _selectDay(DateTime day) {
    setState(() {
      _day = day;
      // Drop the time if it is no longer possible on the new day.
      if (_hour != null && !_isAvailable(day, _hour!)) _hour = null;
    });
  }

  Future<void> _submit(ServiceListing service) async {
    if (!_formKey.currentState!.validate()) return;
    if (_hour == null) {
      showAppSnack(context, 'Please pick a time for the visit.', isError: true);
      return;
    }
    final user = context.read<AuthProvider>().user!;
    final bookings = context.read<BookingProvider>();

    final booking = Booking(
      id: '',
      serviceId: service.id,
      serviceTitle: service.title,
      categoryIconKey: service.categoryIconKey,
      customerId: user.uid,
      customerName: user.name,
      providerId: service.providerId,
      providerName: service.providerName,
      scheduledAt: _at(_day, _hour!),
      address: _address.text.trim(),
      notes: _notes.text.trim(),
      price: service.price,
    );

    setState(() => _submitting = true);
    final ok = await runWithFeedback(
      context,
      () => bookings.create(booking),
      successMessage: 'Request sent! The provider will respond soon.',
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) context.go(AppRoutes.bookings);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final service = catalog.serviceById(widget.serviceId);
    void back() => context.popOrGo(AppRoutes.explore);

    if (service == null) {
      return AppPage(
        onBack: back,
        title: 'Book a visit',
        children: [
          if (catalog.isLoading)
            const SkeletonList()
          else
            const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Service unavailable',
              message: 'This service can no longer be booked.',
            ),
        ],
      );
    }

    final days = List.generate(
      _daysAhead,
      (i) => _today.add(Duration(days: i)),
    );

    return AppPage(
      onBack: back,
      title: 'Book a visit',
      subtitle: 'Choose when and where you need help.',
      bottomBar: AppButton.primary(
        label: 'Request booking',
        icon: Icons.send_rounded,
        loading: _submitting,
        onPressed: () => _submit(service),
      ),
      children: [
        _ServiceSummary(service: service),

        // ---- Day ----
        const SectionHeader('Day'),
        SizedBox(
          height: MediaQuery.textScalerOf(context).scale(84),
          child: EdgeToEdge(
            builder: (context, padding) => ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: padding,
              itemCount: days.length,
              separatorBuilder: (_, _) => const Gap(Space.xs),
              itemBuilder: (context, i) => _DayChip(
                day: days[i],
                selected: DateUtils.isSameDay(days[i], _day),
                onTap: () => _selectDay(days[i]),
              ),
            ),
          ),
        ),

        // ---- Time ----
        const SectionHeader('Time'),
        _TimeSlots(
          hours: _slotHours,
          selected: _hour,
          isAvailable: (hour) => _isAvailable(_day, hour),
          onSelected: (hour) => setState(() => _hour = hour),
        ),

        // ---- Address & notes ----
        const SectionHeader('Details'),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Service address',
                controller: _address,
                hint: 'House, street, area',
                icon: Icons.place_outlined,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.fullStreetAddress],
                validator: (v) => Validators.required(v, 'Address'),
              ),
              AppTextField(
                label: 'Describe the problem (optional)',
                controller: _notes,
                hint: 'e.g. Kitchen tap is leaking',
                icon: Icons.notes_rounded,
                maxLines: 3,
                maxLength: 300,
                textCapitalization: TextCapitalization.sentences,
              ),
            ],
          ),
        ),

        // ---- Summary ----
        AppCard(
          color: AppColors.primarySoft,
          child: Column(
            children: [
              _SummaryRow(
                label: 'When',
                value: _hour == null
                    ? 'Pick a time'
                    : Formatters.friendlyDateTime(_at(_day, _hour!)),
              ),
              const Gap(Space.xs),
              _SummaryRow(
                label: 'Estimated price',
                value: Formatters.price(service.price),
              ),
            ],
          ),
        ),
        const Gap(Space.sm),
        const InfoBanner(
          'Nothing is charged now. The provider confirms the request and '
          'the final price depends on the job.',
          icon: Icons.shield_outlined,
          tone: Tone.success,
        ),
      ],
    );
  }
}

class _ServiceSummary extends StatelessWidget {
  const _ServiceSummary({required this.service});

  final ServiceListing service;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          ServiceThumbnail(style: CategoryStyle.of(service.categoryIconKey), size: 52),
          const Gap(Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.subtitle,
                ),
                Text('by ${service.providerName}', style: AppText.caption),
                const Gap(Space.xxs),
                Text(Formatters.price(service.price), style: AppText.price),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One day in the horizontal day strip: "Mon / 12 / Dec".
class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isToday = DateUtils.isSameDay(day, DateTime.now());
    final foreground = selected ? Colors.white : AppColors.ink;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.md),
          child: SizedBox(
            width: 62,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isToday ? 'Today' : DateFormat.E().format(day), // Mon
                  style: AppText.caption.copyWith(
                    fontSize: 11.5,
                    color: selected ? Colors.white70 : AppColors.muted,
                  ),
                ),
                Text('${day.day}', style: AppText.title.copyWith(color: foreground)),
                Text(
                  DateFormat.MMM().format(day), // Dec
                  style: AppText.caption.copyWith(
                    fontSize: 11.5,
                    color: selected ? Colors.white70 : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Grid of hourly time slots. Past slots are disabled.
class _TimeSlots extends StatelessWidget {
  const _TimeSlots({
    required this.hours,
    required this.selected,
    required this.isAvailable,
    required this.onSelected,
  });

  final List<int> hours;
  final int? selected;
  final bool Function(int hour) isAvailable;
  final ValueChanged<int> onSelected;

  String _label(int hour) {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '$h:00 ${hour < 12 ? 'AM' : 'PM'}';
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 340 ? 3 : 4;
        final width = (constraints.maxWidth - Space.xs * (columns - 1)) / columns;
        return Wrap(
          spacing: Space.xs,
          runSpacing: Space.xs,
          children: [
            for (final hour in hours)
              SizedBox(
                width: width,
                child: _SlotChip(
                  label: _label(hour),
                  selected: hour == selected,
                  enabled: isAvailable(hour),
                  onTap: () => onSelected(hour),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color foreground;
    if (!enabled) {
      background = AppColors.surfaceMuted;
      foreground = AppColors.muted.withValues(alpha: 0.6);
    } else if (selected) {
      background = AppColors.primary;
      foreground = Colors.white;
    } else {
      background = AppColors.surface;
      foreground = AppColors.ink;
    }
    return Semantics(
      selected: selected,
      enabled: enabled,
      button: true,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.sm),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(Radii.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(label, style: AppText.label.copyWith(color: foreground)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: AppText.caption.copyWith(color: AppColors.body)),
        ),
        const Gap(Space.sm),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppText.bodyStrong,
          ),
        ),
      ],
    );
  }
}
