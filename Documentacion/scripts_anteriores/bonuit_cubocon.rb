# ==============================================================================
# PLUGIN OFICIAL UNIFICADO: BÔNUIT CUBOCON (MADECENTRO)
# Archivo: bonuit_cubocon.rb
# Compatible con: SketchUp 2017 a 2026+ (Ruby API & Dynamic Components)
# Unidades del sistema: Milímetros (mm)
# ==============================================================================

require 'sketchup.rb'

module BonuitCubocon

  # ----------------------------------------------------------------------------
  # CONSTANTES DE COTAS OFICIALES TÉCNICAS (MADECENTRO)
  # ----------------------------------------------------------------------------
  # Perfiles
  PERFIL_EXT    = 20.0.mm   # 20.00 mm exterior
  PERFIL_INT    = 16.1.mm   # 16.10 mm interior
  PERFIL_PARED  = 1.95.mm   # Espesor pared aluminio 6063
  PESTANA_111   = 5.0.mm    # Pestaña vertical soporte tablero (altura total 25 mm)
  PESTANA_112   = 7.6.mm    # Pestaña vertical canal U vidrio (altura total 27.6 mm)
  ANCHO_LIP_112 = 10.8.mm   # Pestaña horizontal de retención vidrio
  ESPESOR_112   = 1.50.mm   # Espesor pared canal U (1.50 mm)
  LARGO_DEFECTO = 500.0.mm  # Largo inicial por defecto (500 mm)

  # Conectores
  CUBO_VIS      = 20.0.mm   # Cubo central visible de 20 x 20 x 20 mm
  CUBO_HALF     = 10.0.mm   # Semi-lado del cubo central (10 mm)
  ESPIGA_SEC    = 15.8.mm   # Sección cuadrada de la espiga macho
  ESPIGA_HALF   = 7.9.mm    # Semi-lado de la espiga macho
  ESPIGA_LEN    = 25.0.mm   # Longitud de penetración útil en el perfil

  # ----------------------------------------------------------------------------
  # 1. GESTIÓN COMPARTIDA DE MATERIALES Y CAPAS (TAGS)
  # ----------------------------------------------------------------------------
  def self.obtener_materiales(model)
    mats = model.materials
    
    # Aluminio negro mate satinado 80µ
    m_alum = mats['Bonuit_Aluminio_Negro'] || mats.add('Bonuit_Aluminio_Negro')
    m_alum.color = Sketchup::Color.new(30, 30, 30)

    # Policarbonato negro mate para conectores
    m_poly = mats['Bonuit_Policarbonato_Conector'] || mats.add('Bonuit_Policarbonato_Conector')
    m_poly.color = Sketchup::Color.new(18, 18, 18)

    # Tablero aglomerado 15/18 mm
    m_madera = mats['Bonuit_Tablero_Madera'] || mats.add('Bonuit_Tablero_Madera')
    m_madera.color = Sketchup::Color.new(185, 142, 100)

    # Vidrio templado 6 mm
    m_vidrio = mats['Bonuit_Vidrio_Templado'] || mats.add('Bonuit_Vidrio_Templado')
    m_vidrio.color = Sketchup::Color.new(165, 195, 205)
    m_vidrio.alpha = 0.45

    { alum: m_alum, poly: m_poly, madera: m_madera, vidrio: m_vidrio }
  end

  def self.obtener_capas(model)
    layers = model.layers
    l_perfiles = layers['Bonuit - Perfiles'] || layers.add('Bonuit - Perfiles')
    l_conectores = layers['Bonuit - Conectores'] || layers.add('Bonuit - Conectores')
    l_estantes = layers['Bonuit - Tableros_Vidrios'] || layers.add('Bonuit - Tableros_Vidrios')
    { perfiles: l_perfiles, conectores: l_conectores, estantes: l_estantes }
  end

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

  # ============================================================================
  # 2. MÓDULO INDEPENDIENTE: PERFILES DINÁMICOS
  # ============================================================================
  module Perfil

    # Geometría PERALM110: Tubo cuadrado 20x20 mm, pared 1.95 mm, interior 16.1x16.1 mm
    def self.generar_geometria_110(entities, largo, mat)
      pts_ext = [
        Geom::Point3d.new(0, 0, 0),
        Geom::Point3d.new(PERFIL_EXT, 0, 0),
        Geom::Point3d.new(PERFIL_EXT, PERFIL_EXT, 0),
        Geom::Point3d.new(0, PERFIL_EXT, 0)
      ]
      f_ext = entities.add_face(pts_ext)

      d = PERFIL_PARED
      pts_int = [
        Geom::Point3d.new(d, d, 0),
        Geom::Point3d.new(PERFIL_EXT - d, d, 0),
        Geom::Point3d.new(PERFIL_EXT - d, PERFIL_EXT - d, 0),
        Geom::Point3d.new(d, PERFIL_EXT - d, 0)
      ]
      f_int = entities.add_face(pts_int)
      f_int.erase! if f_int && f_int.valid?

      face = entities.grep(Sketchup::Face).find { |f| f.valid? }
      if face
        face.material = mat
        face.back_material = mat
        face.pushpull(-largo)
      end
    end

    # Geometría PERALM111: Base 20x20 mm + pestaña de 5 mm en cara superior (alto 25 mm)
    def self.generar_geometria_111(entities, largo, mat)
      pts_ext = [
        Geom::Point3d.new(0, 0, 0),
        Geom::Point3d.new(PERFIL_EXT, 0, 0),
        Geom::Point3d.new(PERFIL_EXT, PERFIL_EXT, 0),
        Geom::Point3d.new(PERFIL_PARED, PERFIL_EXT, 0),
        Geom::Point3d.new(PERFIL_PARED, PERFIL_EXT + PESTANA_111, 0),
        Geom::Point3d.new(0, PERFIL_EXT + PESTANA_111, 0)
      ]
      f_ext = entities.add_face(pts_ext)

      d = PERFIL_PARED
      pts_int = [
        Geom::Point3d.new(d, d, 0),
        Geom::Point3d.new(PERFIL_EXT - d, d, 0),
        Geom::Point3d.new(PERFIL_EXT - d, PERFIL_EXT - d, 0),
        Geom::Point3d.new(d, PERFIL_EXT - d, 0)
      ]
      f_int = entities.add_face(pts_int)
      f_int.erase! if f_int && f_int.valid?

      face = entities.grep(Sketchup::Face).find { |f| f.valid? }
      if face
        face.material = mat
        face.back_material = mat
        face.pushpull(-largo)
      end
    end

    # Geometría PERALM112: Base 20x20 mm + canal en U de 7.6 mm para vidrio (alto 27.6 mm)
    def self.generar_geometria_112(entities, largo, mat)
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

      d = PERFIL_PARED
      pts_int = [
        Geom::Point3d.new(d, d, 0),
        Geom::Point3d.new(PERFIL_EXT - d, d, 0),
        Geom::Point3d.new(PERFIL_EXT - d, PERFIL_EXT - d, 0),
        Geom::Point3d.new(d, PERFIL_EXT - d, 0)
      ]
      f_int = entities.add_face(pts_int)
      f_int.erase! if f_int && f_int.valid?

      face = entities.grep(Sketchup::Face).find { |f| f.valid? }
      if face
        face.material = mat
        face.back_material = mat
        face.pushpull(-largo)
      end
    end

    def self.crear_perfil_dinamico(largo_inicial = LARGO_DEFECTO, tipo_inicial = 'PERALM110')
      model = Sketchup.active_model
      begin
        model.start_operation("Crear Perfil Dinamico Bonuit", true)

        mats = BonuitCubocon.obtener_materiales(model)
        capas = BonuitCubocon.obtener_capas(model)
        defs = model.definitions

        nombre_padre = "Bonuit_Perfil_Dinamico"
        pdef = defs[nombre_padre] || defs.add(nombre_padre)
        pdef.entities.clear!
        pdef.description = "Perfil modular de aluminio Bonuit (Madecentro) con control dinámico de tipo y longitud."

        # Subcomponentes
        def_110 = defs["PERALM110_Sub"] || defs.add("PERALM110_Sub")
        def_110.entities.clear!
        generar_geometria_110(def_110.entities, largo_inicial, mats[:alum])

        def_111 = defs["PERALM111_Sub"] || defs.add("PERALM111_Sub")
        def_111.entities.clear!
        generar_geometria_111(def_111.entities, largo_inicial, mats[:alum])

        def_112 = defs["PERALM112_Sub"] || defs.add("PERALM112_Sub")
        def_112.entities.clear!
        generar_geometria_112(def_112.entities, largo_inicial, mats[:alum])

        t_cero = Geom::Transformation.new
        inst_110 = pdef.entities.add_instance(def_110, t_cero)
        inst_110.name = "PERALM110"
        inst_110.visible = (tipo_inicial == 'PERALM110')

        inst_111 = pdef.entities.add_instance(def_111, t_cero)
        inst_111.name = "PERALM111"
        inst_111.visible = (tipo_inicial == 'PERALM111')

        inst_112 = pdef.entities.add_instance(def_112, t_cero)
        inst_112.name = "PERALM112"
        inst_112.visible = (tipo_inicial == 'PERALM112')

        # Atributos dinámicos en el padre
        dict = 'dynamic_attributes'
        largo_mm_num = largo_inicial.to_mm.to_f
        largo_pulg = largo_inicial.to_inch.to_f
        opciones_str = 'Principal 20x20 (PERALM110)=PERALM110&Soporte Tablero 25x20 (PERALM111)=PERALM111&Soporte Vidrio 27.6x20 (PERALM112)=PERALM112'

        pdef.set_attribute(dict, '_name', 'Bonuit - Perfil Paramétrico')
        pdef.set_attribute(dict, 'description', 'Perfil modular de aluminio Bonuit con tipo y largo dinámicos.')

        pdef.set_attribute(dict, 'tipo', tipo_inicial)
        pdef.set_attribute(dict, '_tipo_label', 'Tipo de Perfil')
        pdef.set_attribute(dict, '_tipo_formlabel', 'Tipo de Perfil')
        pdef.set_attribute(dict, '_tipo_units', 'STRING')
        pdef.set_attribute(dict, '_tipo_access', 'LIST')
        pdef.set_attribute(dict, '_tipo_options', opciones_str)

        pdef.set_attribute(dict, 'largo_mm', largo_mm_num)
        pdef.set_attribute(dict, '_largo_mm_label', 'Largo del Perfil (mm)')
        pdef.set_attribute(dict, '_largo_mm_formlabel', 'Largo del Perfil (mm) [50 - 3050]')
        pdef.set_attribute(dict, '_largo_mm_units', 'FLOAT')
        pdef.set_attribute(dict, '_largo_mm_access', 'TEXTBOX')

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

        pdef.set_attribute(dict, '_scaletool', 32) # Solo escala en Z

        # Configurar subcomponentes
        configurar_sub_dc(inst_110, def_110, 'PERALM110', 20.0, 20.0, largo_pulg)
        configurar_sub_dc(inst_111, def_111, 'PERALM111', 20.0, 25.0, largo_pulg)
        configurar_sub_dc(inst_112, def_112, 'PERALM112', 20.0, 27.6, largo_pulg)

        # Instanciar en modelo
        instancia_padre = model.active_entities.add_instance(pdef, Geom::Transformation.new(Geom::Point3d.new(0, 0, 0)))
        instancia_padre.name = "Perfil_Bonuit_#{tipo_inicial}_#{largo_mm_num.round}mm"
        instancia_padre.layer = capas[:perfiles]

        instancia_padre.set_attribute(dict, 'tipo', tipo_inicial)
        instancia_padre.set_attribute(dict, '_tipo_label', 'Tipo de Perfil')
        instancia_padre.set_attribute(dict, '_tipo_formlabel', 'Tipo de Perfil')
        instancia_padre.set_attribute(dict, '_tipo_units', 'STRING')
        instancia_padre.set_attribute(dict, '_tipo_access', 'LIST')
        instancia_padre.set_attribute(dict, '_tipo_options', opciones_str)
        instancia_padre.set_attribute(dict, 'largo_mm', largo_mm_num)
        instancia_padre.set_attribute(dict, 'lenz', largo_pulg)

        BonuitCubocon.redibujar_dc(instancia_padre)
        model.commit_operation

        model.selection.clear
        model.selection.add(instancia_padre)

        UI.messagebox(
          "¡Perfil Dinámico Bônuit creado con éxito!\n\n" +
          "Referencia: #{tipo_inicial}\n" +
          "Largo: #{largo_mm_num.round} mm\n\n" +
          "Puedes modificarlo desde 'Opciones de Componente'.",
          MB_OK,
          "Bônuit Cubocon"
        )
        instancia_padre
      rescue => e
        model.abort_operation
        puts "ERROR en Crear Perfil: #{e.message}\n#{e.backtrace.join("\n")}"
        UI.messagebox("Error al crear perfil: #{e.message}")
        nil
      end
    end

    def self.configurar_sub_dc(inst, cdef, ref_name, ancho_mm, alto_mm, lenz_pulg)
      dict = 'dynamic_attributes'
      [inst, cdef].each do |target|
        target.set_attribute(dict, '_name', "#{ref_name}_Seccion")
        target.set_attribute(dict, 'hidden', (ref_name == 'PERALM110' ? 0 : 1))
        target.set_attribute(dict, '_hidden_formula', "IF(Parent!tipo=\"#{ref_name}\", 0, 1)")
        target.set_attribute(dict, '_hidden_units', 'BOOLEAN')
        target.set_attribute(dict, '_hidden_access', 'NONE')

        target.set_attribute(dict, 'lenz', lenz_pulg)
        target.set_attribute(dict, '_lenz_formula', 'Parent!lenz')
        target.set_attribute(dict, '_lenz_units', 'INCHES')
        target.set_attribute(dict, '_lenz_access', 'NONE')

        target.set_attribute(dict, 'lenx', ancho_mm / 25.4)
        target.set_attribute(dict, '_lenx_formula', (ancho_mm / 25.4).to_s)
        target.set_attribute(dict, '_lenx_units', 'INCHES')
        target.set_attribute(dict, '_lenx_access', 'NONE')

        target.set_attribute(dict, 'leny', alto_mm / 25.4)
        target.set_attribute(dict, '_leny_formula', (alto_mm / 25.4).to_s)
        target.set_attribute(dict, '_leny_units', 'INCHES')
        target.set_attribute(dict, '_leny_access', 'NONE')

        target.set_attribute(dict, 'x', 0.0)
        target.set_attribute(dict, '_x_formula', '0')
        target.set_attribute(dict, 'y', 0.0)
        target.set_attribute(dict, '_y_formula', '0')
        target.set_attribute(dict, 'z', 0.0)
        target.set_attribute(dict, '_z_formula', '0')
      end
    end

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
        UI.messagebox("El largo debe estar entre 20 mm y 3050 mm (barra comercial).")
        return
      end

      model.start_operation("Modificar Perfil Bonuit", true)

      largo_pulg = (nuevo_largo.mm).to_inch.to_f
      opciones_str = 'Principal 20x20 (PERALM110)=PERALM110&Soporte Tablero 25x20 (PERALM111)=PERALM111&Soporte Vidrio 27.6x20 (PERALM112)=PERALM112'

      [ent, cdef].each do |target|
        target.set_attribute(dict, 'tipo', nuevo_tipo)
        target.set_attribute(dict, '_tipo_options', opciones_str)
        target.set_attribute(dict, 'largo_mm', nuevo_largo)
        target.set_attribute(dict, 'lenz', largo_pulg)
      end

      ent.name = "Perfil_Bonuit_#{nuevo_tipo}_#{nuevo_largo.round}mm"

      cdef.entities.grep(Sketchup::ComponentInstance).each do |sub|
        es_activo = (sub.name == nuevo_tipo)
        sub.visible = es_activo
        sub.set_attribute(dict, 'hidden', (es_activo ? 0 : 1))
        sub.set_attribute(dict, '_hidden_formula', "IF(Parent!tipo=\"#{sub.name}\", 0, 1)")
        sub.set_attribute(dict, 'lenz', largo_pulg)
      end

      BonuitCubocon.redibujar_dc(ent)
      model.commit_operation

      UI.messagebox("¡Perfil actualizado con éxito!\nTipo: #{nuevo_tipo}\nLargo: #{nuevo_largo} mm")
    end

  end # module Perfil

  # ============================================================================
  # 3. MÓDULO INDEPENDIENTE: CONECTORES DINÁMICOS (9 VARIANTES OFICIALES)
  # ============================================================================
  module Conector

    # Constructor matemático de prisma ortogonal libre de colisiones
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

    def self.generar_conector_estandar(entities, direcciones, mat)
      c = CUBO_HALF   # 10 mm
      e = ESPIGA_HALF # 7.9 mm
      ins = ESPIGA_LEN # 25 mm

      # 1. Cubo central visible 20x20x20 mm
      crear_prisma(entities, -c, c, -c, c, -c, c, mat)

      # 2. Espigas macho (15.8 x 15.8 mm x 25 mm)
      direcciones.each do |dir|
        case dir
        when :px then crear_prisma(entities, c, c + ins, -e, e, -e, e, mat)
        when :nx then crear_prisma(entities, -c - ins, -c, -e, e, -e, e, mat)
        when :py then crear_prisma(entities, -e, e, c, c + ins, -e, e, mat)
        when :ny then crear_prisma(entities, -e, e, -c - ins, -c, -e, e, mat)
        when :pz then crear_prisma(entities, -e, e, -e, e, c, c + ins, mat)
        when :nz then crear_prisma(entities, -e, e, -e, e, -c - ins, -c, mat)
        end
      end
    end

    def self.generar_cubocon10(entities, mat)
      c = CUBO_HALF
      e = ESPIGA_HALF
      ins = ESPIGA_LEN

      # Cuerpo visible 20x20x20 mm
      crear_prisma(entities, -c, c, -c, c, -c, c, mat)
      # Espiga superior +Z
      crear_prisma(entities, -e, e, -e, e, c, c + ins, mat)
    end

    def self.crear_conector_dinamico(tipo_inicial = 'CUBOCON3')
      model = Sketchup.active_model
      begin
        model.start_operation("Crear Conector Dinamico Bonuit", true)

        mats = BonuitCubocon.obtener_materiales(model)
        capas = BonuitCubocon.obtener_capas(model)
        defs = model.definitions

        nombre_padre = "Bonuit_Conector_Dinamico"
        pdef = defs[nombre_padre] || defs.add(nombre_padre)
        pdef.entities.clear!
        pdef.description = "Conector modular para perfiles Bônuit de 20x20 mm (9 referencias oficiales)."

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

        opciones_str = config_conectores.map { |c| "#{c[:label]}=#{c[:ref]}" }.join("&")

        dict = 'dynamic_attributes'
        t_cero = Geom::Transformation.new

        config_conectores.each do |cfg|
          ref = cfg[:ref]
          sdef_name = "#{ref}_Sub"
          sdef = defs[sdef_name] || defs.add(sdef_name)
          sdef.entities.clear!

          mat_actual = mats[:poly]

          if cfg[:dirs] == :cubocon10
            generar_cubocon10(sdef.entities, mat_actual)
          else
            generar_conector_estandar(sdef.entities, cfg[:dirs], mat_actual)
          end

          inst = pdef.entities.add_instance(sdef, t_cero)
          inst.name = ref

          es_activo = (ref == tipo_inicial)
          inst.visible = es_activo

          [inst, sdef].each do |target|
            target.set_attribute(dict, '_name', cfg[:label])
            target.set_attribute(dict, 'hidden', (es_activo ? 0 : 1))
            target.set_attribute(dict, '_hidden_formula', "IF(Parent!tipo=\"#{ref}\", 0, 1)")
            target.set_attribute(dict, '_hidden_units', 'BOOLEAN')
            target.set_attribute(dict, '_hidden_access', 'NONE')

            target.set_attribute(dict, 'x', 0.0)
            target.set_attribute(dict, '_x_formula', '0')
            target.set_attribute(dict, 'y', 0.0)
            target.set_attribute(dict, '_y_formula', '0')
            target.set_attribute(dict, 'z', 0.0)
            target.set_attribute(dict, '_z_formula', '0')
          end
        end

        pdef.set_attribute(dict, '_name', 'Bonuit - Conector Multidireccional')
        pdef.set_attribute(dict, 'description', 'Conector modular para perfiles Bônuit de 20x20 mm.')

        pdef.set_attribute(dict, 'tipo', tipo_inicial)
        pdef.set_attribute(dict, '_tipo_label', 'Tipo de Conector')
        pdef.set_attribute(dict, '_tipo_formlabel', 'Tipo de Conector')
        pdef.set_attribute(dict, '_tipo_units', 'STRING')
        pdef.set_attribute(dict, '_tipo_access', 'LIST')
        pdef.set_attribute(dict, '_tipo_options', opciones_str)

        pos = Geom::Point3d.new(0, 0, 0)
        instancia_padre = model.active_entities.add_instance(pdef, Geom::Transformation.new(pos))
        instancia_padre.name = "Conector_Bonuit_#{tipo_inicial}"
        instancia_padre.layer = capas[:conectores]

        instancia_padre.set_attribute(dict, 'tipo', tipo_inicial)
        instancia_padre.set_attribute(dict, '_tipo_label', 'Tipo de Conector')
        instancia_padre.set_attribute(dict, '_tipo_formlabel', 'Tipo de Conector')
        instancia_padre.set_attribute(dict, '_tipo_units', 'STRING')
        instancia_padre.set_attribute(dict, '_tipo_access', 'LIST')
        instancia_padre.set_attribute(dict, '_tipo_options', opciones_str)

        BonuitCubocon.redibujar_dc(instancia_padre)
        model.commit_operation

        model.selection.clear
        model.selection.add(instancia_padre)

        UI.messagebox(
          "¡Conector Dinámico CUBOCON creado con éxito!\n\n" +
          "Referencia inicial: #{tipo_inicial}\n" +
          "Variantes incluidas: 9 referencias ortogonales oficiales.\n\n" +
          "Puedes cambiar de conector en 'Opciones de Componente'.",
          MB_OK,
          "Bônuit Cubocon"
        )
        instancia_padre
      rescue => e
        model.abort_operation
        puts "ERROR en Crear Conector: #{e.message}\n#{e.backtrace.join("\n")}"
        UI.messagebox("Error al crear conector: #{e.message}")
        nil
      end
    end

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

      cdef.entities.grep(Sketchup::ComponentInstance).each do |sub|
        es_activo = (sub.name == nuevo_tipo)
        sub.visible = es_activo
        sub.set_attribute(dict, 'hidden', (es_activo ? 0 : 1))
        sub.set_attribute(dict, '_hidden_formula', "IF(Parent!tipo=\"#{sub.name}\", 0, 1)")
      end

      BonuitCubocon.redibujar_dc(ent)
      model.commit_operation

      UI.messagebox("¡Conector actualizado con éxito a #{nuevo_tipo}!")
    end

    def self.girar_conector(eje_sym)
      model = Sketchup.active_model
      sel = model.selection

      if sel.empty? || !sel.first.is_a?(Sketchup::ComponentInstance)
        UI.messagebox("Por favor selecciona un conector Bônuit en el modelo para girarlo.")
        return
      end

      ent = sel.first
      model.start_operation("Girar Conector Bonuit", true)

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

  end # module Conector

  # ============================================================================
  # 4. FUNCIONES COMPARTIDAS / COMUNES (ESCÁNER, REPARADOR Y BIBLIOTECA)
  # ============================================================================

  # Escáner unificado inteligente que detecta Perfil, Conector o Ensamble
  def self.escanear_seleccion
    model = Sketchup.active_model
    sel = model.selection

    if sel.empty?
      UI.messagebox("No hay ninguna entidad seleccionada. Selecciona un componente para escanearlo.")
      return
    end

    ent = sel.first
    unless ent.is_a?(Sketchup::ComponentInstance) || ent.is_a?(Sketchup::Group)
      UI.messagebox("La entidad seleccionada no es un Componente ni un Grupo (#{ent.class}).")
      return
    end

    cdef = ent.is_a?(Sketchup::ComponentInstance) ? ent.definition : ent.entities.parent
    bb = ent.bounds
    dict = 'dynamic_attributes'
    tipo_dc = ent.get_attribute(dict, 'tipo') || cdef.get_attribute(dict, 'tipo')
    largo_dc = ent.get_attribute(dict, 'largo_mm') || cdef.get_attribute(dict, 'largo_mm')

    es_perfil = cdef.name.include?("Perfil") || (largo_dc != nil)
    es_conector = cdef.name.include?("Conector") || (tipo_dc.to_s.start_with?("CUBOCON"))

    lineas = []
    lineas << "================================================================================"
    lineas << "                REPORTE DE ESCANEO / AUDITORÍA BÔNUIT CUBOCON"
    lineas << "================================================================================"
    lineas << "Fecha y hora:        #{Time.now.strftime('%Y-%m-%d %H:%M:%S')}"
    lineas << "Definición:          #{cdef.name}"
    lineas << "Instancia:           #{ent.name.empty? ? '(Sin nombre)' : ent.name}"
    lineas << "Capa / Tag:          #{ent.layer.name}"
    lineas << "Dimensiones BBox:    X=#{bb.width.to_mm.round(2)} mm | Y=#{bb.height.to_mm.round(2)} mm | Z=#{bb.depth.to_mm.round(2)} mm"
    lineas << ""

    if es_perfil
      lineas << "--- DIAGNÓSTICO: PERFIL MODULAR DINÁMICO ---"
      lineas << "Tipo de Perfil:      #{tipo_dc || 'PERALM110'}"
      lineas << "Largo Atributo DC:   #{largo_dc} mm"
      lineas << "Largo Físico Real:   #{bb.depth.to_mm.round(2)} mm"
      delta = (bb.depth.to_mm - largo_dc.to_f).abs
      lineas << "Precisión de Corte:  #{delta < 0.5 ? 'EXACTA (0 mm error)' : "Diferencia de #{delta.round(2)} mm"}"
    elsif es_conector
      lineas << "--- DIAGNÓSTICO: CONECTOR DINÁMICO UNIVERSAL ---"
      lineas << "Referencia Activa:   #{tipo_dc || 'CUBOCON3'}"
      subs = cdef.entities.grep(Sketchup::ComponentInstance)
      visibles = subs.select(&:visible?).map(&:name)
      lineas << "Variantes Totales:   #{subs.size}"
      lineas << "Variante Visible:    #{visibles.join(', ')} (#{visibles.size == 1 ? 'CORRECTO: 1 variante activa' : 'ALERTA'})"
    else
      lineas << "--- DIAGNÓSTICO: ENTIDAD GENÉRICA ---"
      lineas << "Atributo tipo:       #{tipo_dc.inspect}"
    end

    motor_dc = defined?($dc_observers) && $dc_observers ? "ACTIVO Y OPERATIVO" : "NO DETECTADO / INACTIVO"
    lineas << "Motor Dynamic Components: #{motor_dc}"
    lineas << "================================================================================"

    texto = lineas.join("\n")
    puts texto

    ruta = File.join(File.dirname(__FILE__), "escaneo_bonuit.txt")
    begin
      File.open(ruta, "w:UTF-8") { |f| f.write(texto) }
    rescue => e
      puts "Aviso guardado archivo: #{e.message}"
    end

    UI.messagebox(
      "ESCANEO COMPLETADO\n\n" +
      "Elemento: #{cdef.name}\n" +
      "Tipo: #{tipo_dc}\n" +
      "Dimensiones: #{bb.width.to_mm.round(1)} x #{bb.height.to_mm.round(1)} x #{bb.depth.to_mm.round(1)} mm\n\n" +
      "Reporte impreso en Consola Ruby y guardado en:\n#{ruta}",
      MB_OK,
      "Auditoría Bônuit Cubocon"
    )
  end

  # Reparador inteligente que actualiza opciones según sea perfil o conector
  def self.reparar_opciones_seleccion
    model = Sketchup.active_model
    sel = model.selection

    if sel.empty? || !sel.first.is_a?(Sketchup::ComponentInstance)
      UI.messagebox("Por favor selecciona un perfil o conector en el modelo para actualizarlo.")
      return
    end

    ent = sel.first
    cdef = ent.definition
    dict = 'dynamic_attributes'
    tipo_dc = ent.get_attribute(dict, 'tipo') || cdef.get_attribute(dict, 'tipo')
    largo_dc = ent.get_attribute(dict, 'largo_mm') || cdef.get_attribute(dict, 'largo_mm')

    if cdef.name.include?("Perfil") || (largo_dc != nil)
      # Es Perfil
      opciones_str = 'Principal 20x20 (PERALM110)=PERALM110&Soporte Tablero 25x20 (PERALM111)=PERALM111&Soporte Vidrio 27.6x20 (PERALM112)=PERALM112'
      val_limpio = case tipo_dc.to_s
                   when /111/ then 'PERALM111'
                   when /112/ then 'PERALM112'
                   else 'PERALM110'
                   end

      model.start_operation("Actualizar Opciones Perfil", true)
      [ent, cdef].each do |t|
        t.set_attribute(dict, 'tipo', val_limpio)
        t.set_attribute(dict, '_tipo_label', 'Tipo de Perfil')
        t.set_attribute(dict, '_tipo_formlabel', 'Tipo de Perfil')
        t.set_attribute(dict, '_tipo_units', 'STRING')
        t.set_attribute(dict, '_tipo_access', 'LIST')
        t.set_attribute(dict, '_tipo_options', opciones_str)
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
      UI.messagebox("¡Opciones de Perfil actualizadas con éxito a #{val_limpio}!")
    else
      # Es Conector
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
      val_limpio = if tipo_dc.to_s =~ /(CUBOCON\d+)/
                     $1
                   else
                     'CUBOCON3'
                   end

      model.start_operation("Actualizar Opciones Conector", true)
      [ent, cdef].each do |t|
        t.set_attribute(dict, 'tipo', val_limpio)
        t.set_attribute(dict, '_tipo_label', 'Tipo de Conector')
        t.set_attribute(dict, '_tipo_formlabel', 'Tipo de Conector')
        t.set_attribute(dict, '_tipo_units', 'STRING')
        t.set_attribute(dict, '_tipo_access', 'LIST')
        t.set_attribute(dict, '_tipo_options', opciones_str)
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
      UI.messagebox("¡Opciones de Conector actualizadas con éxito a #{val_limpio}!")
    end
  end

  # Exportar toda la biblioteca física (.SKP) con 1 clic
  def self.guardar_biblioteca_completa
    model = Sketchup.active_model
    defs = model.definitions

    dir_biblio = File.join(File.dirname(__FILE__), "Biblioteca_SKP")
    Dir.mkdir(dir_biblio) unless Dir.exist?(dir_biblio)

    # 1. Guardar Perfil
    pdef_perfil = defs["Bonuit_Perfil_Dinamico"]
    unless pdef_perfil
      inst = Perfil.crear_perfil_dinamico(500.0.mm, 'PERALM110')
      pdef_perfil = inst.definition if inst
    end
    ruta_p = File.join(dir_biblio, "Bonuit_Perfil_Parametrico.skp")
    pdef_perfil.save_as(ruta_p) if pdef_perfil

    # 2. Guardar Conector
    pdef_con = defs["Bonuit_Conector_Dinamico"]
    unless pdef_con
      inst_c = Conector.crear_conector_dinamico('CUBOCON3')
      pdef_con = inst_c.definition if inst_c
    end
    ruta_c = File.join(dir_biblio, "Bonuit_Conector_Universal.skp")
    pdef_con.save_as(ruta_c) if pdef_con

    UI.messagebox(
      "¡Biblioteca física Bônuit Cubocon exportada con éxito!\n\n" +
      "Archivos generados en carpeta 'Biblioteca_SKP':\n" +
      "1. Bonuit_Perfil_Parametrico.skp\n" +
      "2. Bonuit_Conector_Universal.skp\n\n" +
      "¡Ya puedes arrastrar estos dos archivos directamente a tus proyectos!",
      MB_OK,
      "Biblioteca Física Bônuit"
    )
  end

  # ============================================================================
  # 5. MENÚ SUPERIOR UNIFICADO DE SKETCHUP
  # ============================================================================
  unless file_loaded?(__FILE__)
    menu = UI.menu("Plugins")
    bonuit_m = menu.add_submenu("Bônuit Cubocon")

    # Sección Perfiles
    bonuit_m.add_item("1. Insertar Perfil Dinámico (PERALM110 / 111 / 112)") {
      Perfil.crear_perfil_dinamico
    }
    bonuit_m.add_item("2. Modificar Perfil Seleccionado...") {
      Perfil.modificar_perfil_seleccionado
    }

    bonuit_m.add_separator

    # Sección Conectores
    bonuit_m.add_item("3. Insertar Conector Dinámico (CUBOCON)") {
      Conector.crear_conector_dinamico
    }
    bonuit_m.add_item("4. Cambiar Referencia de Conector...") {
      Conector.modificar_conector_seleccionado
    }
    
    rot_menu = bonuit_m.add_submenu("5. Girar Conector 90° en Nodo")
    rot_menu.add_item("Girar en Eje X (Rojo)") { Conector.girar_conector(:x) }
    rot_menu.add_item("Girar en Eje Y (Verde)") { Conector.girar_conector(:y) }
    rot_menu.add_item("Girar en Eje Z (Azul)") { Conector.girar_conector(:z) }

    bonuit_m.add_separator

    # Herramientas Compartidas
    bonuit_m.add_item("6. Escanear / Auditar Selección (Perfil o Conector)") {
      escanear_seleccion
    }
    bonuit_m.add_item("7. Actualizar Opciones de Componente Seleccionado") {
      reparar_opciones_seleccion
    }
    bonuit_m.add_item("8. Guardar Biblioteca Física (.SKP en disco)...") {
      guardar_biblioteca_completa
    }

    file_loaded(__FILE__)
  end

end # module BonuitCubocon
