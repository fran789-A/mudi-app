import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/pdf/mudi_pdf_generator.dart';
import '../../../core/pdf/pdf_saver.dart';
import '../../../core/storage/local_repository.dart';
import '../../../core/theme/mudi_theme.dart';
import '../domain/mudi_catalog_presets.dart';
import '../domain/ticket.dart';

class TicketEditorScreen extends StatefulWidget {
  const TicketEditorScreen({
    super.key,
    required this.repo,
    this.initialTicket,
  });

  final LocalRepository repo;
  final Ticket? initialTicket;

  @override
  State<TicketEditorScreen> createState() => _TicketEditorScreenState();
}

class _TicketEditorScreenState extends State<TicketEditorScreen> {
  late String _id;
  late String _folio;
  late TicketStatus _status;
  late DateTime _issueDate;
  late DateTime _validUntil;
  late bool _includeTax;
  late double _taxRate;
  late DateTime _createdAt;

  late final TextEditingController _clientNameCtrl;
  late final TextEditingController _clientPhoneCtrl;
  late final TextEditingController _clientEmailCtrl;
  late final TextEditingController _notesCtrl;

  final List<_EditableItem> _items = [];
  bool _loadingFolio = false;

  @override
  void initState() {
    super.initState();
    final t = widget.initialTicket;
    final brand = widget.repo.loadBrandSettings();
    final now = DateTime.now();

    if (t != null) {
      _id = t.id;
      _folio = t.folio;
      _status = t.status;
      _issueDate = t.issueDate;
      _validUntil = t.validUntil;
      _includeTax = t.includeTax;
      _taxRate = t.taxRate;
      _createdAt = t.createdAt;
      _clientNameCtrl = TextEditingController(text: t.clientName);
      _clientPhoneCtrl = TextEditingController(text: t.clientPhone);
      _clientEmailCtrl = TextEditingController(text: t.clientEmail);
      _notesCtrl = TextEditingController(text: t.notes);
      for (final item in t.items) {
        _items.add(_EditableItem.fromItem(item));
      }
    } else {
      _id = widget.repo.newId();
      _folio = 'MUDI-...';
      _status = TicketStatus.cotizado;
      _issueDate = now;
      _validUntil = now.add(const Duration(days: 15));
      _includeTax = true;
      _taxRate = brand.defaultTaxRate;
      _createdAt = now;
      _clientNameCtrl = TextEditingController();
      _clientPhoneCtrl = TextEditingController();
      _clientEmailCtrl = TextEditingController();
      _notesCtrl = TextEditingController();
      _items.add(_EditableItem.empty(widget.repo.newId()));
      _initNewFolio();
    }
  }

  Future<void> _initNewFolio() async {
    setState(() => _loadingFolio = true);
    final folio = await widget.repo.nextFolio();
    if (mounted) {
      setState(() {
        _folio = folio;
        _loadingFolio = false;
      });
    }
  }

  @override
  void dispose() {
    _clientNameCtrl.dispose();
    _clientPhoneCtrl.dispose();
    _clientEmailCtrl.dispose();
    _notesCtrl.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  Ticket _buildTicket() {
    return Ticket(
      id: _id,
      folio: _folio,
      status: _status,
      clientName: _clientNameCtrl.text.trim(),
      clientPhone: _clientPhoneCtrl.text.trim(),
      clientEmail: _clientEmailCtrl.text.trim(),
      issueDate: _issueDate,
      validUntil: _validUntil,
      items: _items.map((e) => e.toItem()).toList(),
      taxRate: _taxRate,
      includeTax: _includeTax,
      notes: _notesCtrl.text.trim(),
      createdAt: _createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Future<void> _save({bool closeAfter = true}) async {
    if (_loadingFolio) return;
    final ticket = _buildTicket();
    await widget.repo.upsertTicket(ticket);
    if (mounted && closeAfter) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _exportPdf() async {
    if (_loadingFolio) return;
    final ticket = _buildTicket();
    await widget.repo.upsertTicket(ticket);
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
    final ticket = _buildTicket();
    final currency = NumberFormat.currency(locale: 'es_MX', symbol: '\$');

    return Scaffold(
      appBar: AppBar(
        title: Text(_folio),
        actions: [
          OutlinedButton.icon(
            onPressed: _exportPdf,
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
            label: const Text('PDF'),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () => _save(closeAfter: true),
              icon: const Icon(Icons.check, size: 18),
              label: const Text('Guardar'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Datos del cliente y estado
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CLIENTE Y ESTADO',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextField(
                                controller: _clientNameCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Nombre o empresa del cliente',
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<TicketStatus>(
                                initialValue: _status,
                                decoration: const InputDecoration(
                                  labelText: 'Estado',
                                ),
                                items: TicketStatus.values
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(s.label),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _status = v);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _clientPhoneCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Teléfono / WhatsApp',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _clientEmailCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Correo electrónico',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Partidas
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'PARTIDAS / CONCEPTOS',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  _items.add(
                                    _EditableItem.empty(widget.repo.newId()),
                                  );
                                });
                              },
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Agregar partida'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: mudiCatalogPresets.map((preset) {
                            return ActionChip(
                              label: Text(preset.label),
                              onPressed: () {
                                setState(() {
                                  final newItem = _EditableItem.empty(
                                    widget.repo.newId(),
                                  );
                                  newItem.descCtrl.text = preset.description;
                                  newItem.priceCtrl.text =
                                      preset.unitPrice.toStringAsFixed(0);
                                  if (_items.length == 1 &&
                                      _items.first.descCtrl.text.trim().isEmpty &&
                                      (_items.first.priceCtrl.text == '0' ||
                                          _items.first.priceCtrl.text.isEmpty)) {
                                    _items.first.dispose();
                                    _items[0] = newItem;
                                  } else {
                                    _items.add(newItem);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(_items.length, (i) {
                          final item = _items[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: TextField(
                                    controller: item.descCtrl,
                                    decoration: const InputDecoration(
                                      labelText: 'Concepto / Servicio',
                                    ),
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: item.qtyCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Cant.',
                                    ),
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: TextField(
                                    controller: item.priceCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Precio unit.',
                                    ),
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: item.discountCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Desc. \$',
                                    ),
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Eliminar partida',
                                  onPressed: _items.length <= 1
                                      ? null
                                      : () {
                                          setState(() {
                                            item.dispose();
                                            _items.removeAt(i);
                                          });
                                        },
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Totales y notas
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: TextField(
                            controller: _notesCtrl,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              labelText: 'Notas adicionales para el cliente',
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  'Incluir IVA (${_taxRate.toStringAsFixed(0)}%)',
                                ),
                                value: _includeTax,
                                onChanged: (v) =>
                                    setState(() => _includeTax = v),
                              ),
                              const Divider(),
                              const SizedBox(height: 8),
                              _SummaryRow(
                                label: 'Subtotal',
                                value: currency.format(ticket.subtotal),
                              ),
                              if (_includeTax) ...[
                                const SizedBox(height: 6),
                                _SummaryRow(
                                  label: 'IVA',
                                  value: currency.format(ticket.taxTotal),
                                ),
                              ],
                              const SizedBox(height: 10),
                              const Divider(),
                              const SizedBox(height: 10),
                              _SummaryRow(
                                label: 'TOTAL MXN',
                                value: currency.format(ticket.total),
                                highlight: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final style = highlight
        ? Theme.of(context).textTheme.titleLarge?.copyWith(
              color: MudiColors.tealDeep,
            )
        : Theme.of(context).textTheme.bodyLarge;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}

class _EditableItem {
  _EditableItem({
    required this.id,
    required this.descCtrl,
    required this.qtyCtrl,
    required this.priceCtrl,
    required this.discountCtrl,
  });

  final String id;
  final TextEditingController descCtrl;
  final TextEditingController qtyCtrl;
  final TextEditingController priceCtrl;
  final TextEditingController discountCtrl;

  factory _EditableItem.empty(String id) {
    return _EditableItem(
      id: id,
      descCtrl: TextEditingController(),
      qtyCtrl: TextEditingController(text: '1'),
      priceCtrl: TextEditingController(text: '0'),
      discountCtrl: TextEditingController(text: '0'),
    );
  }

  factory _EditableItem.fromItem(TicketItem item) {
    return _EditableItem(
      id: item.id,
      descCtrl: TextEditingController(text: item.description),
      qtyCtrl: TextEditingController(text: item.quantity.toString()),
      priceCtrl: TextEditingController(text: item.unitPrice.toString()),
      discountCtrl: TextEditingController(text: item.discount.toString()),
    );
  }

  TicketItem toItem() {
    return TicketItem(
      id: id,
      description: descCtrl.text.trim(),
      quantity: double.tryParse(qtyCtrl.text.trim()) ?? 1,
      unitPrice: double.tryParse(priceCtrl.text.trim()) ?? 0,
      discount: double.tryParse(discountCtrl.text.trim()) ?? 0,
    );
  }

  void dispose() {
    descCtrl.dispose();
    qtyCtrl.dispose();
    priceCtrl.dispose();
    discountCtrl.dispose();
  }
}
