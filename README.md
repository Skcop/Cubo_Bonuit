# Bônuit Cubocon — Extensión para SketchUp

Extensión oficial para **SketchUp (2017 – 2026+)** diseñada para modelar, cuantificar y presupuestar muebles con el **Sistema Cubo Modular Bônuit (Madecentro)** a escala real milimétrica.

> **Versión actual:** `v0.2.0`  
> **Diseñado por:** **By WorkApp 360** & **Antigravity AI**

![Vista previa del plugin Bônuit Cubocon](docs/img/preview_plugin.png)

---

## Características Principales

La extensión agrega una barra de herramientas limpia con **2 botones**:

1. **Insertar Componente Bônuit**
   - Selector visual en tema claro para elegir entre **Perfil** (`PERALM110`, `PERALM111`, `PERALM112`) y **Conector** (`CUBOCON1` a `CUBOCON8` y `CUBOCON10`).
   - Carga los componentes dinámicos `.skp` integrados y activa la colocación interactiva en tu escena 3D.
   - Cada componente permite cambiar su referencia y longitud desde las *Opciones de Componente* nativas de SketchUp sin deformar secciones.

2. **Despiece y Presupuesto**
   - Escanea recursivamente el modelo activo (incluyendo grupos y muebles ensamblados) sin duplicar subcomponentes ocultos.
   - **Optimización de Perfiles (3 m / -3 mm por corte):** Calcula las barras comerciales de **3.000 mm** requeridas considerando **3 mm de pérdida por disco** en cada corte, además de generar la lista de cortes para taller.
   - **Precios Configurables:** Permite guardar precios unitarios por barra de 3 m (perfiles) y por unidad (conectores) de forma persistente en SketchUp.
   - **Exportación CSV:** Exporta el resumen de compra y lista de cortes en formato `.csv` listo para abrir en Excel.

---

## Instalación en SketchUp

1. Descarga el archivo **[`Bonuit_Cubocon.rbz`](./Bonuit_Cubocon.rbz)** desde este repositorio.
2. Abre SketchUp y dirígete a **Extensiones > Administrador de Extensiones**.
3. Haz clic en **Instalar extensión** y selecciona `Bonuit_Cubocon.rbz`.
4. Si no aparece la barra flotante automáticamente, actívala en **Ver > Barras de herramientas > Bônuit Cubocon**.

---

## Referencias Técnicas Incluidas

### Perfiles de Aluminio (`PERALM`)
- **PERALM110:** Tubo cuadrado principal `20 × 20 mm` (pared `1.95 mm`, interior `16.1 × 16.1 mm`).
- **PERALM111:** Perfil soporte tablero (`20 × 20 mm` + pestaña de `5 mm`, altura total `25 mm`).
- **PERALM112:** Perfil soporte vidrio (`20 × 20 mm` + canal en U para vidrio de `6 mm` con empaque).

### Conectores (`CUBOCON`)
9 referencias ortogonales en policarbonato negro mate (cubo central visible `20 × 20 × 20 mm`, espigas `15.8 × 15.8 × 25 mm`):
- `CUBOCON1` (2 Vías Recta) · `CUBOCON2` (2 Vías en L) · `CUBOCON3` (3 Vías Esquina)
- `CUBOCON4` (4 Vías Columna Pasante) · `CUBOCON5` (5 Vías Columna en T) · `CUBOCON6` (6 Vías Cruz 3D)
- `CUBOCON7` (3 Vías en T Plana) · `CUBOCON8` (4 Vías Cruz Plana) · `CUBOCON10` (Pata Nivelador)

| Ficha Técnica Perfil | Ficha Técnica Conector |
| :---: | :---: |
| ![PERALM110](docs/img/ficha_peralm110.png) | ![CUBOCON3](docs/img/ficha_cubocon3.png) |

---

## Estructura del Repositorio

```text
Cubo_Bonuit/
├── Bonuit_Cubocon.rbz       # Paquete instalable listo para SketchUp
├── README.md                # Documentación principal
├── CHANGELOG.md             # Historial de cambios por versión
├── LICENSE                  # Licencia MIT
├── plugin_src/              # Código fuente Ruby, HTML, iconos y .skp de la extensión
├── docs/                    # Guía técnica e imágenes de referencia
└── Documentacion/           # Fichas PDF oficiales, modelos 3D base (.obj/.skp) y scripts previos
```

---

## Historial y Documentación Adicional
- Consulta los cambios por versión en **[CHANGELOG.md](./CHANGELOG.md)**.
- Consulta las fórmulas y detalles técnicos en **[docs/guia_tecnica.md](./docs/guia_tecnica.md)**.
