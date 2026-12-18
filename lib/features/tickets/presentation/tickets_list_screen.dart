import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/pdf/mudi_pdf_generator.dart';
import '../../../core/pdf/pdf_saver.dart';
import '../../../core/storage/local_repository.dart';
import '../../../core/theme/mudi_theme.dart';
import '../domain/ticket.dart';
import 'ticket_editor_screen.dart';

class TicketsListScreen extends StatefulWidget {
  const TicketsListScreen({super.key, required this.repo});

  final LocalRepository repo;

  @override
  State<TicketsListScreen> createState() => _TicketsListScreenState();
}

class _TicketsListScreenState extends State<TicketsListScreen> {
  List<Ticket> _tickets = [];
  String _search = '';
  TicketStatus? _statusFilter;

  @override
  void initState() {
    super.initState();
    _reload();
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
      MaterialPageRoute(
        builder: (_) => TicketEditorScreen(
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Duplicado como ${copy.folio}')),
      );
    }
  }

  Future<void> _previewPdf(Ticket ticket) async {
    final brand = widget.repo.loadBrandSettings();
    final bytes = await MudiPdfGenerator.build(ticket, brand);
    final savedPath = await PdfSaver.saveToDownloads(bytes, '${ticket.folio}.pdf');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF guardado en: $savedPath')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'es_MX', symbol: '\$');
    final dateFmt = DateFormat('dd/MM/yyyy');
    final items = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MUDI · Tickets y Cotizaciones'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Nueva cotización'),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Barra de búsqueda y filtro
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 320,
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Buscar por folio o cliente...',
                      prefixIcon: Icon(Icons.search, size: 18),
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                ),
                DropdownButton<TicketStatus?>(
                  value: _statusFilter,
                  hint: const Text('Todos los estados'),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Todos los estados'),
                    ),
                    ...TicketStatus.values.map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.label),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _statusFilter = v),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Listado
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.receipt_long_outlined,
                            size: 48,
                            color: MudiColors.piedra500,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _tickets.isEmpty
                                ? 'Aún no hay cotizaciones registradas.'
                                : 'Sin resultados para los filtros actuales.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final ticket = items[index];
                        final isAttention =
                            ticket.status == TicketStatus.cotizado;

                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            onTap: () => _openEditor(ticket),
                            title: Row(
                              children: [
                                Text(
                                  ticket.folio,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(color: MudiColors.tealDeep),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isAttention
                                        ? MudiColors.lavender.withValues(alpha: 0.14)
                                        : MudiColors.arena100,
                                    border: Border.all(
                                      color: isAttention
                                          ? MudiColors.lavender
                                          : MudiColors.arena200,
                                    ),
                                  ),
                                  child: Text(
                                    ticket.status.label.toUpperCase(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          fontSize: 10,
                                          color: isAttention
                                              ? MudiColors.lavender
                                              : MudiColors.piedra700,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                '${ticket.clientName.isEmpty ? "Cliente general" : ticket.clientName}  ·  ${dateFmt.format(ticket.issueDate)}',
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  currency.format(ticket.total),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  tooltip: 'Generar PDF',
                                  icon: const Icon(Icons.picture_as_pdf_outlined),
                                  onPressed: () => _previewPdf(ticket),
                                ),
                                IconButton(
                                  tooltip: 'Duplicar',
                                  icon: const Icon(Icons.copy_outlined),
                                  onPressed: () => _duplicateTicket(ticket),
                                ),
                              ],
                            ),
                          ),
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
