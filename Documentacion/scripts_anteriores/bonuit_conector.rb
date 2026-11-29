# ==============================================================================
# PLUGIN OFICIAL / COMPONENTE DINÁMICO: CONECTORES BÔNUIT (MADECENTRO)
# Archivo: bonuit_conector.rb
# Compatible con: SketchUp 2017 a 2026+ (Ruby API & Dynamic Components)
# Unidades: Milímetros (mm)
# ==============================================================================

require 'sketchup.rb'

module BonuitConector

  # ----------------------------------------------------------------------------
  # CONSTANTES DE COTAS OFICIALES SEGÚN FICHAS TÉCNICAS MADECENTRO / BÔNUIT
  # ----------------------------------------------------------------------------
  CUBO_VIS   = 20.0.mm   # Cubo central visible de 20 x 20 x 20 mm
  CUBO_HALF  = 10.0.mm   # Semi-lado del cubo central (desde centro a cara)
  ESPIGA_SEC = 15.8.mm   # Sección cuadrada de la espiga macho
  ESPIGA_HALF = 7.9.mm   # Semi-lado de la espiga macho
  ESPIGA_LEN = 25.0.mm   # Longitud de penetración útil en el perfil

  # ----------------------------------------------------------------------------
  # GESTIÓN DE MATERIALES Y CAPAS
  # ----------------------------------------------------------------------------
  def self.obtener_materiales(model)
    mats = model.materials
    
    # Policarbonato Negro Mate oficial
    m_poly = mats['Bonuit_Policarbonato_Conector'] || mats.add('Bonuit_Policarbonato_Conector')
    m_poly.color = Sketchup::Color.new(20, 20, 20)

    # Acero Negro para platina de fijación CUBOCON12
    m_acero = mats['Bonuit_Acero_Negro'] || mats.add('Bonuit_Acero_Negro')
    m_acero.color = Sketchup::Color.new(38, 38, 38)

    { poly: m_poly, acero: m_acero }
  end

  def self.obtener_capa(model)
    layers = model.layers
    layers['Bonuit - Conectores'] || layers.add('Bonuit - Conectores')
  end

  # ----------------------------------------------------------------------------
  # CONSTRUCTOR AUXILIAR: PRISMA ORTOGONAL AISLADO (SIN PUSHPULL NI INTERSECCIONES)
  # ----------------------------------------------------------------------------
  def self.crear_prisma(entities, x0, x1, y0, y1, z0, z1, mat)
    grp = entities.add_group
    v0 = Geom::Point3d.new(x0, y0, z0)
    v1 = Geom::Point3d.new(x1, y0, z0)
    v2 = Geom::Point3d.new(x1, y1, z0)
    v3 = Geom::Point3d.new(x0, y1, z0)
    v4 = Geom::Point3d.new(x0, y0, z1)
    v5 = Geom::Point3d.new(x1, y0, z1)
    v6 = Geom::Point3d.new(x1, y1, z1)
    v7 = Geom::Point3d.new(x0, y1, z1)

    caras = [
      [v0, v3, v2, v1], # -Z
      [v4, v5, v6, v7], # +Z
      [v0, v1, v5, v4], # -Y
      [v2, v3, v7, v6], # +Y
      [v0, v4, v7, v3], # -X
      [v1, v2, v6, v5]  # +X
    ]
    caras.each do |pts|
      f = grp.entities.add_face(pts)
      if f
        f.material = mat
        f.back_material = mat
      end
    end
    grp
  end

  # ----------------------------------------------------------------------------
  # GENERADOR DE GEOMETRÍA PARA CADA REFERENCIA DE CONECTOR
  # ----------------------------------------------------------------------------
  # Origen común [0,0,0] en el centro exacto del cubo visible de 20x20x20 mm
  # (-10 a +10 mm en X, Y, Z). Esto asegura que al alternar de conector en el
  # menú desplegable, el nodo no se desplace en el modelo 3D.
  # ----------------------------------------------------------------------------

  def self.generar_conector_estandar(entities, direcciones, mat)
    c = CUBO_HALF   # 10 mm
    e = ESPIGA_HALF # 7.9 mm
    ins = ESPIGA_LEN # 25 mm

    # 1. Cubo central visible 20x20x20 mm
    crear_prisma(entities, -c, c, -c, c, -c, c, mat)

    # 2. Espigas macho (15.8 x 15.8 mm x 25 mm) en las direcciones especificadas
    direcciones.each do |dir|
      case dir
      when :px # +X
        crear_prisma(entities, c, c + ins, -e, e, -e, e, mat)
      when :nx # -X
        crear_prisma(entities, -c - ins, -c, -e, e, -e, e, mat)
      when :py # +Y
        crear_prisma(entities, -e, e, c, c + ins, -e, e, mat)
      when :ny # -Y
        crear_prisma(entities, -e, e, -c - ins, -c, -e, e, mat)
      when :pz # +Z
        crear_prisma(entities, -e, e, -e, e, c, c + ins, mat)
      when :nz # -Z
        crear_prisma(entities, -e, e, -e, e, -c - ins, -c, mat)
      end
    end
  end

  # CUBOCON9: Pata inclinada a 5° para muebles apoyados en pared
  def self.generar_cubocon9(entities, mat)
    c = CUBO_HALF
    e = ESPIGA_HALF
    ins = ESPIGA_LEN

    # Cubo base visible de 20x20 mm
    crear_prisma(entities, -c, c, -c, c, -c, c, mat)
    # Espiga superior +Z
    crear_prisma(entities, -e, e, -e, e, c, c + ins, mat)
  end

  # CUBOCON10: Pata nivelador / tapón inferior con cuerpo 20x20x20 mm y espiga superior +Z
  def self.generar_cubocon10(entities, mat)
    c = CUBO_HALF
    e = ESPIGA_HALF
    ins = ESPIGA_LEN

    # Cuerpo visible 20x20x20 mm
    crear_prisma(entities, -c, c, -c, c, -c, c, mat)
    # Espiga superior +Z
    crear_prisma(entities, -e, e, -e, e, c, c + ins, mat)
  end

  # CUBOCON12: Platina omega de fijación acero negro para pared / techo
  def self.generar_cubocon12(entities, mat)
    # Chapa de 2 mm espesor y 20 mm de ancho (eje Y)
    # Tramo 1: pestaña para tornillo a pared (X: -15.5 a 0, Z: 0 a 2)
    crear_prisma(entities, -15.5.mm, 0.0.mm, -10.0.mm, 10.0.mm, 0.0.mm, 2.0.mm, mat)
    # Tramo 2: vertical lateral (X: 0 a 2, Z: 2 a 22.5)
    crear_prisma(entities, 0.0.mm, 2.0.mm, -10.0.mm, 10.0.mm, 2.0.mm, 22.5.mm, mat)
    # Tramo 3: puente superior (X: 2 a 24.5, Z: 20.5 a 22.5)
    crear_prisma(entities, 2.0.mm, 24.5.mm, -10.0.mm, 10.0.mm, 20.5.mm, 22.5.mm, mat)
    # Tramo 4: pestaña de retorno (X: 22.5 a 24.5, Z: 16.5 a 20.5)
    crear_prisma(entities, 22.5.mm, 24.5.mm, -10.0.mm, 10.0.mm, 16.5.mm, 20.5.mm, mat)
  end

  # ----------------------------------------------------------------------------
  # CREACIÓN DEL COMPONENTE DINÁMICO MAESTRO DE CONECTORES
  # ----------------------------------------------------------------------------
  def self.crear_conector_dinamico(tipo_inicial = 'CUBOCON3')
    model = Sketchup.active_model
    model.start_operation("Crear Conector Dinamico Bonuit", true)

    mats = obtener_materiales(model)
    capa = obtener_capa(model)
    defs = model.definitions

      nombre_padre = "Bonuit_Conector_Dinamico"
      pdef = defs[nombre_padre] || defs.add(nombre_padre)
      pdef.entities.clear!
      pdef.description = "Conector multidireccional Bônuit (Madecentro) con selección dinámica de referencia (CUBOCON1 a CUBOCON12)."

    # Definición de las 9 configuraciones oficiales ortogonales de conectores
    config_conectores = [
      { ref: 'CUBOCON1',  label: '2 Vías Recta (CUBOCON1)',             dirs: [:pz, :nz] },
      { ref: 'CUBOCON2',  label: '2 Vías en L (CUBOCON2)',               dirs: [:px, :py] },
      { ref: 'CUBOCON3',  label: '3 Vías Esquina (CUBOCON3)',           dirs: [:px, :py, :pz] },
      { ref: 'CUBOCON4',  label: '4 Vías Columna Pasante (CUBOCON4)',    dirs: [:px, :py, :pz, :nz] },
      { ref: 'CUBOCON5',  label: '5 Vías Columna en T (CUBOCON5)',       dirs: [:px, :nx, :py, :pz, :nz] },
      { ref: 'CUBOCON6',  label: '6 Vías Cruz 3D (CUBOCON6)',           dirs: [:px, :nx, :py, :ny, :pz, :nz] },
      { ref: 'CUBOCON7',  label: '3 Vías en T Plana (CUBOCON7)',         dirs: [:px, :nx, :py] },
      { ref: 'CUBOCON8',  label: '4 Vías Cruz Plana (CUBOCON8)',         dirs: [:px, :nx, :py, :ny] },
      { ref: 'CUBOCON10', label: 'Pata Nivelador (CUBOCON10)',          dirs: :cubocon10 }
    ]

    # Cadena oficial para _tipo_options en SketchUp DC:
    # "Opción de lista=Valor&Opción de lista=Valor"
    # A la izquierda del '=' va el texto amigable que el usuario ve en el menú desplegable.
    # A la derecha del '=' va el código interno limpio que leen las fórmulas.
    opciones_str = config_conectores.map { |c| "#{c[:label]}=#{c[:ref]}" }.join("&")

    # 1. Crear subcomponentes y agregarlos dentro de la Definición Padre
    dict = 'dynamic_attributes'
    t_cero = Geom::Transformation.new

    config_conectores.each do |cfg|
      ref = cfg[:ref]
      sdef_name = "#{ref}_Sub"
      sdef = defs[sdef_name] || defs.add(sdef_name)
      sdef.entities.clear!

      # Asignar material policarbonato negro mate
      mat_actual = mats[:poly]

      # Generar geometría
      if cfg[:dirs] == :cubocon10
        generar_cubocon10(sdef.entities, mat_actual)
      else
        generar_conector_estandar(sdef.entities, cfg[:dirs], mat_actual)
      end

      # Insertar instancia del subcomponente en el padre
      inst = pdef.entities.add_instance(sdef, t_cero)
      inst.name = ref

      # Visibilidad inicial
      es_activo = (ref == tipo_inicial)
      inst.visible = es_activo

      # Configurar atributos dinámicos del subcomponente
      [inst, sdef].each do |target|
        target.set_attribute(dict, '_name', cfg[:label])
        target.set_attribute(dict, 'hidden', (es_activo ? 0 : 1))
        target.set_attribute(dict, '_hidden_formula', "IF(Parent!tipo=\"#{ref}\", 0, 1)")
        target.set_attribute(dict, '_hidden_units', 'BOOLEAN')
        target.set_attribute(dict, '_hidden_access', 'NONE')

        # Fijar posición fija en origen común
        target.set_attribute(dict, 'x', 0.0)
        target.set_attribute(dict, '_x_formula', '0')
        target.set_attribute(dict, 'y', 0.0)
        target.set_attribute(dict, '_y_formula', '0')
        target.set_attribute(dict, 'z', 0.0)
        target.set_attribute(dict, '_z_formula', '0')
      end
    end

    # 2. Configurar atributos dinámicos en la Definición Padre
    pdef.set_attribute(dict, '_name', 'Bonuit - Conector Multidireccional')
    pdef.set_attribute(dict, 'description', 'Conector modular para perfiles Bônuit de 20x20 mm. Selecciona la referencia para alternar la pieza.')

    pdef.set_attribute(dict, 'tipo', tipo_inicial)
    pdef.set_attribute(dict, '_tipo_label', 'Tipo de Conector')
    pdef.set_attribute(dict, '_tipo_formlabel', 'Tipo de Conector')
    pdef.set_attribute(dict, '_tipo_units', 'STRING')
    pdef.set_attribute(dict, '_tipo_access', 'LIST')
    pdef.set_attribute(dict, '_tipo_options', opciones_str)

    # 3. Insertar una Instancia en el Modelo Activo
    pos = Geom::Point3d.new(0, 0, 0)
    instancia_padre = model.active_entities.add_instance(pdef, Geom::Transformation.new(pos))
    instancia_padre.name = "Conector_Bonuit_#{tipo_inicial}"
    instancia_padre.layer = capa

    # Replicar atributos clave en la instancia
    instancia_padre.set_attribute(dict, 'tipo', tipo_inicial)
    instancia_padre.set_attribute(dict, '_tipo_label', 'Tipo de Conector')
    instancia_padre.set_attribute(dict, '_tipo_formlabel', 'Tipo de Conector')
    instancia_padre.set_attribute(dict, '_tipo_units', 'STRING')
    instancia_padre.set_attribute(dict, '_tipo_access', 'LIST')
    instancia_padre.set_attribute(dict, '_tipo_options', opciones_str)

    # Forzar redibujado de Dynamic Components
    redibujar_dc(instancia_padre)

    model.commit_operation

    # Seleccionar la instancia creada para facilitar inspección
    model.selection.clear
    model.selection.add(instancia_padre)

    UI.messagebox(
      "¡Componente Dinámico CUBOCON creado con éxito!\n\n" +
      "Referencia inicial: #{tipo_inicial}\n" +
      "Total de variantes incluidas: 11 referencias oficiales.\n\n" +
      "Puedes cambiar de conector en:\n" +
      "'Ventana > Opciones de Componente'\n" +
      "o mediante el menú 'Plugins > Bônuit Conector Dinámico'.",
      MB_OK,
      "Bônuit Conector Dinámico"
    )

    instancia_padre
  rescue => e
    model.abort_operation
    puts "================================================================="
    puts "ERROR al crear Conector Dinámico Bônuit: #{e.message}"
    puts e.backtrace.join("\n")
    puts "================================================================="
    UI.messagebox("Error al crear conector: #{e.message}\nRevisa la Consola Ruby para ver el detalle.", MB_OK, "Error Bônuit")
    nil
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
        puts "[Bônuit Conector DC] Aviso de redibujado: #{e.message}"
      end
    end
  end

  # ----------------------------------------------------------------------------
  # MODIFICACIÓN RÁPIDA POR DIÁLOGO INTERACTIVO
  # ----------------------------------------------------------------------------
  def self.modificar_conector_seleccionado
    model = Sketchup.active_model
    sel = model.selection

    if sel.empty? || !sel.first.is_a?(Sketchup::ComponentInstance)
      UI.messagebox("Por favor selecciona un conector Bônuit en el modelo para modificarlo.")
      return
    end

    ent = sel.first
    cdef = ent.definition
    dict = 'dynamic_attributes'

    tipo_actual = ent.get_attribute(dict, 'tipo') || cdef.get_attribute(dict, 'tipo') || 'CUBOCON3'

    opciones = [
      "3 Vías Esquina (CUBOCON3)",
      "2 Vías en L (CUBOCON2)",
      "2 Vías Recta (CUBOCON1)",
      "4 Vías Columna Pasante (CUBOCON4)",
      "5 Vías Columna en T (CUBOCON5)",
      "6 Vías Cruz 3D (CUBOCON6)",
      "3 Vías en T Plana (CUBOCON7)",
      "4 Vías Cruz Plana (CUBOCON8)",
      "Pata Nivelador (CUBOCON10)"
    ]

    item_defecto = opciones.find { |o| o.include?(tipo_actual) } || opciones.first

    prompts = ["Seleccione la Referencia:"]
    defaults = [item_defecto]
    listas = [opciones.join("|")]

    input = UI.inputbox(prompts, defaults, listas, "Modificar Conector Bônuit")
    return unless input

    # Extraer código limpio CUBOCONx
    nuevo_tipo = if input[0] =~ /(CUBOCON\d+)/
                   $1
                 else
                   'CUBOCON3'
                 end

    model.start_operation("Modificar Conector Bonuit", true)

    [ent, cdef].each do |target|
      target.set_attribute(dict, 'tipo', nuevo_tipo)
    end

    ent.name = "Conector_Bonuit_#{nuevo_tipo}"

    # Actualizar visibilidad de subcomponentes directamente
    cdef.entities.grep(Sketchup::ComponentInstance).each do |sub|
      es_activo = (sub.name == nuevo_tipo)
      sub.visible = es_activo
      sub.set_attribute(dict, 'hidden', (es_activo ? 0 : 1))
      sub.set_attribute(dict, '_hidden_formula', "IF(Parent!tipo=\"#{sub.name}\", 0, 1)")
    end

    redibujar_dc(ent)
    model.commit_operation

    UI.messagebox("¡Conector actualizado con éxito a #{nuevo_tipo}!")
  end

  # ----------------------------------------------------------------------------
  # REPARAR / ACTUALIZAR OPCIONES DE LISTA EN CONECTOR EXISTENTE
  # ----------------------------------------------------------------------------
  def self.reparar_opciones_conector_seleccionado
    model = Sketchup.active_model
    sel = model.selection

    if sel.empty? || !sel.first.is_a?(Sketchup::ComponentInstance)
      UI.messagebox("Por favor selecciona un conector Bônuit en el modelo para actualizarlo.")
      return
    end

    ent = sel.first
    cdef = ent.definition
    dict = 'dynamic_attributes'

    config_conectores = [
      { ref: 'CUBOCON1',  label: '2 Vías Recta (CUBOCON1)' },
      { ref: 'CUBOCON2',  label: '2 Vías en L (CUBOCON2)' },
      { ref: 'CUBOCON3',  label: '3 Vías Esquina (CUBOCON3)' },
      { ref: 'CUBOCON4',  label: '4 Vías Columna Pasante (CUBOCON4)' },
      { ref: 'CUBOCON5',  label: '5 Vías Columna en T (CUBOCON5)' },
      { ref: 'CUBOCON6',  label: '6 Vías Cruz 3D (CUBOCON6)' },
      { ref: 'CUBOCON7',  label: '3 Vías en T Plana (CUBOCON7)' },
      { ref: 'CUBOCON8',  label: '4 Vías Cruz Plana (CUBOCON8)' },
      { ref: 'CUBOCON10', label: 'Pata Nivelador (CUBOCON10)' }
    ]
    opciones_str = config_conectores.map { |c| "#{c[:label]}=#{c[:ref]}" }.join("&")

    val_actual = ent.get_attribute(dict, 'tipo') || cdef.get_attribute(dict, 'tipo') || 'CUBOCON3'
    val_limpio = if val_actual.to_s =~ /(CUBOCON\d+)/
                   $1
                 else
                   'CUBOCON3'
                 end

    model.start_operation("Actualizar Opciones Conector", true)

    [ent, cdef].each do |target|
      target.set_attribute(dict, 'tipo', val_limpio)
      target.set_attribute(dict, '_tipo_label', 'Tipo de Conector')
      target.set_attribute(dict, '_tipo_formlabel', 'Tipo de Conector')
      target.set_attribute(dict, '_tipo_units', 'STRING')
      target.set_attribute(dict, '_tipo_access', 'LIST')
      target.set_attribute(dict, '_tipo_options', opciones_str)
    end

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
      "¡Opciones del Conector actualizadas con éxito!\n\n" +
      "Referencia activa: #{val_limpio}\n" +
      "Las opciones de lista y fórmulas quedaron sincronizadas.",
      MB_OK,
      "Bônuit Conector Dinámico"
    )
  end

  # ----------------------------------------------------------------------------
  # HERRAMIENTAS DE ROTACIÓN RÁPIDA 90° EN EL NODO
  # ----------------------------------------------------------------------------
  def self.girar_conector(eje_sym)
    model = Sketchup.active_model
    sel = model.selection

    if sel.empty? || !sel.first.is_a?(Sketchup::ComponentInstance)
      UI.messagebox("Por favor selecciona un conector Bônuit en el modelo para girarlo.")
      return
    end

    ent = sel.first
    model.start_operation("Girar Conector Bonuit", true)

    # El punto de rotación es el origen del componente (centro del cubo de 20x20 mm)
    origen = ent.transformation.origin

    vector_eje = case eje_sym
                 when :x then Geom::Vector3d.new(1, 0, 0)
                 when :y then Geom::Vector3d.new(0, 1, 0)
                 when :z then Geom::Vector3d.new(0, 0, 1)
                 end

    tr_rot = Geom::Transformation.rotation(origen, vector_eje, 90.degrees)
    ent.transform!(tr_rot)

    model.commit_operation
  end

  # ----------------------------------------------------------------------------
  # HERRAMIENTA DE ESCANEO Y AUDITORÍA PROFUNDA DE CONECTOR
  # ----------------------------------------------------------------------------
  def self.escanear_conector_seleccionado
    model = Sketchup.active_model
    sel = model.selection

    if sel.empty?
      UI.messagebox(
        "No hay ninguna entidad seleccionada.\n" +
        "Por favor selecciona el conector en el modelo y vuelve a ejecutar el escaneo.",
        MB_OK,
        "Escáner Bônuit Conector"
      )
      return
    end

    ent = sel.first
    unless ent.is_a?(Sketchup::ComponentInstance) || ent.is_a?(Sketchup::Group)
      UI.messagebox(
        "La entidad seleccionada no es un Componente ni un Grupo (#{ent.class}).",
        MB_OK,
        "Escáner Bônuit Conector"
      )
      return
    end

    cdef = ent.is_a?(Sketchup::ComponentInstance) ? ent.definition : ent.entities.parent
    bb = ent.bounds

    lineas = []
    lineas << "================================================================================"
    lineas << "              REPORTE DE ESCANEO / AUDITORÍA BÔNUIT CONECTOR"
    lineas << "================================================================================"
    lineas << "Fecha y hora: #{Time.now.strftime('%Y-%m-%d %H:%M:%S')}"
    lineas << ""
    lineas << "--- 1. INFORMACIÓN GENERAL ---"
    lineas << "Tipo de Entidad:        #{ent.class}"
    lineas << "Nombre de Instancia:    #{ent.name.empty? ? '(Sin nombre)' : ent.name}"
    lineas << "Nombre de Definición:   #{cdef.name}"
    lineas << "Capa / Tag:             #{ent.layer.name}"
    lineas << "Visible en Modelo:      #{ent.visible?}"
    lineas << ""
    lineas << "--- 2. DIMENSIONES FÍSICAS TOTALES (BOUNDING BOX) ---"
    lineas << "Ancho (X):              #{bb.width.to_mm.round(2)} mm"
    lineas << "Profundidad (Y):        #{bb.height.to_mm.round(2)} mm"
    lineas << "Altura (Z):             #{bb.depth.to_mm.round(2)} mm"
    lineas << "Posición Centro:        X=#{ent.transformation.origin.x.to_mm.round(2)} mm, Y=#{ent.transformation.origin.y.to_mm.round(2)} mm, Z=#{ent.transformation.origin.z.to_mm.round(2)} mm"
    lineas << ""

    # Atributos dinámicos
    dict = 'dynamic_attributes'
    tipo_dc = ent.get_attribute(dict, 'tipo') || cdef.get_attribute(dict, 'tipo')
    lineas << "--- 3. CONFIGURACIÓN DINÁMICA (DC) ---"
    lineas << "Referencia Activa:      #{tipo_dc || '(No configurado)'}"
    
    # Subcomponentes
    sub_instancias = cdef.entities.grep(Sketchup::ComponentInstance)
    lineas << ""
    lineas << "--- 4. ESTADO DE VARIANTES (Total: #{sub_instancias.size} referencias) ---"
    
    sub_visibles = []
    sub_instancias.each do |sub|
      estado = sub.visible? ? "[VISIBLE]" : "  oculto "
      sbb = sub.bounds
      lineas << "  #{estado} #{sub.name.ljust(12)} -> BBox: #{sbb.width.to_mm.round(1)} x #{sbb.height.to_mm.round(1)} x #{sbb.depth.to_mm.round(1)} mm"
      sub_visibles << sub.name if sub.visible?
    end

    lineas << ""
    lineas << "--- 5. DIAGNÓSTICO DE INTEGRIDAD ---"
    if sub_visibles.size == 1
      lineas << "Comprobación de Visibilidad: CORRECTA (Exactamente 1 variante activa: #{sub_visibles.first})."
    elsif sub_visibles.empty?
      lineas << "ALERTA: Ninguna variante está visible. Sugerencia: Ejecutar redibujado o modificar tipo."
    else
      lineas << "ALERTA: Hay #{sub_visibles.size} variantes visibles a la vez (#{sub_visibles.join(', ')}). Deben ser mutuamente excluyentes."
    end

    motor_dc = defined?($dc_observers) && $dc_observers ? "ACTIVO Y OPERATIVO" : "NO DETECTADO / INACTIVO"
    lineas << "Motor Dynamic Components:    #{motor_dc}"
    lineas << "================================================================================"

    texto_reporte = lineas.join("\n")

    # 1. Imprimir en Consola Ruby
    puts texto_reporte

    # 2. Guardar archivo en disco
    ruta_guardado = File.join(File.dirname(__FILE__), "escaneo_conector.txt")
    begin
      File.open(ruta_guardado, "w:UTF-8") { |f| f.write(texto_reporte) }
    rescue => e
      puts "Aviso guardado archivo: #{e.message}"
    end

    # 3. Mostrar diálogo
    resumen = "ESCANEO DE CONECTOR COMPLETADO\n\n" +
              "Referencia Activa: #{tipo_dc || 'N/A'}\n" +
              "Dimensiones BBox: #{bb.width.to_mm.round(1)} x #{bb.height.to_mm.round(1)} x #{bb.depth.to_mm.round(1)} mm\n" +
              "Variantes detectadas: #{sub_instancias.size} (Visibles: #{sub_visibles.size})\n\n" +
              "Reporte guardado en:\n#{ruta_guardado}"

    UI.messagebox(resumen, MB_OK, "Auditoría Bônuit Conector")
  end

  # ----------------------------------------------------------------------------
  # EXPORTAR DEFINICIÓN DIRECTA A ARCHIVO FÍSICO .SKP (BIBLIOTECA)
  # ----------------------------------------------------------------------------
  def self.guardar_skp_biblioteca
    model = Sketchup.active_model
    defs = model.definitions
    pdef = defs["Bonuit_Conector_Dinamico"]

    unless pdef
      pdef = crear_conector_dinamico('CUBOCON3').definition
    end

    dir_biblio = File.join(File.dirname(__FILE__), "Biblioteca_SKP")
    Dir.mkdir(dir_biblio) unless Dir.exist?(dir_biblio)

    ruta_skp = File.join(dir_biblio, "Bonuit_Conector_Universal.skp")
    begin
      pdef.save_as(ruta_skp)
      UI.messagebox(
        "¡Componente Dinámico CUBOCON guardado como archivo físico .SKP con éxito!\n\n" +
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
    bonuit_m = menu.add_submenu("Bônuit Conector Dinámico")

    bonuit_m.add_item("1. Insertar Conector Dinámico Universal") {
      crear_conector_dinamico
    }
    bonuit_m.add_item("2. Cambiar Tipo de Conector Seleccionado...") {
      modificar_conector_seleccionado
    }
    bonuit_m.add_item("3. Actualizar / Reparar Opciones de Conector Seleccionado") {
      reparar_opciones_conector_seleccionado
    }
    
    rot_menu = bonuit_m.add_submenu("4. Girar Conector 90° en Nodo")
    rot_menu.add_item("Girar en Eje X (Rojo)") { girar_conector(:x) }
    rot_menu.add_item("Girar en Eje Y (Verde)") { girar_conector(:y) }
    rot_menu.add_item("Girar en Eje Z (Azul)") { girar_conector(:z) }

    bonuit_m.add_item("5. Escanear / Auditar Conector Seleccionado") {
      escanear_conector_seleccionado
    }
    bonuit_m.add_separator
    bonuit_m.add_item("6. Guardar Conector como Archivo .SKP en Biblioteca...") {
      guardar_skp_biblioteca
    }

    file_loaded(__FILE__)
  end

end # module BonuitConector
