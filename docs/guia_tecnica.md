# Guía Técnica Oficial: Sistema Cubo Modular Bônuit (Madecentro) en SketchUp 3D

Este documento consolida la arquitectura de los dos **Componentes Dinámicos Maestros** desarrollados para SketchUp:
1. [bonuit_perfil.rb](file:///j:/Mi%20unidad/appsheet%20-%20Desarrollo%20Frontend/01_Clientes/sketchup/Cubo_Bonuit/bonuit_perfil.rb) (Perfiles de aluminio con longitud y tipo dinámico).
2. [bonuit_conector.rb](file:///j:/Mi%20unidad/appsheet%20-%20Desarrollo%20Frontend/01_Clientes/sketchup/Cubo_Bonuit/bonuit_conector.rb) (Conector multidireccional universal con 11 variantes de CUBOCON en un solo componente).

---

## 1. Arquitectura del Conector Dinámico Universal (`Bonuit_Conector_Dinamico`)

Un solo componente inteligente en SketchUp que contiene todas las referencias oficiales de conectores. Al cambiar la opción en la lista desplegable, la variante seleccionada se muestra y las demás se ocultan automáticamente mediante la fórmula `=IF(Parent!tipo="CUBOCONx", 0, 1)`.

```mermaid
graph TD
    Parent["Componente Padre: Bonuit_Conector_Dinamico<br/>(Origen común en centro del cubo 20x20x20 mm)"]
    Parent --> Sub1["CUBOCON1 (2 Vías Recta - 70 mm)"]
    Parent --> Sub2["CUBOCON2 (2 Vías en L - 45x45 mm)"]
    Parent --> Sub3["CUBOCON3 (3 Vías Esquina Triaxial - 45x45x45 mm)"]
    Parent --> Sub4["CUBOCON4 (4 Vías Columna Pasante + 2 Vigas)"]
    Parent --> Sub5["CUBOCON5 (5 Vías Columna en T + 3 Vigas)"]
    Parent --> Sub6["CUBOCON6 (6 Vías Cruz 3D Completa - 70x70x70 mm)"]
    Parent --> Sub7["CUBOCON7 (3 Vías en T Coplanar - 70x45 mm)"]
    Parent --> Sub8["CUBOCON8 (4 Vías en Cruz Coplanar - 70x70 mm)"]
    Parent --> Sub9["CUBOCON9 (Pata Inclinada 5°)"]
    Parent --> Sub10["CUBOCON10 (Pata Nivelador / Rosca 5/16\")"]
    Parent --> Sub12["CUBOCON12 (Platina Omega Fijación Pared)"]

    style Parent fill:#1e293b,stroke:#3b82f6,stroke-width:2px,color:#fff
```

### Tabla de Opciones del Conector Dinámico:
| Opción de lista (Menú desplegable visible al usuario) | Valor interno (`tipo` en fórmulas) | Descripción y Dimensiones |
| :--- | :--- | :--- |
| **3 Vías Esquina (CUBOCON3)** | `CUBOCON3` | Vértice exterior estándar de cubo (45 x 45 x 45 mm) |
| **2 Vías en L (CUBOCON2)** | `CUBOCON2` | Esquina plana a 90° (45 x 45 x 20 mm) |
| **2 Vías Recta (CUBOCON1)** | `CUBOCON1` | Empalme longitudinal recto para luces > 1.20 m (70 mm) |
| **4 Vías Columna Pasante (CUBOCON4)** | `CUBOCON4` | Columna vertical (70 mm) + 2 vigas horizontales a 90° |
| **5 Vías Columna en T (CUBOCON5)** | `CUBOCON5` | Columna vertical (70 mm) + 3 vigas en T horizontal |
| **6 Vías Cruz 3D (CUBOCON6)** | `CUBOCON6` | Nodo central total en 6 direcciones (70 x 70 x 70 mm) |
| **3 Vías en T Plana (CUBOCON7)** | `CUBOCON7` | Cruce intermedio coplanar (70 x 45 x 20 mm) |
| **4 Vías Cruz Plana (CUBOCON8)** | `CUBOCON8` | Cruz coplanar en un mismo plano (70 x 70 x 20 mm) |
| **Pata Inclinada 5° (CUBOCON9)** | `CUBOCON9` | Base con corte biselado a 5° para muebles recostados a pared |
| **Pata Nivelador (CUBOCON10)** | `CUBOCON10` | Tapón inferior 20x20x20 mm con orificio para rosca 5/16" |
| **Platina Fijación Pared (CUBOCON12)** | `CUBOCON12` | Abrazadera de chapa de acero negro con perforación ø4.3 mm |

> [!TIP]
> **Origen común en el centro del nodo:**  
> Todos los subcomponentes están alineados al centro exacto del cubo visible de $20 \times 20 \times 20\text{ mm}$ (de $-10$ a $+10\text{ mm}$ en los 3 ejes). Esto garantiza que cuando cambies de referencia en el menú desplegable, el conector no se desplace ni un milímetro dentro de tu ensamble.

---

## 2. Menú en SketchUp: [bonuit_conector.rb](file:///j:/Mi%20unidad/appsheet%20-%20Desarrollo%20Frontend/01_Clientes/sketchup/Cubo_Bonuit/bonuit_conector.rb)

Al cargar `bonuit_conector.rb`, dispones del menú `Plugins > Bônuit Conector Dinámico`:

1. **`1. Insertar Conector Dinámico Universal`:** Inserta una instancia en el modelo lista para usar.
2. **`2. Cambiar Tipo de Conector Seleccionado...`:** Diálogo emergente rápido con selector de referencia.
3. **`3. Girar Conector 90° en Nodo`:**
   - *Girar en Eje X (Rojo)*
   - *Girar en Eje Y (Verde)*
   - *Girar en Eje Z (Azul)*
   *(Permite orientar el conector con 1 solo clic en el nodo exacto sin tener que pelear con la herramienta de rotación manual).*
4. **`4. Escanear / Auditar Conector Seleccionado`:**
   Audita la pieza seleccionada, verifica que solo 1 variante esté visible y las otras 10 ocultas, mide el Bounding Box e imprime el diagnóstico en consola y en [escaneo_conector.txt](file:///j:/Mi%20unidad/appsheet%20-%20Desarrollo%20Frontend/01_Clientes/sketchup/Cubo_Bonuit/escaneo_conector.txt).
5. **`5. Guardar Conector como Archivo .SKP en Biblioteca...`:**
   Exporta el archivo físico `Biblioteca_SKP/Bonuit_Conector_Universal.skp` para tu biblioteca de componentes.

---

## 3. Instrucciones de Uso Rápido en SketchUp

Para cargar y probar ambos componentes dinámicos en la **Consola Ruby** de SketchUp (`Ventana > Consola Ruby`):

```ruby
# Cargar Componente Dinámico de Perfiles
load "j:/Mi unidad/appsheet - Desarrollo Frontend/01_Clientes/sketchup/Cubo_Bonuit/bonuit_perfil.rb"

# Cargar Componente Dinámico de Conectores
load "j:/Mi unidad/appsheet - Desarrollo Frontend/01_Clientes/sketchup/Cubo_Bonuit/bonuit_conector.rb"
```

Ya tienes la pareja completa de diseño modular: **Perfil Dinámico** y **Conector Dinámico Universal**.
