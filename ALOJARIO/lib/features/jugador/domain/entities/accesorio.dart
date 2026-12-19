class Accesorio {
  const Accesorio(this.id, this.nombre, this.precio);
  final String id;
  final String nombre;
  final int precio;
}

/// Catálogo cotejado con el frame 29 de Figma.
abstract final class CatalogoAccesorios {
  static const accesorios = <Accesorio>[
    Accesorio('sombrero', 'Sombrero', 65),
    Accesorio('gorro', 'Gorro de héroe', 80),
    Accesorio('corona', 'Corona', 90),
    Accesorio('mochila', 'Mochila', 120),
  ];
  static Accesorio? porId(String id) {
    for (final item in accesorios) {
      if (item.id == id) return item;
    }
    return null;
  }
}
