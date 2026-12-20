import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/pdf/mudi_pdf_generator.dart';
import '../../../core/pdf/pdf_saver.dart';
import '../../../core/storage/local_repository.dart';
import '../../../core/theme/mudi_logo.dart';
import '../../../core/theme/mudi_theme.dart';
import '../../../core/widgets/apple_ui.dart';
import '../domain/ticket.dart';
import 'ticket_editor_screen.dart';

class TicketsListScreen extends StatefulWidget {
  const TicketsListScreen({super.key, required this.repo});

  final LocalRepository repo;

  @override
  State<TicketsListScreen> createState() => _TicketsListScreenState();
}

class _TicketsListScreenState extends State<TicketsListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<Ticket> _tickets = [];
  String _search = '';
  TicketStatus? _statusFilter;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _tickets = widget.repo.loadTickets();
    });
  }

  List<Ticket> get _filtered {
    return _tickets.where((t) {
      final matchesStatus =
          _statusFilter == null || t.status == _statusFilter;
      final q = _search.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          t.folio.toLowerCase().contains(q) ||
          t.clientName.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  Future<void> _openEditor([Ticket? ticket]) async {
    final saved = await Navigator.of(context).push<bool>(
      applePageRoute(
        TicketEditorScreen(
          repo: widget.repo,
          initialTicket: ticket,
        ),
      ),
    );
    if (saved == true) {
      _reload();
    }
  }

  Future<void> _duplicateTicket(Ticket source) async {
    final now = DateTime.now();
    final folio = await widget.repo.nextFolio();
    final copy = source.copyWith(
      id: widget.repo.newId(),
      folio: folio,
      status: TicketStatus.borrador,
      issueDate: now,
      validUntil: now.add(const Duration(days: 15)),
      createdAt: now,
      updatedAt: now,
      syncStatus: 'pending',
    );
    await widget.repo.upsertTicket(copy);
    _reload();
    if (mounted) {
      showAppleToast(
        context,
        'Duplicado como ${copy.folio}',
        icon: CupertinoIcons.doc_on_doc_fill,
      );
    }
  }

  Future<void> _confirmDelete(Ticket ticket) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Eliminar cotización'),
        content: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '¿Desea eliminar ${ticket.folio}? Esta acción no se puede deshacer.',
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.repo.deleteTicket(ticket.id);
      _reload();
      if (mounted) {
        showAppleToast(
          context,
          'Cotización ${ticket.folio} eliminada',
          icon: CupertinoIcons.trash_fill,
        );
      }
    }
  }

  Future<void> _savePdf(Ticket ticket) async {
    final brand = widget.repo.loadBrandSettings();
    final bytes = await MudiPdfGenerator.build(ticket, brand);
    final savedPath =
        await PdfSaver.saveToDownloads(bytes, '${ticket.folio}.pdf');
    if (mounted) {
      showAppleToast(
        context,
        'PDF guardado en: $savedPath',
        icon: CupertinoIcons.arrow_down_doc_fill,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    final totalQuoted = _tickets.fold<double>(0, (sum, t) => sum + t.total);
    final inFollowUp = _tickets
        .where((t) =>
            t.status == TicketStatus.cotizado ||
            t.status == TicketStatus.enProceso)
        .length;
    final approvedTickets = _tickets.where((t) =>
        t.status == TicketStatus.aprobado || t.status == TicketStatus.cerrado);
    final approvedCount = approvedTickets.length;
    final approvedAmount =
        approvedTickets.fold<double>(0, (sum, t) => sum + t.total);

    return Scaffold(
      backgroundColor: MudiColors.canvas,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 700;
            final hPad = isWide ? 28.0 : 16.0;
            final countLabel = _tickets.length == 1
                ? '1 cotización registrada'
                : '${_tickets.length} cotizaciones registradas';

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                hPad,
                isWide ? 28 : 18,
                hPad,
                isWide ? 36 : 110,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Encabezado Large Title estilo Apple
                      AppleFadeSlideIn(
                        durationMs: 280,
                        offsetY: 10,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (constraints.maxWidth < 820) ...[
                              const MudiIsotipo(size: 32),
                              const SizedBox(width: 12),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tickets y Cotizaciones',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall
                                        ?.copyWith(
                                          fontSize: isWide ? 28 : 22,
                                        ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    countLabel,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            ApplePillButton(
                              label: isWide ? 'Nueva cotización' : 'Nueva',
                              icon: CupertinoIcons.plus,
                              onPressed: () => _openEditor(),
                              compact: !isWide,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Tarjetas Bento de resumen
                      if (isWide)
                        Row(
                          children: [
                            Expanded(
                              child: AppleFadeSlideIn(
                                delayMs: 40,
                                child: _BentoMetricCard(
                                  label: 'TOTAL COTIZADO',
                                  icon: CupertinoIcons.chart_bar_fill,
                                  iconColor: MudiColors.teal,
                                  valueWidget: AppleAnimatedCurrency(
                                    value: totalQuoted,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  subtitle: 'Acumulado MXN',
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: AppleFadeSlideIn(
                                delayMs: 90,
                                child: _BentoMetricCard(
                                  label: 'EN SEGUIMIENTO',
                                  icon: CupertinoIcons.clock_fill,
                                  iconColor: MudiColors.lavender,
                                  valueWidget: Text(
                                    '$inFollowUp',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  subtitle: 'Cotizadas o en proceso',
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: AppleFadeSlideIn(
                                delayMs: 140,
                                child: _BentoMetricCard(
                                  label: 'APROBADAS / CERRADAS',
                                  icon: CupertinoIcons.check_mark_circled_solid,
                                  iconColor: MudiColors.skyBlue,
                                  valueWidget: Text(
                                    '$approvedCount',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  subtitleWidget: AppleAnimatedCurrency(
                                    value: approvedAmount,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        AppleFadeSlideIn(
                          delayMs: 40,
                          child: _BentoMetricCard(
                            label: 'TOTAL COTIZADO',
                            icon: CupertinoIcons.chart_bar_fill,
                            iconColor: MudiColors.teal,
                            valueWidget: AppleAnimatedCurrency(
                              value: totalQuoted,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            subtitle:
                                '$inFollowUp en seguimiento · $approvedCount aprobadas/cerradas',
                          ),
                        ),
                      const SizedBox(height: 22),

                      // Búsqueda y filtro segmentado
                      AppleFadeSlideIn(
                        delayMs: 160,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: MudiColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: MudiColors.hairline,
                                  width: 0.7,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: MudiColors.shadowLight,
                                    blurRadius: 10,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: TextField(
                                controller: _searchCtrl,
                                onChanged: (v) => setState(() => _search = v),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.transparent,
                                  hintText: 'Buscar por folio o cliente...',
                                  prefixIcon: const Icon(
                                    CupertinoIcons.search,
                                    size: 18,
                                    color: MudiColors.textTertiary,
                                  ),
                                  suffixIcon: _search.isNotEmpty
                                      ? IconButton(
                                          tooltip: 'Limpiar búsqueda',
                                          icon: const Icon(
                                            CupertinoIcons.clear_circled_solid,
                                            size: 17,
                                            color: MudiColors.textTertiary,
                                          ),
                                          onPressed: () {
                                            _searchCtrl.clear();
                                            setState(() => _search = '');
                                          },
                                        )
                                      : null,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(
                                      color: MudiColors.teal,
                                      width: 1.3,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            AppleSegmentedFilter(
                              selected: _statusFilter,
                              onChanged: (v) =>
                                  setState(() => _statusFilter = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Listado de cotizaciones o estado vacío
                      if (items.isEmpty)
                        AppleFadeSlideIn(
                          delayMs: 200,
                          child: AppleCard(
                            hoverLift: false,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 48,
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const MudiIsotipo(size: 48),
                                  const SizedBox(height: 16),
                                  Text(
                                    _tickets.isEmpty
                                        ? 'Aún no hay cotizaciones'
                                        : 'Sin resultados',
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _tickets.isEmpty
                                        ? 'Crea tu primera cotización MUDI y descárgala en PDF.'
                                        : 'Prueba con otro folio, cliente o estado.',
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  if (_tickets.isEmpty) ...[
                                    const SizedBox(height: 20),
                                    ApplePillButton(
                                      label: 'Crear primera cotización',
                                      icon: CupertinoIcons.plus,
                                      onPressed: () => _openEditor(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        ...List.generate(items.length, (index) {
                          final ticket = items[index];
                          final delay = (index * 45).clamp(0, 260);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: AppleFadeSlideIn(
                              key: ValueKey(ticket.id),
                              delayMs: delay,
                              child: _TicketRowCard(
                                ticket: ticket,
                                isWide: isWide,
                                onTap: () => _openEditor(ticket),
                                onSavePdf: () => _savePdf(ticket),
                                onDuplicate: () => _duplicateTicket(ticket),
                                onDelete: () => _confirmDelete(ticket),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BentoMetricCard extends StatelessWidget {
  const _BentoMetricCard({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.valueWidget,
    this.subtitle,
    this.subtitleWidget,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final Widget valueWidget;
  final String? subtitle;
  final Widget? subtitleWidget;

  @override
  Widget build(BuildContext context) {
    return AppleCard(
      hoverLift: false,
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                valueWidget,
                const SizedBox(height: 3),
                if (subtitleWidget != null)
                  subtitleWidget!
                else if (subtitle != null)
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketRowCard extends StatelessWidget {
  const _TicketRowCard({
    required this.ticket,
    required this.isWide,
    required this.onTap,
    required this.onSavePdf,
    required this.onDuplicate,
    required this.onDelete,
  });

  final Ticket ticket;
  final bool isWide;
  final VoidCallback onTap;
  final VoidCallback onSavePdf;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final sColor = statusColor(ticket.status);
    final clientLabel =
        ticket.clientName.isEmpty ? 'Cliente general' : ticket.clientName;

    return AppleCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Column(
        children: [
          Row(
            children: [
              // Squircle de estado
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: sColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  CupertinoIcons.doc_text_fill,
                  size: 20,
                  color: sColor,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clientLabel,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          ticket.folio,
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: MudiColors.tealDeep,
                                    fontSize: 11.5,
                                  ),
                        ),
                        Text(
                          '·  ${formatSpanishShortDate(ticket.issueDate)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        AppleStatusPill(status: ticket.status),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AppleAnimatedCurrency(
                    value: ticket.total,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                  ),
                  Text(
                    'MXN',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
              if (isWide) ...[
                const SizedBox(width: 16),
                AppleIconCircleButton(
                  icon: CupertinoIcons.arrow_down_doc,
                  tooltip: 'Guardar PDF',
                  color: MudiColors.teal,
                  hoverBg: MudiColors.tealSoft,
                  onPressed: onSavePdf,
                ),
                const SizedBox(width: 6),
                AppleIconCircleButton(
                  icon: CupertinoIcons.doc_on_doc,
                  tooltip: 'Duplicar',
                  onPressed: onDuplicate,
                ),
                const SizedBox(width: 6),
                AppleIconCircleButton(
                  icon: CupertinoIcons.trash,
                  tooltip: 'Eliminar',
                  color: MudiColors.danger,
                  hoverBg: MudiColors.danger.withValues(alpha: 0.12),
                  onPressed: onDelete,
                ),
              ],
            ],
          ),
          if (!isWide) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppleIconCircleButton(
                  icon: CupertinoIcons.arrow_down_doc,
                  tooltip: 'Guardar PDF',
                  color: MudiColors.teal,
                  hoverBg: MudiColors.tealSoft,
                  size: 34,
                  onPressed: onSavePdf,
                ),
                const SizedBox(width: 8),
                AppleIconCircleButton(
                  icon: CupertinoIcons.doc_on_doc,
                  tooltip: 'Duplicar',
                  size: 34,
                  onPressed: onDuplicate,
                ),
                const SizedBox(width: 8),
                AppleIconCircleButton(
                  icon: CupertinoIcons.trash,
                  tooltip: 'Eliminar',
                  color: MudiColors.danger,
                  hoverBg: MudiColors.danger.withValues(alpha: 0.12),
                  size: 34,
                  onPressed: onDelete,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
