import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/pdf/mudi_pdf_generator.dart';
import '../../../core/pdf/pdf_saver.dart';
import '../../../core/storage/local_repository.dart';
import '../../../core/theme/mudi_logo.dart';
import '../../../core/theme/mudi_theme.dart';
import '../../../core/widgets/apple_ui.dart';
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
      if (_items.isEmpty) {
        _items.add(_EditableItem.empty(widget.repo.newId()));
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

  Future<void> _pickDate({required bool isIssue}) async {
    final initial = isIssue ? _issueDate : _validUntil;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: MudiColors.teal,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        if (isIssue) {
          _issueDate = picked;
          if (_validUntil.isBefore(_issueDate)) {
            _validUntil = _issueDate.add(const Duration(days: 15));
          }
        } else {
          _validUntil = picked;
        }
      });
    }
  }

  void _addPreset(MudiCatalogPreset preset) {
    setState(() {
      final newItem = _EditableItem.empty(widget.repo.newId());
      newItem.descCtrl.text = preset.description;
      newItem.priceCtrl.text = preset.unitPrice.toStringAsFixed(0);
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
  }

  @override
  Widget build(BuildContext context) {
    final ticket = _buildTicket();
    final currency = NumberFormat.currency(locale: 'es_MX', symbol: '\$');

    return Scaffold(
      backgroundColor: MudiColors.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 780;
            final hPad = isWide ? 28.0 : 16.0;

            return Column(
              children: [
                // Barra superior limpia estilo macOS / iOS
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 24 : 12,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    color: MudiColors.canvas,
                    border: Border(
                      bottom:
                          BorderSide(color: MudiColors.hairline, width: 0.7),
                    ),
                  ),
                  child: Row(
                    children: [
                      AppleIconCircleButton(
                        icon: CupertinoIcons.back,
                        tooltip: 'Regresar',
                        color: MudiColors.graphite,
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                      const SizedBox(width: 12),
                      const MudiIsotipo(size: 24),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: MudiColors.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: MudiColors.hairline,
                              width: 0.7,
                            ),
                          ),
                          child: Text(
                            _folio,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontSize: 12.5,
                                  color: MudiColors.tealDeep,
                                ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      ApplePillButton(
                        label: isWide ? 'Guardar PDF' : 'PDF',
                        icon: CupertinoIcons.arrow_down_doc,
                        primary: false,
                        compact: !isWide,
                        onPressed: _exportPdf,
                      ),
                      const SizedBox(width: 10),
                      ApplePillButton(
                        label: 'Guardar',
                        icon: CupertinoIcons.check_mark,
                        compact: !isWide,
                        onPressed: () => _save(closeAfter: true),
                      ),
                    ],
                  ),
                ),

                // Contenido del editor
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(hPad, 22, hPad, 40),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 960),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Información del cliente
                            AppleFadeSlideIn(
                              child: AppleCard(
                                hoverLift: false,
                                padding: const EdgeInsets.all(22),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'INFORMACIÓN DEL CLIENTE',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    ),
                                    const SizedBox(height: 16),
                                    TextField(
                                      controller: _clientNameCtrl,
                                      decoration: const InputDecoration(
                                        labelText:
                                            'Nombre o empresa del cliente',
                                        prefixIcon: Icon(
                                          CupertinoIcons.person,
                                          size: 18,
                                        ),
                                      ),
                                      onChanged: (_) => setState(() {}),
                                    ),
                                    const SizedBox(height: 12),
                                    if (isWide)
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller: _clientPhoneCtrl,
                                              decoration: const InputDecoration(
                                                labelText:
                                                    'Teléfono / WhatsApp',
                                                prefixIcon: Icon(
                                                  CupertinoIcons.phone,
                                                  size: 18,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: TextField(
                                              controller: _clientEmailCtrl,
                                              decoration: const InputDecoration(
                                                labelText: 'Correo electrónico',
                                                prefixIcon: Icon(
                                                  CupertinoIcons.mail,
                                                  size: 18,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    else ...[
                                      TextField(
                                        controller: _clientPhoneCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'Teléfono / WhatsApp',
                                          prefixIcon: Icon(
                                            CupertinoIcons.phone,
                                            size: 18,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      TextField(
                                        controller: _clientEmailCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'Correo electrónico',
                                          prefixIcon: Icon(
                                            CupertinoIcons.mail,
                                            size: 18,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 18),
                                    Text(
                                      'ESTADO',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: TicketStatus.values.map((s) {
                                        return AppleStatusPill(
                                          status: s,
                                          selected: _status == s,
                                          showAsSelectable: true,
                                          onTap: () =>
                                              setState(() => _status = s),
                                        );
                                      }).toList(),
                                    ),
                                    const SizedBox(height: 18),
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: [
                                        _DateChip(
                                          label: 'Emisión',
                                          dateText: formatSpanishShortDate(
                                            _issueDate,
                                          ),
                                          onTap: () => _pickDate(isIssue: true),
                                        ),
                                        _DateChip(
                                          label: 'Vigencia',
                                          dateText: formatSpanishShortDate(
                                            _validUntil,
                                          ),
                                          onTap: () =>
                                              _pickDate(isIssue: false),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),

                            // 2. Partidas y conceptos
                            AppleFadeSlideIn(
                              delayMs: 60,
                              child: AppleCard(
                                hoverLift: false,
                                padding: const EdgeInsets.all(22),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'PARTIDAS Y CONCEPTOS',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall,
                                        ),
                                        ApplePressable(
                                          onTap: () {
                                            setState(() {
                                              _items.add(
                                                _EditableItem.empty(
                                                  widget.repo.newId(),
                                                ),
                                              );
                                            });
                                          },
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                CupertinoIcons.plus_circle_fill,
                                                size: 18,
                                                color: MudiColors.teal,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                'Agregar partida',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelLarge
                                                    ?.copyWith(
                                                      color: MudiColors.teal,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: mudiCatalogPresets.map((preset) {
                                        return ApplePressable(
                                          pressedScale: 0.95,
                                          onTap: () => _addPreset(preset),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 13,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: MudiColors.tealSoft,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  CupertinoIcons.plus,
                                                  size: 13,
                                                  color: MudiColors.tealDeep,
                                                ),
                                                const SizedBox(width: 5),
                                                Text(
                                                  preset.label,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelMedium
                                                      ?.copyWith(
                                                        fontSize: 12,
                                                        color:
                                                            MudiColors.tealDeep,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                    const SizedBox(height: 16),
                                    AnimatedSize(
                                      duration:
                                          const Duration(milliseconds: 240),
                                      curve: Curves.easeOutCubic,
                                      alignment: Alignment.topCenter,
                                      child: Column(
                                        children:
                                            List.generate(_items.length, (i) {
                                          final item = _items[i];
                                          final lineTotal =
                                              item.toItem().lineTotal;

                                          return Padding(
                                            key: ValueKey(item.id),
                                            padding: const EdgeInsets.only(
                                              bottom: 12,
                                            ),
                                            child: Container(
                                              padding: const EdgeInsets.all(14),
                                              decoration: BoxDecoration(
                                                color: MudiColors.canvas,
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                              child: Column(
                                                children: [
                                                  if (isWide)
                                                    Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Expanded(
                                                          flex: 4,
                                                          child: TextField(
                                                            controller:
                                                                item.descCtrl,
                                                            decoration:
                                                                const InputDecoration(
                                                              fillColor:
                                                                  MudiColors
                                                                      .surface,
                                                              labelText:
                                                                  'Concepto / Servicio',
                                                            ),
                                                            onChanged: (_) =>
                                                                setState(() {}),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 10,
                                                        ),
                                                        Expanded(
                                                          child: TextField(
                                                            controller:
                                                                item.qtyCtrl,
                                                            keyboardType:
                                                                TextInputType
                                                                    .number,
                                                            decoration:
                                                                const InputDecoration(
                                                              fillColor:
                                                                  MudiColors
                                                                      .surface,
                                                              labelText:
                                                                  'Cant.',
                                                            ),
                                                            onChanged: (_) =>
                                                                setState(() {}),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 10,
                                                        ),
                                                        Expanded(
                                                          flex: 2,
                                                          child: TextField(
                                                            controller:
                                                                item.priceCtrl,
                                                            keyboardType:
                                                                TextInputType
                                                                    .number,
                                                            decoration:
                                                                const InputDecoration(
                                                              fillColor:
                                                                  MudiColors
                                                                      .surface,
                                                              labelText:
                                                                  'Precio unit.',
                                                            ),
                                                            onChanged: (_) =>
                                                                setState(() {}),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 10,
                                                        ),
                                                        Expanded(
                                                          child: TextField(
                                                            controller: item
                                                                .discountCtrl,
                                                            keyboardType:
                                                                TextInputType
                                                                    .number,
                                                            decoration:
                                                                const InputDecoration(
                                                              fillColor:
                                                                  MudiColors
                                                                      .surface,
                                                              labelText:
                                                                  'Desc. \$',
                                                            ),
                                                            onChanged: (_) =>
                                                                setState(() {}),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 8,
                                                        ),
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
                                                            top: 6,
                                                          ),
                                                          child:
                                                              AppleIconCircleButton(
                                                            icon: CupertinoIcons
                                                                .trash,
                                                            tooltip:
                                                                'Eliminar partida',
                                                            color: MudiColors
                                                                .danger,
                                                            hoverBg: MudiColors
                                                                .danger
                                                                .withValues(
                                                              alpha: 0.12,
                                                            ),
                                                            size: 36,
                                                            onPressed:
                                                                _items.length <=
                                                                        1
                                                                    ? null
                                                                    : () {
                                                                        setState(
                                                                            () {
                                                                          item.dispose();
                                                                          _items
                                                                              .removeAt(i);
                                                                        });
                                                                      },
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  else ...[
                                                    TextField(
                                                      controller: item.descCtrl,
                                                      decoration:
                                                          const InputDecoration(
                                                        fillColor:
                                                            MudiColors.surface,
                                                        labelText:
                                                            'Concepto / Servicio',
                                                      ),
                                                      onChanged: (_) =>
                                                          setState(() {}),
                                                    ),
                                                    const SizedBox(height: 10),
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: TextField(
                                                            controller:
                                                                item.qtyCtrl,
                                                            keyboardType:
                                                                TextInputType
                                                                    .number,
                                                            decoration:
                                                                const InputDecoration(
                                                              fillColor:
                                                                  MudiColors
                                                                      .surface,
                                                              labelText:
                                                                  'Cant.',
                                                            ),
                                                            onChanged: (_) =>
                                                                setState(() {}),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 8,
                                                        ),
                                                        Expanded(
                                                          flex: 2,
                                                          child: TextField(
                                                            controller:
                                                                item.priceCtrl,
                                                            keyboardType:
                                                                TextInputType
                                                                    .number,
                                                            decoration:
                                                                const InputDecoration(
                                                              fillColor:
                                                                  MudiColors
                                                                      .surface,
                                                              labelText:
                                                                  'Precio unit.',
                                                            ),
                                                            onChanged: (_) =>
                                                                setState(() {}),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 8,
                                                        ),
                                                        Expanded(
                                                          child: TextField(
                                                            controller: item
                                                                .discountCtrl,
                                                            keyboardType:
                                                                TextInputType
                                                                    .number,
                                                            decoration:
                                                                const InputDecoration(
                                                              fillColor:
                                                                  MudiColors
                                                                      .surface,
                                                              labelText:
                                                                  'Desc. \$',
                                                            ),
                                                            onChanged: (_) =>
                                                                setState(() {}),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                  const SizedBox(height: 10),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Text(
                                                        'Partida ${i + 1}',
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodySmall,
                                                      ),
                                                      Row(
                                                        children: [
                                                          Text(
                                                            'Importe: ${currency.format(lineTotal)}',
                                                            style: Theme.of(
                                                                    context)
                                                                .textTheme
                                                                .labelMedium
                                                                ?.copyWith(
                                                                  color: MudiColors
                                                                      .graphite,
                                                                ),
                                                          ),
                                                          if (!isWide &&
                                                              _items.length >
                                                                  1) ...[
                                                            const SizedBox(
                                                              width: 8,
                                                            ),
                                                            AppleIconCircleButton(
                                                              icon: CupertinoIcons
                                                                  .trash,
                                                              tooltip:
                                                                  'Eliminar partida',
                                                              color: MudiColors
                                                                  .danger,
                                                              size: 30,
                                                              onPressed: () {
                                                                setState(() {
                                                                  item.dispose();
                                                                  _items
                                                                      .removeAt(
                                                                          i);
                                                                });
                                                              },
                                                            ),
                                                          ],
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),

                            // 3. Notas y Resumen financiero
                            AppleFadeSlideIn(
                              delayMs: 120,
                              child: isWide
                                  ? Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: _NotesCard(
                                            controller: _notesCtrl,
                                          ),
                                        ),
                                        const SizedBox(width: 18),
                                        Expanded(
                                          flex: 2,
                                          child: _FinancialSummaryCard(
                                            ticket: ticket,
                                            taxRate: _taxRate,
                                            includeTax: _includeTax,
                                            onToggleTax: (v) =>
                                                setState(() => _includeTax = v),
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      children: [
                                        _NotesCard(controller: _notesCtrl),
                                        const SizedBox(height: 16),
                                        _FinancialSummaryCard(
                                          ticket: ticket,
                                          taxRate: _taxRate,
                                          includeTax: _includeTax,
                                          onToggleTax: (v) =>
                                              setState(() => _includeTax = v),
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.label,
    required this.dateText,
    required this.onTap,
  });

  final String label;
  final String dateText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ApplePressable(
      onTap: onTap,
      pressedScale: 0.96,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: MudiColors.fillSoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              CupertinoIcons.calendar,
              size: 15,
              color: MudiColors.teal,
            ),
            const SizedBox(width: 8),
            Text(
              '$label: ',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              dateText,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: MudiColors.graphite,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return AppleCard(
      hoverLift: false,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NOTAS ADICIONALES',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText:
                  'Ej. Diagnóstico el mismo día. Plazo de entrega confirmado por escrito.',
            ),
          ),
        ],
      ),
    );
  }
}

class _FinancialSummaryCard extends StatelessWidget {
  const _FinancialSummaryCard({
    required this.ticket,
    required this.taxRate,
    required this.includeTax,
    required this.onToggleTax,
  });

  final Ticket ticket;
  final double taxRate;
  final bool includeTax;
  final ValueChanged<bool> onToggleTax;

  @override
  Widget build(BuildContext context) {
    return AppleCard(
      hoverLift: false,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Incluir IVA (${taxRate.toStringAsFixed(0)}%)',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
              CupertinoSwitch(
                value: includeTax,
                activeTrackColor: MudiColors.teal,
                onChanged: onToggleTax,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 14),
          _SummaryRow(
            label: 'Subtotal',
            value: ticket.subtotal,
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: includeTax
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: _SummaryRow(
                      label: 'IVA (${taxRate.toStringAsFixed(0)}%)',
                      value: ticket.taxTotal,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total MXN',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              AppleAnimatedCurrency(
                value: ticket.total,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: MudiColors.tealDeep,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
  });

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        AppleAnimatedCurrency(
          value: value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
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
