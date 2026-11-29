# ==============================================================================
# PLUGIN OFICIAL / COMPONENTE DINÁMICO: PERFILES BÔNUIT (MADECENTRO)
# Archivo: bonuit_perfil.rb
# Compatible con: SketchUp 2017 a 2026+ (Ruby API & Dynamic Components)
# Unidades: Milímetros (mm)
# ==============================================================================

require 'sketchup.rb'

module BonuitPerfil

  # ----------------------------------------------------------------------------
  # CONSTANTES DE COTAS OFICIALES (MADECENTRO)
  # ----------------------------------------------------------------------------
  PERFIL_EXT    = 20.0.mm   # 20.00 mm exterior
  PERFIL_INT    = 16.1.mm   # 16.10 mm interior
  PERFIL_PARED  = 1.95.mm   # Espesor pared aluminio 6063
  PESTANA_111   = 5.0.mm    # Pestaña vertical soporte tablero (altura total 25 mm)
  PESTANA_112   = 7.6.mm    # Pestaña vertical canal U vidrio (altura total 27.6 mm)
  ANCHO_LIP_112 = 10.8.mm   # Pestaña horizontal de retención vidrio
  ESPESOR_112   = 1.50.mm   # Espesor pared canal U (1.50 mm)
  LARGO_DEFECTO = 500.0.mm  # Largo inicial por defecto (500 mm)

  # ----------------------------------------------------------------------------
  # GESTIÓN DE MATERIALES Y CAPAS
  # ----------------------------------------------------------------------------
  def self.obtener_material(model)
    mats = model.materials
    m_alum = mats['Bonuit_Aluminio_Negro'] || mats.add('Bonuit_Aluminio_Negro')
    m_alum.color = Sketchup::Color.new(30, 30, 30) # Negro mate satinado 80µ
    m_alum
  end

  def self.obtener_capa(model)
    layers = model.layers
    layers['Bonuit - Perfiles'] || layers.add('Bonuit - Perfiles')
  end

  # ----------------------------------------------------------------------------
  # CONSTRUCTORES DE GEOMETRÍA PARA SUBCOMPONENTES (SECCIÓN EXACTA EXTRUIDA EN Z)
  # ----------------------------------------------------------------------------
  
  # 1. PERALM110: Tubo cuadrado 20x20 mm, pared 1.95 mm, interior 16.1x16.1 mm
  def self.generar_geometria_110(entities, largo, mat)
    # Contorno exterior
    pts_ext = [
      Geom::Point3d.new(0, 0, 0),
      Geom::Point3d.new(PERFIL_EXT, 0, 0),
      Geom::Point3d.new(PERFIL_EXT, PERFIL_EXT, 0),
      Geom::Point3d.new(0, PERFIL_EXT, 0)
    ]
    f_ext = entities.add_face(pts_ext)

    # Hueco interior
    d = PERFIL_PARED
    pts_int = [
      Geom::Point3d.new(d, d, 0),
      Geom::Point3d.new(PERFIL_EXT - d, d, 0),
      Geom::Point3d.new(PERFIL_EXT - d, PERFIL_EXT - d, 0),
      Geom::Point3d.new(d, PERFIL_EXT - d, 0)
    ]
    f_int = entities.add_face(pts_int)
    f_int.erase! if f_int.valid?

    face = entities.grep(Sketchup::Face).find { |f| f.valid? }
    if face
      face.material = mat
      face.back_material = mat
      face.pushpull(-largo)
    end
  end

  # 2. PERALM111: Base 20x20 mm + pestaña de 5 mm en cara superior (alto total 25 mm)
  def self.generar_geometria_111(entities, largo, mat)
    # Contorno exterior continuo de 6 puntos
    pts_ext = [
      Geom::Point3d.new(0, 0, 0),
      Geom::Point3d.new(PERFIL_EXT, 0, 0),
      Geom::Point3d.new(PERFIL_EXT, PERFIL_EXT, 0),
      Geom::Point3d.new(PERFIL_PARED, PERFIL_EXT, 0),
      Geom::Point3d.new(PERFIL_PARED, PERFIL_EXT + PESTANA_111, 0),
      Geom::Point3d.new(0, PERFIL_EXT + PESTANA_111, 0)
    ]
    f_ext = entities.add_face(pts_ext)

    # Hueco interior
    d = PERFIL_PARED
    pts_int = [
      Geom::Point3d.new(d, d, 0),
      Geom::Point3d.new(PERFIL_EXT - d, d, 0),
      Geom::Point3d.new(PERFIL_EXT - d, PERFIL_EXT - d, 0),
      Geom::Point3d.new(d, PERFIL_EXT - d, 0)
    ]
    f_int = entities.add_face(pts_int)
    f_int.erase! if f_int.valid?

    face = entities.grep(Sketchup::Face).find { |f| f.valid? }
    if face
      face.material = mat
      face.back_material = mat
      face.pushpull(-largo)
    end
  end

  # 3. PERALM112: Base 20x20 mm + canal en U de 7.6 mm para vidrio (alto total 27.6 mm)
  def self.generar_geometria_112(entities, largo, mat)
    # Contorno exterior continuo de 8 puntos
    pts_ext = [
      Geom::Point3d.new(0, 0, 0),
      Geom::Point3d.new(PERFIL_EXT, 0, 0),
      Geom::Point3d.new(PERFIL_EXT, PERFIL_EXT, 0),
      Geom::Point3d.new(ESPESOR_112, PERFIL_EXT, 0),
      Geom::Point3d.new(ESPESOR_112, PERFIL_EXT + PESTANA_112 - ESPESOR_112, 0),
      Geom::Point3d.new(ANCHO_LIP_112, PERFIL_EXT + PESTANA_112 - ESPESOR_112, 0),
      Geom::Point3d.new(ANCHO_LIP_112, PERFIL_EXT + PESTANA_112, 0),
      Geom::Point3d.new(0, PERFIL_EXT + PESTANA_112, 0)
    ]
    f_ext = entities.add_face(pts_ext)

    # Hueco interior
    d = PERFIL_PARED
    pts_int = [
      Geom::Point3d.new(d, d, 0),
      Geom::Point3d.new(PERFIL_EXT - d, d, 0),
      Geom::Point3d.new(PERFIL_EXT - d, PERFIL_EXT - d, 0),
      Geom::Point3d.new(d, PERFIL_EXT - d, 0)
    ]
    f_int = entities.add_face(pts_int)
    f_int.erase! if f_int.valid?

    face = entities.grep(Sketchup::Face).find { |f| f.valid? }
    if face
      face.material = mat
      face.back_material = mat
      face.pushpull(-largo)
    end
  end

  # ----------------------------------------------------------------------------
  # CREACIÓN DEL COMPONENTE DINÁMICO MAESTRO
  # ----------------------------------------------------------------------------
  def self.crear_perfil_dinamico(largo_inicial = LARGO_DEFECTO, tipo_inicial = 'PERALM110')
    model = Sketchup.active_model
    model.start_operation("Crear Perfil Dinamico Bonuit", true)

    mat = obtener_material(model)
    capa = obtener_capa(model)
    defs = model.definitions

    # 1. Definición Padre Principal
    nombre_padre = "Bonuit_Perfil_Dinamico"
    # Si ya existe una definición previa, asegurar nombre único o reutilizar
    pdef = defs[nombre_padre] || defs.add(nombre_padre)
    pdef.entities.clear! # Limpiar geometría previa si se recrea
    pdef.description = "Perfil modular de aluminio Bonuit (Madecentro). Permite cambiar tipo (PERALM110, 111, 112) y largo en mm."

    # 2. Crear las 3 Definiciones de Subcomponentes
    def_110 = defs["PERALM110_Sub"] || defs.add("PERALM110_Sub")
    def_110.entities.clear!
    generar_geometria_110(def_110.entities, largo_inicial, mat)

    def_111 = defs["PERALM111_Sub"] || defs.add("PERALM111_Sub")
    def_111.entities.clear!
    generar_geometria_111(def_111.entities, largo_inicial, mat)

    def_112 = defs["PERALM112_Sub"] || defs.add("PERALM112_Sub")
    def_112.entities.clear!
    generar_geometria_112(def_112.entities, largo_inicial, mat)

    # 3. Insertar las 3 Instancias dentro de la Definición Padre
    t_cero = Geom::Transformation.new
    inst_110 = pdef.entities.add_instance(def_110, t_cero)
    inst_110.name = "PERALM110"

    inst_111 = pdef.entities.add_instance(def_111, t_cero)
    inst_111.name = "PERALM111"

    inst_112 = pdef.entities.add_instance(def_112, t_cero)
    inst_112.name = "PERALM112"

    # Visibilidad inicial directa
    inst_110.visible = (tipo_inicial == 'PERALM110')
    inst_111.visible = (tipo_inicial == 'PERALM111')
    inst_112.visible = (tipo_inicial == 'PERALM112')

    # 4. CONFIGURAR DICCIONARIO 'dynamic_attributes' EN EL PADRE
    dict = 'dynamic_attributes'
    largo_mm_num = largo_inicial.to_mm.to_f
    largo_pulg = largo_inicial.to_inch.to_f

    pdef.set_attribute(dict, '_name', 'Bonuit - Perfil Paramétrico')
    pdef.set_attribute(dict, 'description', 'Perfil modular de aluminio Bonuit (Madecentro) con control dinámico de tipo y longitud.')

    # Atributo: tipo (Lista desplegable en Opciones de Componente)
    # En SketchUp DC: "Opción de lista=Valor&Opción de lista=Valor"
    # A la izquierda del '=' va el texto amigable que el usuario ve ("Opción de lista").
    # A la derecha del '=' va el código interno limpio ("Valor") que usan las fórmulas.
    opciones_str = 'Principal 20x20 (PERALM110)=PERALM110&Soporte Tablero 25x20 (PERALM111)=PERALM111&Soporte Vidrio 27.6x20 (PERALM112)=PERALM112'
    pdef.set_attribute(dict, 'tipo', tipo_inicial)
    pdef.set_attribute(dict, '_tipo_label', 'Tipo de Perfil')
    pdef.set_attribute(dict, '_tipo_formlabel', 'Tipo de Perfil')
    pdef.set_attribute(dict, '_tipo_units', 'STRING')
    pdef.set_attribute(dict, '_tipo_access', 'LIST')
    pdef.set_attribute(dict, '_tipo_options', opciones_str)

    # Atributo: largo_mm (Caja de texto numérica para el usuario)
    pdef.set_attribute(dict, 'largo_mm', largo_mm_num)
    pdef.set_attribute(dict, '_largo_mm_label', 'Largo del Perfil (mm)')
    pdef.set_attribute(dict, '_largo_mm_formlabel', 'Largo del Perfil (mm) [50 - 3050]')
    pdef.set_attribute(dict, '_largo_mm_units', 'FLOAT')
    pdef.set_attribute(dict, '_largo_mm_access', 'TEXTBOX')

    # Atributos de dimensiones nativas en pulgadas
    pdef.set_attribute(dict, 'lenz', largo_pulg)
    pdef.set_attribute(dict, '_lenz_formula', 'largo_mm / 25.4')
    pdef.set_attribute(dict, '_lenz_units', 'INCHES')
    pdef.set_attribute(dict, '_lenz_access', 'NONE')

    pdef.set_attribute(dict, 'lenx', 20.0 / 25.4)
    pdef.set_attribute(dict, '_lenx_units', 'INCHES')
    pdef.set_attribute(dict, '_lenx_access', 'NONE')

    pdef.set_attribute(dict, 'leny', 20.0 / 25.4)
    pdef.set_attribute(dict, '_leny_units', 'INCHES')
    pdef.set_attribute(dict, '_leny_access', 'NONE')

    # Restringir escala a sólo eje Z (32 = sólo escala vertical Z)
    pdef.set_attribute(dict, '_scaletool', 32)

    # 5. CONFIGURAR DICCIONARIO 'dynamic_attributes' EN LOS SUBCOMPONENTES
    configurar_subcomponente_dc(inst_110, def_110, 'PERALM110', 20.0, 20.0, largo_pulg)
    configurar_subcomponente_dc(inst_111, def_111, 'PERALM111', 20.0, 25.0, largo_pulg)
    configurar_subcomponente_dc(inst_112, def_112, 'PERALM112', 20.0, 27.6, largo_pulg)

    # 6. Insertar una Instancia en el Modelo Activo
    # Colocarlo en el centro o al frente de la cámara
    pos = Geom::Point3d.new(0, 0, 0)
    instancia_padre = model.active_entities.add_instance(pdef, Geom::Transformation.new(pos))
    instancia_padre.name = "Perfil_Bonuit_#{tipo_inicial}_#{largo_mm_num.round}mm"
    instancia_padre.layer = capa

    # Replicar atributos clave en la instancia para asegurar detección por DC engine
    instancia_padre.set_attribute(dict, 'tipo', tipo_inicial)
    instancia_padre.set_attribute(dict, '_tipo_options', opciones_str)
    instancia_padre.set_attribute(dict, '_tipo_label', 'Tipo de Perfil')
    instancia_padre.set_attribute(dict, '_tipo_formlabel', 'Tipo de Perfil')
    instancia_padre.set_attribute(dict, '_tipo_units', 'STRING')
    instancia_padre.set_attribute(dict, '_tipo_access', 'LIST')
    instancia_padre.set_attribute(dict, 'largo_mm', largo_mm_num)
    instancia_padre.set_attribute(dict, 'lenz', largo_pulg)

    # Forzar redibujado de Dynamic Components si está disponible
    redibujar_dc(instancia_padre)

    model.commit_operation

    # Seleccionar la instancia creada para facilitar inspección
    model.selection.clear
    model.selection.add(instancia_padre)

    UI.messagebox(
      "¡Componente Dinámico Bônuit creado con éxito!\n\n" +
      "Referencia: #{tipo_inicial}\n" +
      "Largo: #{largo_mm_num.round} mm\n\n" +
      "Puedes modificarlo desde 'Ventana > Opciones de Componente'\n" +
      "o utilizar el menú 'Plugins > Bônuit Perfil > Modificar Perfil Seleccionado'.",
      MB_OK,
      "Bônuit Perfil Dinámico"
    )

    instancia_padre
  end

  def self.configurar_subcomponente_dc(inst, cdef, ref_name, ancho_mm, alto_mm, lenz_pulg)
    dict = 'dynamic_attributes'
    
    [inst, cdef].each do |target|
      target.set_attribute(dict, '_name', "#{ref_name}_Seccion")
      
      # Fórmula de Visibilidad condicionada al tipo seleccionado en el Padre
      target.set_attribute(dict, 'hidden', (ref_name == 'PERALM110' ? 0 : 1))
      target.set_attribute(dict, '_hidden_formula', "IF(Parent!tipo=\"#{ref_name}\", 0, 1)")
      target.set_attribute(dict, '_hidden_units', 'BOOLEAN')
      target.set_attribute(dict, '_hidden_access', 'NONE')

      # Longitud Z vinculada al LenZ del Padre
      target.set_attribute(dict, 'lenz', lenz_pulg)
      target.set_attribute(dict, '_lenz_formula', 'Parent!lenz')
      target.set_attribute(dict, '_lenz_units', 'INCHES')
      target.set_attribute(dict, '_lenz_access', 'NONE')

      # Dimensiones X e Y fijas e invariantes
      target.set_attribute(dict, 'lenx', ancho_mm / 25.4)
      target.set_attribute(dict, '_lenx_formula', (ancho_mm / 25.4).to_s)
      target.set_attribute(dict, '_lenx_units', 'INCHES')
      target.set_attribute(dict, '_lenx_access', 'NONE')

      target.set_attribute(dict, 'leny', alto_mm / 25.4)
      target.set_attribute(dict, '_leny_formula', (alto_mm / 25.4).to_s)
      target.set_attribute(dict, '_leny_units', 'INCHES')
      target.set_attribute(dict, '_leny_access', 'NONE')

      # Posición local fija en el origen del padre
      target.set_attribute(dict, 'x', 0.0)
      target.set_attribute(dict, '_x_formula', '0')
      target.set_attribute(dict, 'y', 0.0)
      target.set_attribute(dict, '_y_formula', '0')
      target.set_attribute(dict, 'z', 0.0)
      target.set_attribute(dict, '_z_formula', '0')
    end
  end

  # ----------------------------------------------------------------------------
  # FORZAR REDIBUJADO DE COMPONENTES DINÁMICOS
  # ----------------------------------------------------------------------------
  def self.redibujar_dc(instance)
    if defined?($dc_observers) && $dc_observers
      begin
        dcs = $dc_observers.get_latest_class
        dcs.new.redraw_with_undo(instance) if dcs
      rescue => e
        puts "[Bônuit DC] Aviso de redibujado: #{e.message}"
      end
    end
  end

  # ----------------------------------------------------------------------------
  # HERRAMIENTA DE ESCANEO Y AUDITORÍA PROFUNDA DE COMPONENTE
  # ----------------------------------------------------------------------------
  def self.escanear_componente_seleccionado
    model = Sketchup.active_model
    sel = model.selection

    if sel.empty?
      UI.messagebox(
        "No hay ninguna entidad seleccionada.\n" +
        "Por favor selecciona el perfil o componente en el modelo y vuelve a ejecutar el escaneo.",
        MB_OK,
        "Escáner Bônuit"
      )
      return
    end

    ent = sel.first
    unless ent.is_a?(Sketchup::ComponentInstance) || ent.is_a?(Sketchup::Group)
      UI.messagebox(
        "La entidad seleccionada no es un Componente ni un Grupo (#{ent.class}).\n" +
        "Selecciona una instancia del componente para escanear.",
        MB_OK,
        "Escáner Bônuit"
      )
      return
    end

    cdef = ent.is_a?(Sketchup::ComponentInstance) ? ent.definition : ent.entities.parent
    bb = ent.bounds

    # Generar Reporte de Diagnóstico
    lineas = []
    lineas << "================================================================================"
    lineas << "                  REPORTE DE ESCANEO / AUDITORÍA BÔNUIT 3D"
    lineas << "================================================================================"
    lineas << "Fecha y hora: #{Time.now.strftime('%Y-%m-%d %H:%M:%S')}"
    lineas << ""
    lineas << "--- 1. INFORMACIÓN GENERAL ---"
    lineas << "Tipo de Entidad:        #{ent.class}"
    lineas << "Nombre de Instancia:    #{ent.name.empty? ? '(Sin nombre)' : ent.name}"
    lineas << "Nombre de Definición:   #{cdef.name}"
    lineas << "Capa / Tag:             #{ent.layer.name}"
    lineas << "Material:               #{ent.material ? ent.material.name : '(Por capa / defecto)'}"
    lineas << "Visible en Modelo:      #{ent.visible?}"
    lineas << ""
    lineas << "--- 2. DIMENSIONES FÍSICAS REALES (BOUNDING BOX) ---"
    lineas << "Ancho Exterior (X):     #{bb.width.to_mm.round(2)} mm"
    lineas << "Profundidad (Y):        #{bb.height.to_mm.round(2)} mm"
    lineas << "Largo / Altura (Z):     #{bb.depth.to_mm.round(2)} mm"
    lineas << "Diagonal BoundingBox:   #{bb.diagonal.to_mm.round(2)} mm"
    lineas << ""

    # Matriz de Transformación
    tr = ent.transformation
    xs = Math.sqrt(tr.to_a[0]**2 + tr.to_a[1]**2 + tr.to_a[2]**2).round(4)
    ys = Math.sqrt(tr.to_a[4]**2 + tr.to_a[5]**2 + tr.to_a[6]**2).round(4)
    zs = Math.sqrt(tr.to_a[8]**2 + tr.to_a[9]**2 + tr.to_a[10]**2).round(4)
    lineas << "--- 3. MATRIZ DE TRANSFORMACIÓN ---"
    lineas << "Escala local:           X=#{xs} | Y=#{ys} | Z=#{zs}"
    lineas << "Posición de Inserción:  X=#{tr.origin.x.to_mm.round(2)} mm, Y=#{tr.origin.y.to_mm.round(2)} mm, Z=#{tr.origin.z.to_mm.round(2)} mm"
    lineas << ""

    # Diccionarios de Atributos
    lineas << "--- 4. ATRIBUTOS DINÁMICOS ('dynamic_attributes') ---"
    dicts_padre = [cdef.attribute_dictionary('dynamic_attributes'), ent.attribute_dictionary('dynamic_attributes')].compact
    if dicts_padre.empty?
      lineas << "ADVERTENCIA: Esta entidad NO posee el diccionario 'dynamic_attributes'."
    else
      claves_vistas = {}
      dicts_padre.each_with_index do |d, idx|
        origen = (idx == 0) ? "Definición" : "Instancia"
        d.each do |k, v|
          next if claves_vistas[k]
          claves_vistas[k] = true
          lineas << "  [#{origen}] #{k.ljust(22)} = #{v.inspect}"
        end
      end
    end
    lineas << ""

    # Inspección de Subcomponentes / Hijos
    sub_instancias = cdef.entities.grep(Sketchup::ComponentInstance)
    sub_grupos = cdef.entities.grep(Sketchup::Group)
    total_hijos = sub_instancias.size + sub_grupos.size

    lineas << "--- 5. SUBCOMPONENTES INTERNOS (Total: #{total_hijos}) ---"
    if total_hijos == 0
      lineas << "Este componente no contiene subcomponentes (es una geometría directa)."
    else
      sub_instancias.each_with_index do |sub, idx|
        sdef = sub.definition
        sbb = sub.bounds
        lineas << "  Subcomponente ##{idx + 1}: #{sub.name} (Def: #{sdef.name})"
        lineas << "    Visible actualmente:  #{sub.visible?}"
        lineas << "    Dimensiones locales:  X=#{sbb.width.to_mm.round(2)} mm | Y=#{sbb.height.to_mm.round(2)} mm | Z=#{sbb.depth.to_mm.round(2)} mm"
        
        sdict = sub.attribute_dictionary('dynamic_attributes') || sdef.attribute_dictionary('dynamic_attributes')
        if sdict
          hidden_val = sdict['hidden']
          hidden_form = sdict['_hidden_formula']
          lenz_val = sdict['lenz']
          lenz_form = sdict['_lenz_formula']
          lineas << "    DC Hidden:           #{hidden_val} (Fórmula: #{hidden_form})"
          lineas << "    DC LenZ:             #{lenz_val ? (lenz_val.to_f * 25.4).round(2) : 'N/A'} mm (Fórmula: #{lenz_form})"
        end
        lineas << ""
      end
    end

    # Diagnóstico de Integridad
    lineas << "--- 6. DIAGNÓSTICO DE INTEGRIDAD TÉCNICA ---"
    motor_dc = defined?($dc_observers) && $dc_observers ? "ACTIVO Y OPERATIVO" : "NO DETECTADO / INACTIVO"
    lineas << "Motor de Dynamic Components en SketchUp: #{motor_dc}"

    tipo_dc = cdef.get_attribute('dynamic_attributes', 'tipo') || ent.get_attribute('dynamic_attributes', 'tipo')
    largo_dc = cdef.get_attribute('dynamic_attributes', 'largo_mm') || ent.get_attribute('dynamic_attributes', 'largo_mm')

    if tipo_dc
      lineas << "Tipo seleccionado en DC: #{tipo_dc}"
      case tipo_dc
      when 'PERALM110'
        lineas << "  -> Cota esperada: 20x20 mm exterior, pared 1.95 mm."
      when 'PERALM111'
        lineas << "  -> Cota esperada: 20x25 mm exterior con pestaña de 5 mm para tablero."
      when 'PERALM112'
        lineas << "  -> Cota esperada: 20x27.6 mm exterior con canal en U de 7.6 mm para vidrio."
      end
    else
      lineas << "Tipo en DC: No configurado o no detectado."
    end

    if largo_dc
      delta_z = (bb.depth.to_mm - largo_dc.to_f).abs
      if delta_z < 0.5
        lineas << "Precisión del Largo Z: EXACTA (Diferencia: #{delta_z.round(3)} mm)."
      else
        lineas << "ALERTA: El largo físico (#{bb.depth.to_mm.round(1)} mm) difiere del atributo DC (#{largo_dc} mm). Sugerencia: Redibujar componente."
      end
    end

    lineas << "================================================================================"

    texto_reporte = lineas.join("\n")

    # 1. Imprimir en Consola Ruby de SketchUp
    puts texto_reporte

    # 2. Guardar archivo en disco para que el usuario pueda copiarlo/enviarlo
    ruta_guardado = File.join(File.dirname(__FILE__), "escaneo_perfil.txt")
    begin
      File.open(ruta_guardado, "w:UTF-8") { |f| f.write(texto_reporte) }
      guardado_msg = "Reporte guardado en:\n#{ruta_guardado}"
    rescue => e
      guardado_msg = "No se pudo guardar el archivo: #{e.message}"
    end

    # 3. Mostrar resumen en ventana de diálogo
    resumen = "ESCANEO COMPLETADO CON ÉXITO\n\n" +
              "Componente: #{cdef.name}\n" +
              "Tipo: #{tipo_dc || 'N/A'}\n" +
              "Dimensiones: #{bb.width.to_mm.round(1)} x #{bb.height.to_mm.round(1)} x #{bb.depth.to_mm.round(1)} mm\n\n" +
              "El reporte detallado se imprimió en la Consola Ruby y se guardó en:\n#{ruta_guardado}\n\n" +
              "¡Copia el contenido y compártelo para seguir perfeccionando!"

    UI.messagebox(resumen, MB_OK, "Auditoría Bônuit Perfil")
  end

  # ----------------------------------------------------------------------------
  # MODIFICACIÓN RÁPIDA POR DIÁLOGO
  # ----------------------------------------------------------------------------
  def self.modificar_perfil_seleccionado
    model = Sketchup.active_model
    sel = model.selection

    if sel.empty? || !sel.first.is_a?(Sketchup::ComponentInstance)
      UI.messagebox("Por favor selecciona un perfil Bônuit en el modelo para modificarlo.")
      return
    end

    ent = sel.first
    cdef = ent.definition
    dict = 'dynamic_attributes'

    tipo_actual = ent.get_attribute(dict, 'tipo') || cdef.get_attribute(dict, 'tipo') || 'PERALM110'
    largo_actual = ent.get_attribute(dict, 'largo_mm') || cdef.get_attribute(dict, 'largo_mm') || 500.0

    tipo_etiqueta = case tipo_actual.to_s
                    when /111/ then 'Soporte Tablero 25x20 (PERALM111)'
                    when /112/ then 'Soporte Vidrio 27.6x20 (PERALM112)'
                    else 'Principal 20x20 (PERALM110)'
                    end

    prompts = ["Tipo de Perfil:", "Largo en milímetros (mm):"]
    defaults = [tipo_etiqueta, largo_actual.to_f.round(1).to_s]
    listas = ["Principal 20x20 (PERALM110)|Soporte Tablero 25x20 (PERALM111)|Soporte Vidrio 27.6x20 (PERALM112)", ""]

    input = UI.inputbox(prompts, defaults, listas, "Modificar Perfil Bônuit")
    return unless input

    nuevo_tipo = case input[0]
                 when /111/ then 'PERALM111'
                 when /112/ then 'PERALM112'
                 else 'PERALM110'
                 end
    nuevo_largo = input[1].to_f

    if nuevo_largo < 20.0 || nuevo_largo > 3050.0
      UI.messagebox("El largo debe estar entre 20 mm y 3050 mm (largo máximo de barra comercial).")
      return
    end

    model.start_operation("Modificar Perfil Bonuit", true)

    # Actualizar atributos
    largo_pulg = (nuevo_largo.mm).to_inch.to_f
    opciones_str = 'Principal 20x20 (PERALM110)=PERALM110&Soporte Tablero 25x20 (PERALM111)=PERALM111&Soporte Vidrio 27.6x20 (PERALM112)=PERALM112'

    [ent, cdef].each do |target|
      target.set_attribute(dict, 'tipo', nuevo_tipo)
      target.set_attribute(dict, '_tipo_options', opciones_str)
      target.set_attribute(dict, 'largo_mm', nuevo_largo)
      target.set_attribute(dict, 'lenz', largo_pulg)
    end

    ent.name = "Perfil_Bonuit_#{nuevo_tipo}_#{nuevo_largo.round}mm"

    # Actualizar visibilidad y fórmulas de subcomponentes directamente
    cdef.entities.grep(Sketchup::ComponentInstance).each do |sub|
      es_activo = (sub.name == nuevo_tipo)
      sub.visible = es_activo
      sub.set_attribute(dict, 'hidden', (es_activo ? 0 : 1))
      sub.set_attribute(dict, '_hidden_formula', "IF(Parent!tipo=\"#{sub.name}\", 0, 1)")
      sub.set_attribute(dict, 'lenz', largo_pulg)
    end

    redibujar_dc(ent)
    model.commit_operation

    UI.messagebox("¡Perfil actualizado con éxito!\nTipo: #{nuevo_tipo}\nLargo: #{nuevo_largo} mm")
  end

  # ----------------------------------------------------------------------------
  # REPARAR / ACTUALIZAR OPCIONES DE LISTA EN COMPONENTE EXISTENTE
  # ----------------------------------------------------------------------------
  def self.reparar_opciones_perfil_seleccionado
    model = Sketchup.active_model
    sel = model.selection

    if sel.empty? || !sel.first.is_a?(Sketchup::ComponentInstance)
      UI.messagebox("Por favor selecciona el perfil en el modelo para actualizar sus opciones de lista.")
      return
    end

    ent = sel.first
    cdef = ent.definition
    dict = 'dynamic_attributes'
    opciones_str = 'Principal 20x20 (PERALM110)=PERALM110&Soporte Tablero 25x20 (PERALM111)=PERALM111&Soporte Vidrio 27.6x20 (PERALM112)=PERALM112'

    model.start_operation("Actualizar Opciones de Perfil", true)

    # Corregir valor actual
    val_actual = ent.get_attribute(dict, 'tipo').to_s
    val_limpio = case val_actual
                 when /111/ then 'PERALM111'
                 when /112/ then 'PERALM112'
                 else 'PERALM110'
                 end

    [ent, cdef].each do |target|
      target.set_attribute(dict, '_tipo_options', opciones_str)
      target.set_attribute(dict, '_tipo_label', 'Tipo de Perfil')
      target.set_attribute(dict, '_tipo_formlabel', 'Tipo de Perfil')
      target.set_attribute(dict, '_tipo_units', 'STRING')
      target.set_attribute(dict, '_tipo_access', 'LIST')
      target.set_attribute(dict, 'tipo', val_limpio)
    end

    # Sincronizar subcomponentes
    cdef.entities.grep(Sketchup::ComponentInstance).each do |sub|
      sub_ref = sub.name.to_s
      es_activo = (sub_ref == val_limpio)
      sub.visible = es_activo
      sub.set_attribute(dict, 'hidden', (es_activo ? 0 : 1))
      sub.set_attribute(dict, '_hidden_formula', "IF(Parent!tipo=\"#{sub_ref}\", 0, 1)")
    end

    redibujar_dc(ent)
    model.commit_operation

    UI.messagebox(
      "¡Opciones de lista corregidas con éxito!\n\n" +
      "Ahora 'Opción de lista' muestra el texto descriptivo y 'Valor' contiene el código (PERALM110, etc.).\n\n" +
      "Cierra y vuelve a abrir la ventana de Atributos/Opciones de Componente para ver el cambio reflejado.",
      MB_OK,
      "Bônuit Perfil Dinámico"
    )
  end

  # ----------------------------------------------------------------------------
  # EXPORTAR DEFINICIÓN DIRECTA A ARCHIVO FÍSICO .SKP (BIBLIOTECA)
  # ----------------------------------------------------------------------------
  def self.guardar_skp_biblioteca
    model = Sketchup.active_model
    defs = model.definitions
    pdef = defs["Bonuit_Perfil_Dinamico"]

    unless pdef
      # Si no existe, crearlo primero
      pdef = crear_perfil_dinamico(500.0.mm, 'PERALM110').definition
    end

    dir_biblio = File.join(File.dirname(__FILE__), "Biblioteca_SKP")
    Dir.mkdir(dir_biblio) unless Dir.exist?(dir_biblio)

    ruta_skp = File.join(dir_biblio, "Bonuit_Perfil_Parametrico.skp")
    begin
      pdef.save_as(ruta_skp)
      UI.messagebox(
        "¡Componente Dinámico guardado como archivo físico .SKP con éxito!\n\n" +
        "Ruta:\n#{ruta_skp}\n\n" +
        "Ya puedes arrastrar este archivo .SKP directamente desde tu explorador a cualquier proyecto de SketchUp.",
        MB_OK,
        "Biblioteca Física Bônuit"
      )
    rescue => e
      UI.messagebox("Error al guardar archivo .SKP: #{e.message}")
    end
  end

  # ----------------------------------------------------------------------------
  # MENÚ SUPERIOR DE SKETCHUP
  # ----------------------------------------------------------------------------
  unless file_loaded?(__FILE__)
    menu = UI.menu("Plugins")
    bonuit_m = menu.add_submenu("Bônuit Perfil Dinámico")

    bonuit_m.add_item("1. Insertar Perfil Dinámico (PERALM110 / 111 / 112)") {
      crear_perfil_dinamico
    }
    bonuit_m.add_item("2. Modificar Perfil Seleccionado...") {
      modificar_perfil_seleccionado
    }
    bonuit_m.add_item("3. Actualizar / Reparar Opciones de Perfil Seleccionado") {
      reparar_opciones_perfil_seleccionado
    }
    bonuit_m.add_item("4. Escanear / Auditar Perfil Seleccionado") {
      escanear_componente_seleccionado
    }
    bonuit_m.add_separator
    bonuit_m.add_item("5. Guardar Perfil como Archivo .SKP en Biblioteca...") {
      guardar_skp_biblioteca
    }

    file_loaded(__FILE__)
  end

end # module BonuitPerfil
