# ==============================================================================
# PLUGIN OFICIAL / SCRIPT AUTOMATIZADOR: SISTEMA CUBO MODULAR BÔNUIT (MADECENTRO)
# Autor: Antigravity AI & Peter Ayala
# Compatibilidad: SketchUp 2017 a 2026+ (Ruby API)
# Unidades internas del sistema: Milímetros (mm)
# ==============================================================================

require 'sketchup.rb'

module BonuitCuboModular

  # ----------------------------------------------------------------------------
  # CONSTANTES TÉCNICAS OFICIALES SEGÚN FICHAS TÉCNICAS MADECENTRO / BÔNUIT
  # ----------------------------------------------------------------------------
  PERFIL_EXT   = 20.0.mm   # Ancho y alto exterior del tubo cuadrado
  PERFIL_INT   = 16.1.mm   # Ancho y alto interior hueco
  PERFIL_PARED = 1.95.mm   # Espesor de pared aluminio 6063
  BARRA_COMERCIAL = 3050.0.mm # Largo barra comercial (3.0 m útiles)

  PESTANA_111  = 5.0.mm    # Altura pestaña soporte tablero (total 25 mm)
  PESTANA_112  = 7.6.mm    # Altura pestaña soporte vidrio (total 27.6 mm)
  ALOJA_VIDRIO = 6.1.mm    # Luz libre para empaque EMPLAM112 y vidrio 6mm
  ANCHO_LIP_112 = 10.8.mm  # Largo pestaña superior retención vidrio

  CON_CUBO     = 20.0.mm   # Cubo central visible del conector en el nodo
  CON_ESPIGA   = 15.8.mm   # Ancho y alto sección espiga macho inserto
  CON_INSERTO  = 25.0.mm   # Profundidad de penetración en el perfil
  DESCUENTO_NODO = 20.0.mm # Descuento por cada nodo conector (40 mm total en tramo entre 2 nodos)
  PERFORACION_DIST = 18.0.mm # Distancia al centro de fijación tornillo 10x3/4" punta broca

  # ----------------------------------------------------------------------------
  # GESTIÓN DE MATERIALES Y CAPAS (TAGS)
  # ----------------------------------------------------------------------------
  def self.get_materials(model)
    mats = model.materials
    
    m_alum = mats['Bonuit_Aluminio_Negro'] || mats.add('Bonuit_Aluminio_Negro')
    m_alum.color = Sketchup::Color.new(32, 32, 32) # Negro mate satinado 80µ

    m_poly = mats['Bonuit_Policarbonato_Conector'] || mats.add('Bonuit_Policarbonato_Conector')
    m_poly.color = Sketchup::Color.new(18, 18, 18) # Policarbonato negro mate

    m_madera = mats['Bonuit_Tablero_Madera'] || mats.add('Bonuit_Tablero_Madera')
    m_madera.color = Sketchup::Color.new(185, 142, 100) # Simulación aglomerado 15/18mm

    m_vidrio = mats['Bonuit_Vidrio_Templado'] || mats.add('Bonuit_Vidrio_Templado')
    m_vidrio.color = Sketchup::Color.new(165, 195, 205)
    m_vidrio.alpha = 0.45

    { alum: m_alum, poly: m_poly, madera: m_madera, vidrio: m_vidrio }
  end

  def self.get_layers(model)
    layers = model.layers
    l_perfiles = layers['Bonuit - Perfiles'] || layers.add('Bonuit - Perfiles')
    l_conectores = layers['Bonuit - Conectores'] || layers.add('Bonuit - Conectores')
    l_estantes = layers['Bonuit - Tableros_Vidrios'] || layers.add('Bonuit - Tableros_Vidrios')
    { perfiles: l_perfiles, conectores: l_conectores, estantes: l_estantes }
  end

  # ----------------------------------------------------------------------------
  # CONSTRUCTOR DE GEOMETRÍA: PERFILES
  # ----------------------------------------------------------------------------
  def self.crear_geometria_perfil(entities, tipo, largo, mat)
    group = entities.add_group
    ents = group.entities

    # Crear sección exterior
    pts_ext = [
      Geom::Point3d.new(0, 0, 0),
      Geom::Point3d.new(PERFIL_EXT, 0, 0),
      Geom::Point3d.new(PERFIL_EXT, PERFIL_EXT, 0),
      Geom::Point3d.new(0, PERFIL_EXT, 0)
    ]
    face_ext = ents.add_face(pts_ext)

    # Crear hueco interior 16.1 x 16.1 mm
    delta = PERFIL_PARED
    pts_int = [
      Geom::Point3d.new(delta, delta, 0),
      Geom::Point3d.new(PERFIL_EXT - delta, delta, 0),
      Geom::Point3d.new(PERFIL_EXT - delta, PERFIL_EXT - delta, 0),
      Geom::Point3d.new(delta, PERFIL_EXT - delta, 0)
    ]
    face_int = ents.add_face(pts_int)
    face_int.erase! if face_int.valid? # Vaciar el hueco interior

    # Si es PERALM111: agregar pestaña vertical de 5 mm en cara exterior
    if tipo == :peralm111
      pts_p111 = [
        Geom::Point3d.new(0, PERFIL_EXT, 0),
        Geom::Point3d.new(PERFIL_PARED, PERFIL_EXT, 0),
        Geom::Point3d.new(PERFIL_PARED, PERFIL_EXT + PESTANA_111, 0),
        Geom::Point3d.new(0, PERFIL_EXT + PESTANA_111, 0)
      ]
      face_p111 = ents.add_face(pts_p111)
      # Combinar con cara exterior antes de extruir
    elsif tipo == :peralm112
      # Canal en U para vidrio
      pts_p112_v = [
        Geom::Point3d.new(0, PERFIL_EXT, 0),
        Geom::Point3d.new(1.5.mm, PERFIL_EXT, 0),
        Geom::Point3d.new(1.5.mm, PERFIL_EXT + PESTANA_112, 0),
        Geom::Point3d.new(0, PERFIL_EXT + PESTANA_112, 0)
      ]
      ents.add_face(pts_p112_v)
      pts_p112_h = [
        Geom::Point3d.new(1.5.mm, PERFIL_EXT + PESTANA_112 - 1.5.mm, 0),
        Geom::Point3d.new(ANCHO_LIP_112, PERFIL_EXT + PESTANA_112 - 1.5.mm, 0),
        Geom::Point3d.new(ANCHO_LIP_112, PERFIL_EXT + PESTANA_112, 0),
        Geom::Point3d.new(1.5.mm, PERFIL_EXT + PESTANA_112, 0)
      ]
      ents.add_face(pts_p112_h)
    end

    # Extruir caras a lo largo de Z
    ents.grep(Sketchup::Face).each do |f|
      if f.normal.z < 0
        f.pushpull(largo)
      elsif f.normal.z > 0
        f.pushpull(-largo)
      end
    end

    group.material = mat
    group
  end

  # ----------------------------------------------------------------------------
  # CONSTRUCTOR DE GEOMETRÍA: CONECTORES
  # ----------------------------------------------------------------------------
  def self.crear_geometria_conector(entities, ref, mat)
    group = entities.add_group
    ents = group.entities

    c = CON_CUBO / 2.0      # 10 mm
    e = CON_ESPIGA / 2.0    # 7.9 mm
    ins = CON_INSERTO       # 25 mm

    # 1. Cubo central visible 20x20x20 centrado en origen (-10 a +10 mm)
    pts_cubo = [
      Geom::Point3d.new(-c, -c, -c),
      Geom::Point3d.new( c, -c, -c),
      Geom::Point3d.new( c,  c, -c),
      Geom::Point3d.new(-c,  c, -c)
    ]
    face_c = ents.add_face(pts_cubo)
    face_c.pushpull(-CON_CUBO)

    # 2. Direcciones de espigas según referencia
    # Direcciones posibles: :px, :nx, :py, :ny, :pz, :nz
    direcciones = case ref
    when :cubocon1 then [:pz, :nz]                       # 2 vías recta
    when :cubocon2 then [:px, :py]                       # 2 vías en L
    when :cubocon3 then [:px, :py, :nz]                  # 3 vías esquina triaxial
    when :cubocon4 then [:px, :py, :pz, :nz]             # 4 vías columna + 2 vigas
    when :cubocon5 then [:px, :nx, :py, :pz, :nz]        # 5 vías columna + T horizontal
    when :cubocon6 then [:px, :nx, :py, :ny, :pz, :nz]   # 6 vías cruz 3D completa
    when :cubocon7 then [:px, :nx, :py]                  # 3 vías en T plana
    when :cubocon8 then [:px, :nx, :py, :ny]             # 4 vías en cruz plana
    when :cubocon9 then [:pz]                            # Pata inclinada
    when :cubocon10 then [:pz]                           # Pata nivelador
    else []
    end

    direcciones.each do |dir|
      case dir
      when :px
        p_face = ents.add_face([
          Geom::Point3d.new(c, -e, -e),
          Geom::Point3d.new(c,  e, -e),
          Geom::Point3d.new(c,  e,  e),
          Geom::Point3d.new(c, -e,  e)
        ])
        p_face.pushpull(-ins) if p_face.valid?
      when :nx
        p_face = ents.add_face([
          Geom::Point3d.new(-c, -e, -e),
          Geom::Point3d.new(-c, -e,  e),
          Geom::Point3d.new(-c,  e,  e),
          Geom::Point3d.new(-c,  e, -e)
        ])
        p_face.pushpull(-ins) if p_face.valid?
      when :py
        p_face = ents.add_face([
          Geom::Point3d.new(-e, c, -e),
          Geom::Point3d.new(-e, c,  e),
          Geom::Point3d.new( e, c,  e),
          Geom::Point3d.new( e, c, -e)
        ])
        p_face.pushpull(-ins) if p_face.valid?
      when :ny
        p_face = ents.add_face([
          Geom::Point3d.new(-e, -c, -e),
          Geom::Point3d.new( e, -c, -e),
          Geom::Point3d.new( e, -c,  e),
          Geom::Point3d.new(-e, -c,  e)
        ])
        p_face.pushpull(-ins) if p_face.valid?
      when :pz
        p_face = ents.add_face([
          Geom::Point3d.new(-e, -e, c),
          Geom::Point3d.new( e, -e, c),
          Geom::Point3d.new( e,  e, c),
          Geom::Point3d.new(-e,  e, c)
        ])
        p_face.pushpull(-ins) if p_face.valid?
      when :nz
        p_face = ents.add_face([
          Geom::Point3d.new(-e, -e, -c),
          Geom::Point3d.new(-e,  e, -c),
          Geom::Point3d.new( e,  e, -c),
          Geom::Point3d.new( e, -e, -c)
        ])
        p_face.pushpull(-ins) if p_face.valid?
      end
    end

    group.material = mat
    group
  end

  # ----------------------------------------------------------------------------
  # GENERAR BIBLIOTECA COMPLETA DE COMPONENTES EN EL MODELO
  # ----------------------------------------------------------------------------
  def self.crear_biblioteca_componentes
    model = Sketchup.active_model
    model.start_operation("Generar Biblioteca Bônuit", true)

    mats = get_materials(model)
    layers = get_layers(model)
    defs = model.definitions

    x_offset = 0.0.mm
    y_offset = 0.0.mm
    spacing = 150.0.mm

    items_perfiles = [
      { name: "PERALM110 - Perfil Principal 300mm", tipo: :peralm110 },
      { name: "PERALM111 - Perfil Soporte Tablero 300mm", tipo: :peralm111 },
      { name: "PERALM112 - Perfil Soporte Vidrio 300mm", tipo: :peralm112 }
    ]

    items_conectores = [
      { name: "CUBOCON1 - Conector 2 Vias Recta (70mm)", ref: :cubocon1 },
      { name: "CUBOCON2 - Conector 2 Vias en L (45x45mm)", ref: :cubocon2 },
      { name: "CUBOCON3 - Conector 3 Vias Esquina (45x45x45mm)", ref: :cubocon3 },
      { name: "CUBOCON4 - Conector 4 Vias Columna Pasante", ref: :cubocon4 },
      { name: "CUBOCON5 - Conector 5 Vias Columna T", ref: :cubocon5 },
      { name: "CUBOCON6 - Conector 6 Vias Cruz 3D", ref: :cubocon6 },
      { name: "CUBOCON7 - Conector 3 Vias en T Plana", ref: :cubocon7 },
      { name: "CUBOCON8 - Conector 4 Vias en Cruz Plana", ref: :cubocon8 },
      { name: "CUBOCON9 - Pata Inclinada 5 Grados", ref: :cubocon9 },
      { name: "CUBOCON10 - Pata Nivelador Rosca 5/16", ref: :cubocon10 }
    ]

    # Generar Perfiles
    items_perfiles.each_with_index do |p, i|
      cdef = defs.add(p[:name])
      crear_geometria_perfil(cdef.entities, p[:tipo], 300.0.mm, mats[:alum])
      t = Geom::Transformation.new(Geom::Point3d.new(i * spacing, 0, 0))
      inst = model.active_entities.add_instance(cdef, t)
      inst.layer = layers[:perfiles]
    end

    # Generar Conectores en la siguiente fila
    items_conectores.each_with_index do |c, i|
      cdef = defs.add(c[:name])
      crear_geometria_conector(cdef.entities, c[:ref], mats[:poly])
      t = Geom::Transformation.new(Geom::Point3d.new((i % 5) * spacing, 200.0.mm + (i / 5) * spacing, 10.0.mm))
      inst = model.active_entities.add_instance(cdef, t)
      inst.layer = layers[:conectores]
    end

    model.commit_operation
    UI.messagebox("¡Biblioteca oficial Bônuit generada con éxito!\nSe crearon 3 perfiles y 10 conectores oficiales listos para usar.")
  end

  # ----------------------------------------------------------------------------
  # GENERADOR PARAMÉTRICO DE ESTRUCTURAS Y MUEBLES MODULARES
  # ----------------------------------------------------------------------------
  def self.dialogo_generador_estructura
    prompts = [
      "Ancho total exterior (mm):",
      "Altura total exterior (mm):",
      "Profundidad exterior (mm):",
      "Módulos / Columnas en X:",
      "Módulos / Pisos en Z:",
      "Tipo de perfil en vigas:",
      "Niveladores inferiores CUBOCON10:",
      "Estantes / Baldas:"
    ]
    defaults = [
      "800",
      "1200",
      "400",
      "2",
      "3",
      "PERALM111 (Soporte Tablero)",
      "Sí",
      "Aglomerado 18 mm"
    ]
    listas = [
      "",
      "",
      "",
      "1|2|3|4|5|6",
      "1|2|3|4|5|6",
      "PERALM110 (Principal)|PERALM111 (Soporte Tablero)|PERALM112 (Soporte Vidrio)",
      "Sí|No",
      "Ninguno|Aglomerado 15 mm|Aglomerado 18 mm|Vidrio templado 6 mm"
    ]

    input = UI.inputbox(prompts, defaults, listas, "Bônuit: Diseñar Estructura Modular 3D")
    return unless input

    ancho_total = input[0].to_f.mm
    alto_total  = input[1].to_f.mm
    prof_total  = input[2].to_f.mm
    nx          = input[3].to_i
    nz          = input[4].to_i
    tipo_viga   = case input[5]
                  when /PERALM111/ then :peralm111
                  when /PERALM112/ then :peralm112
                  else :peralm110
                  end
    lleva_patas = (input[6] == "Sí")
    tipo_estante = input[7]

    generar_estructura(ancho_total, alto_total, prof_total, nx, nz, tipo_viga, lleva_patas, tipo_estante)
  end

  def self.generar_estructura(ancho, alto, prof, nx, nz, tipo_viga, lleva_patas, tipo_estante)
    model = Sketchup.active_model
    model.start_operation("Generar Estructura Bônuit", true)

    mats = get_materials(model)
    layers = get_layers(model)
    main_group = model.active_entities.add_group
    main_group.name = "Mueble_Cubo_Bonuit_#{ancho.to_mm.to_i}x#{alto.to_mm.to_i}x#{prof.to_mm.to_i}mm"
    ents = main_group.entities

    # Paso entre centros de nodos
    # Los nodos ocupan 20 mm cada uno.
    # Posiciones X: 0, 1, ..., nx
    # Posiciones Y: 0, 1 (frontal y trasera)
    # Posiciones Z: 0, 1, ..., nz
    dx = (ancho - PERFIL_EXT) / nx
    dy = prof - PERFIL_EXT
    dz = (alto - PERFIL_EXT) / nz

    # 1. GENERAR CONECTORES EN CADA NODO
    (0..nx).each do |ix|
      (0..1).each do |iy|
        (0..nz).each do |iz|
          x_pos = ix * dx + (PERFIL_EXT / 2.0)
          y_pos = iy * dy + (PERFIL_EXT / 2.0)
          z_pos = iz * dz + (PERFIL_EXT / 2.0)

          # Determinar tipo de conector según posición topológica
          es_piso_inf = (iz == 0)
          es_techo_sup = (iz == nz)
          es_extremo_x = (ix == 0 || ix == nx)

          ref_con = :cubocon3 # Default esquina 3D

          if es_piso_inf && lleva_patas
            ref_con = :cubocon10 # Pata nivelador
          elsif es_techo_sup || es_piso_inf
            ref_con = es_extremo_x ? :cubocon3 : :cubocon4
          else
            ref_con = es_extremo_x ? :cubocon4 : :cubocon6
          end

          c_grp = crear_geometria_conector(ents, ref_con, mats[:poly])
          c_grp.transformation = Geom::Transformation.new(Geom::Point3d.new(x_pos, y_pos, z_pos))
          c_grp.layer = layers[:conectores]
        end
      end
    end

    # 2. GENERAR VIGAS HORIZONTALES X (Lados frontales y traseros)
    # Descuento de 40 mm por vano entre dos nodos
    largo_x = dx - (2.0 * (PERFIL_EXT / 2.0)) # dx - 20 mm = vano neto entre caras de cubo conector
    largo_x_corte = dx - (2.0 * (PERFIL_EXT / 2.0)) # El tubo apoya directamente contra el cubo

    (0...nx).each do |ix|
      (0..1).each do |iy|
        (0..nz).each do |iz|
          x_start = ix * dx + PERFIL_EXT
          y_start = iy * dy
          z_start = iz * dz

          v_grp = crear_geometria_perfil(ents, tipo_viga, largo_x_corte, mats[:alum])
          # Rotar para que se extienda a lo largo de X
          tr = Geom::Transformation.rotation(Geom::Point3d.new(0,0,0), Geom::Vector3d.new(0, 1, 0), 90.degrees)
          tt = Geom::Transformation.translation(Geom::Vector3d.new(x_start, y_start, z_start))
          v_grp.transformation = tt * tr
          v_grp.layer = layers[:perfiles]
          v_grp.name = "Perfil_X_L#{largo_x_corte.to_mm.round}mm"
        end
      end
    end

    # 3. GENERAR VIGAS DE PROFUNDIDAD Y (Costados laterales)
    largo_y_corte = dy - (2.0 * (PERFIL_EXT / 2.0))
    (0..nx).each do |ix|
      (0..nz).each do |iz|
        x_start = ix * dx
        y_start = PERFIL_EXT
        z_start = iz * dz

        v_grp = crear_geometria_perfil(ents, :peralm110, largo_y_corte, mats[:alum])
        # Rotar para que se extienda a lo largo de Y
        tr = Geom::Transformation.rotation(Geom::Point3d.new(0,0,0), Geom::Vector3d.new(1, 0, 0), -90.degrees)
        tt = Geom::Transformation.translation(Geom::Vector3d.new(x_start, y_start, z_start))
        v_grp.transformation = tt * tr
        v_grp.layer = layers[:perfiles]
        v_grp.name = "Perfil_Y_L#{largo_y_corte.to_mm.round}mm"
      end
    end

    # 4. GENERAR COLUMNAS VERTICALES Z
    largo_z_corte = dz - (2.0 * (PERFIL_EXT / 2.0))
    (0..nx).each do |ix|
      (0..1).each do |iy|
        (0...nz).each do |iz|
          x_start = ix * dx
          y_start = iy * dy
          z_start = iz * dz + PERFIL_EXT

          v_grp = crear_geometria_perfil(ents, :peralm110, largo_z_corte, mats[:alum])
          tt = Geom::Transformation.translation(Geom::Vector3d.new(x_start, y_start, z_start))
          v_grp.transformation = tt
          v_grp.layer = layers[:perfiles]
          v_grp.name = "Perfil_Z_L#{largo_z_corte.to_mm.round}mm"
        end
      end
    end

    # 5. GENERAR ESTANTES / BALDAS (SI SE SOLICITÓ)
    if tipo_estante =~ /Aglomerado/ || tipo_estante =~ /Vidrio/
      espesor_e = (tipo_estante =~ /15/) ? 15.0.mm : ((tipo_estante =~ /18/) ? 18.0.mm : 6.0.mm)
      mat_e = (tipo_estante =~ /Vidrio/) ? mats[:vidrio] : mats[:madera]

      (0...nx).each do |ix|
        (0...nz).each do |iz|
          x_e = ix * dx + PERFIL_EXT + 1.0.mm
          y_e = PERFIL_EXT + 1.0.mm
          z_e = (iz + 1) * dz # Sobre el nivel
          w_e = dx - PERFIL_EXT - 2.0.mm
          d_e = dy - PERFIL_EXT - 2.0.mm

          # Crear sólido de tablero
          t_grp = ents.add_group
          t_face = t_grp.entities.add_face([
            Geom::Point3d.new(x_e, y_e, z_e),
            Geom::Point3d.new(x_e + w_e, y_e, z_e),
            Geom::Point3d.new(x_e + w_e, y_e + d_e, z_e),
            Geom::Point3d.new(x_e, y_e + d_e, z_e)
          ])
          t_face.pushpull(espesor_e) if t_face.valid?
          t_grp.material = mat_e
          t_grp.layer = layers[:estantes]
          t_grp.name = "Estante_#{w_e.to_mm.round}x#{d_e.to_mm.round}x#{espesor_e.to_mm.round}mm"
        end
      end
    end

    model.commit_operation

    # Calcular y mostrar reporte BOM instantáneo
    mostrar_resumen_despiece(ancho, alto, prof, nx, nz, largo_x_corte, largo_y_corte, largo_z_corte, tipo_viga)
  end

  # ----------------------------------------------------------------------------
  # CÁLCULO DE DESPIECE, CORTE Y CONECTORES (BOM)
  # ----------------------------------------------------------------------------
  def self.mostrar_resumen_despiece(ancho, alto, prof, nx, nz, lx, ly, lz, tipo_viga)
    cant_x = nx * 2 * (nz + 1)
    cant_y = (nx + 1) * 2 * (nz + 1)
    cant_z = (nx + 1) * 2 * nz
    total_nodos = (nx + 1) * 2 * (nz + 1)

    total_m_x = (cant_x * lx.to_m).round(2)
    total_m_y = (cant_y * ly.to_m).round(2)
    total_m_z = (cant_z * lz.to_m).round(2)
    total_m_general = (total_m_x + total_m_y + total_m_z).round(2)
    barras_3m = (total_m_general / 3.0).ceil

    msg = "====================================================\n"
    msg += "     REPORTE DE DESPIECE - SISTEMA BÔNUIT\n"
    msg += "====================================================\n"
    msg += "Dimensiones: #{ancho.to_mm.round} x #{alto.to_mm.round} x #{prof.to_mm.round} mm\n"
    msg += "Módulos: #{nx} columnas en X | #{nz} niveles en Z\n\n"
    msg += "LISTA DE CORTES (Con descuento de nodo 40mm aplicado):\n"
    msg += "- #{cant_x} perfiles (#{tipo_viga.to_s.upcase}) de #{lx.to_mm.round} mm (Vigas X)\n"
    msg += "- #{cant_y} perfiles (PERALM110) de #{ly.to_mm.round} mm (Profundidad Y)\n"
    msg += "- #{cant_z} perfiles (PERALM110) de #{lz.to_mm.round} mm (Columnas Z)\n\n"
    msg += "RESUMEN DE MATERIAL:\n"
    msg += "- Metros lineales totales: #{total_m_general} m\n"
    msg += "- Barras comerciales de 3.05m sugeridas: #{barras_3m} barras\n"
    msg += "- Nodos conectores CUBOCON totales: #{total_nodos} unidades\n"
    msg += "- Tornillos 10x3/4 autoperforantes sugeridos: #{total_nodos * 3} und\n"
    msg += "===================================================="

    UI.messagebox(msg, MB_MULTILINE, "Despiece Oficial Bônuit")
  end

  # ----------------------------------------------------------------------------
  # MENÚ DE SKETCHUP
  # ----------------------------------------------------------------------------
  unless file_loaded?(__FILE__)
    menu = UI.menu("Plugins")
    bonuit_menu = menu.add_submenu("Bônuit - Cubo Modular")
    
    bonuit_menu.add_item("1. Cargar Biblioteca de Componentes Oficiales") {
      crear_biblioteca_componentes
    }
    bonuit_menu.add_item("2. Diseñar Estructura Modular Paramétrica 3D...") {
      dialogo_generador_estructura
    }
    
    file_loaded(__FILE__)
  end

end # module BonuitCuboModular
