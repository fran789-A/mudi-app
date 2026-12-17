class MudiCatalogPreset {
  const MudiCatalogPreset({
    required this.label,
    required this.description,
    required this.unitPrice,
  });

  final String label;
  final String description;
  final double unitPrice;
}

const List<MudiCatalogPreset> mudiCatalogPresets = [
  MudiCatalogPreset(
    label: 'Paquete MUDI (\$450)',
    description:
        'Paquete MUDI · Formateo de PC, respaldo hasta 500 GB, instalación de Windows, programas esenciales y Office.',
    unitPrice: 450,
  ),
  MudiCatalogPreset(
    label: 'Paquete Cohete (\$500)',
    description:
        'Paquete Cohete · Limpieza física profunda de componentes y cambio de pasta térmica de plata.',
    unitPrice: 500,
  ),
  MudiCatalogPreset(
    label: 'Página Web',
    description:
        'Creación de Página Web profesional a medida (Landing Page / sitio corporativo con identidad de marca).',
    unitPrice: 0,
  ),
  MudiCatalogPreset(
    label: 'Sistema a Medida',
    description:
        'Desarrollo de Sistema a Medida para automatización operativa y control en plataforma ágil.',
    unitPrice: 0,
  ),
  MudiCatalogPreset(
    label: 'Agente de IA',
    description:
        'Creación de Agente de Inteligencia Artificial para atención 24/7, citas y seguimiento de ventas.',
    unitPrice: 0,
  ),
];
