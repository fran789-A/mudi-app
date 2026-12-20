import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/storage/local_repository.dart';
import '../../../core/theme/mudi_logo.dart';
import '../../../core/theme/mudi_theme.dart';
import '../../../core/widgets/apple_ui.dart';
import '../domain/brand_settings.dart';

class BrandSettingsScreen extends StatefulWidget {
  const BrandSettingsScreen({super.key, required this.repo});

  final LocalRepository repo;

  @override
  State<BrandSettingsScreen> createState() => _BrandSettingsScreenState();
}

class _BrandSettingsScreenState extends State<BrandSettingsScreen> {
  late final TextEditingController _businessCtrl;
  late final TextEditingController _taglineCtrl;
  late final TextEditingController _ownerCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _websiteCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _taxIdCtrl;
  late final TextEditingController _bankCtrl;
  late final TextEditingController _taxRateCtrl;
  late final TextEditingController _termsCtrl;

  @override
  void initState() {
    super.initState();
    final b = widget.repo.loadBrandSettings();
    _businessCtrl = TextEditingController(text: b.businessName);
    _taglineCtrl = TextEditingController(text: b.tagline);
    _ownerCtrl = TextEditingController(text: b.ownerName);
    _phoneCtrl = TextEditingController(text: b.phone);
    _emailCtrl = TextEditingController(text: b.email);
    _websiteCtrl = TextEditingController(text: b.website);
    _addressCtrl = TextEditingController(text: b.address);
    _taxIdCtrl = TextEditingController(text: b.taxId);
    _bankCtrl = TextEditingController(text: b.bankDetails);
    _taxRateCtrl = TextEditingController(text: b.defaultTaxRate.toString());
    _termsCtrl = TextEditingController(text: b.termsAndConditions);
  }

  @override
  void dispose() {
    _businessCtrl.dispose();
    _taglineCtrl.dispose();
    _ownerCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _websiteCtrl.dispose();
    _addressCtrl.dispose();
    _taxIdCtrl.dispose();
    _bankCtrl.dispose();
    _taxRateCtrl.dispose();
    _termsCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final updated = BrandSettings(
      businessName: _businessCtrl.text.trim(),
      tagline: _taglineCtrl.text.trim(),
      ownerName: _ownerCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      website: _websiteCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      taxId: _taxIdCtrl.text.trim(),
      bankDetails: _bankCtrl.text.trim(),
      defaultTaxRate: double.tryParse(_taxRateCtrl.text.trim()) ?? 16.0,
      termsAndConditions: _termsCtrl.text.trim(),
    );
    await widget.repo.saveBrandSettings(updated);
    if (mounted) {
      showAppleToast(context, 'Configuración de marca guardada.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MudiColors.canvas,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            final hPad = isWide ? 28.0 : 16.0;

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                hPad,
                isWide ? 28 : 18,
                hPad,
                isWide ? 36 : 110,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppleFadeSlideIn(
                        durationMs: 280,
                        offsetY: 10,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Marca MUDI',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall
                                        ?.copyWith(
                                          fontSize: isWide ? 28 : 22,
                                        ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Identidad y datos que aparecen en sus PDFs',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            ApplePillButton(
                              label: isWide ? 'Guardar cambios' : 'Guardar',
                              icon: CupertinoIcons.check_mark,
                              compact: !isWide,
                              onPressed: _save,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Hero vista previa en vivo
                      AppleFadeSlideIn(
                        delayMs: 50,
                        child: AppleCard(
                          hoverLift: false,
                          padding: const EdgeInsets.all(24),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const MudiWordmark(height: 34),
                                    const SizedBox(height: 12),
                                    Text(
                                      _taglineCtrl.text.trim().isEmpty
                                          ? 'Tecnología que responde.'
                                          : _taglineCtrl.text.trim(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: MudiColors.graphite,
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      [
                                        if (_phoneCtrl.text.trim().isNotEmpty)
                                          _phoneCtrl.text.trim(),
                                        if (_emailCtrl.text.trim().isNotEmpty)
                                          _emailCtrl.text.trim(),
                                        if (_websiteCtrl.text.trim().isNotEmpty)
                                          _websiteCtrl.text.trim(),
                                      ].join('  ·  '),
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (isWide)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: MudiColors.tealSoft,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'VISTA PREVIA',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: MudiColors.tealDeep),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Identidad y contacto
                      AppleFadeSlideIn(
                        delayMs: 100,
                        child: AppleCard(
                          hoverLift: false,
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'IDENTIDAD Y CONTACTO',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _businessCtrl,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'Nombre comercial',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _taglineCtrl,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'Tagline',
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (isWide)
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _ownerCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'Responsable / CEO',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: TextField(
                                        controller: _phoneCtrl,
                                        onChanged: (_) => setState(() {}),
                                        decoration: const InputDecoration(
                                          labelText: 'WhatsApp / Teléfono',
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                TextField(
                                  controller: _ownerCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Responsable / CEO',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _phoneCtrl,
                                  onChanged: (_) => setState(() {}),
                                  decoration: const InputDecoration(
                                    labelText: 'WhatsApp / Teléfono',
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              if (isWide)
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _emailCtrl,
                                        onChanged: (_) => setState(() {}),
                                        decoration: const InputDecoration(
                                          labelText: 'Correo electrónico',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: TextField(
                                        controller: _websiteCtrl,
                                        onChanged: (_) => setState(() {}),
                                        decoration: const InputDecoration(
                                          labelText: 'Sitio web',
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                TextField(
                                  controller: _emailCtrl,
                                  onChanged: (_) => setState(() {}),
                                  decoration: const InputDecoration(
                                    labelText: 'Correo electrónico',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _websiteCtrl,
                                  onChanged: (_) => setState(() {}),
                                  decoration: const InputDecoration(
                                    labelText: 'Sitio web',
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              TextField(
                                controller: _addressCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Dirección',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Datos fiscales y condiciones del PDF
                      AppleFadeSlideIn(
                        delayMs: 150,
                        child: AppleCard(
                          hoverLift: false,
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DATOS FISCALES Y CONDICIONES DEL PDF',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 16),
                              if (isWide)
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _taxIdCtrl,
                                        decoration: const InputDecoration(
                                          labelText: 'RFC (opcional)',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: TextField(
                                        controller: _taxRateCtrl,
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(
                                          labelText: 'IVA por defecto (%)',
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                TextField(
                                  controller: _taxIdCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'RFC (opcional)',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _taxRateCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'IVA por defecto (%)',
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              TextField(
                                controller: _bankCtrl,
                                maxLines: 3,
                                decoration: const InputDecoration(
                                  labelText: 'Datos bancarios / transferencia',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _termsCtrl,
                                maxLines: 4,
                                decoration: const InputDecoration(
                                  labelText: 'Términos y condiciones en PDF',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
