# Registro de Cambios — Bônuit Cubocon (SketchUp Extension)

**Autores:** Diseñado por **By WorkApp 360** & **Antigravity AI**

---

## [v0.2.0] — 2026-11-28
### Cambiado / Mejorado
- **Tema Claro Profesional:** Rediseño completo de ambas ventanas (`insert_dialog.html` y `bom_dialog.html`) a tema claro para integrarse naturalmente con la interfaz de SketchUp.
- **Dimensiones del Selector:** Ampliación de la ventana *Insertar Componente Bônuit* (`560 x 460 px`, redimensionable y con scroll habilitado) para evitar recortes en pantallas con escalado DPI.
- **Iconografía Técnica Real:** Nuevos iconos SVG en perspectiva isométrica que representan fielmente un **Perfil** cuadrado hueco (`20×20`) y un **Conector** de 3 vías (`CUBOCON3`) basado en la ficha técnica oficial.
- **Vistas Minimalistas:** Eliminados los textos descriptivos redundantes en el selector de componentes y en el panel de precios; botón simplificado a **Guardar** y nota concisa de corte (`Nota: se descuenta 3mm de pérdida por corte a cada tramo`).
- **Botón de Información (`ⓘ`):** Movidos los créditos (`By WorkApp 360 & Antigravity AI`) y la versión a un modal limpio accesible desde el icono `ⓘ` en la vista de despiece.

---

## [v0.1.0] — 2026-11-28
### Añadido
- Creación de la extensión instalable `Bonuit_Cubocon.rbz` con los componentes `Bonuit_Perfil_Dinamico.skp` y `Bonuit_Conector_Dinamico.skp`.
- Barra de herramientas de 2 botones:
  1. **Insertar Componente Bônuit** (con colocación interactiva `model.place_component`).
  2. **Despiece y Presupuesto** (optimización en barras de 3.000 mm con 3 mm de desperdicio por corte, configuración persistente de precios y exportación a CSV).
- Reorganización de la carpeta raíz moviendo scripts y referencias anteriores a `Documentacion/`.
