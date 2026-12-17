import 'package:flutter/material.dart';

import '../../../core/storage/local_repository.dart';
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configuración de marca guardada.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración de Marca MUDI'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text('Guardar'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'IDENTIDAD Y CONTACTO',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _businessCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nombre comercial',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _taglineCtrl,
                      decoration: const InputDecoration(labelText: 'Tagline'),
                    ),
                    const SizedBox(height: 12),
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
                            decoration: const InputDecoration(
                              labelText: 'WhatsApp / Teléfono',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _emailCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Correo electrónico',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _websiteCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Sitio web',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _addressCtrl,
                      decoration: const InputDecoration(labelText: 'Dirección'),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'DATOS FISCALES Y BANCARIOS',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 12),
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
                    ),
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
          ),
        ),
      ),
    );
  }
}
