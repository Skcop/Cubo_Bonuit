# ==============================================================================
# MOTOR DE DESPIECE, OPTIMIZACIÓN DE BARRAS (3M - 3MM CORTE) Y PRESUPUESTO
# Archivo: bonuit_cubocon_ext/bom_calculator.rb
# ==============================================================================

require 'json'

module BonuitCuboconExt
  module BomCalculator
    LARGO_BARRA_MM       = 3000.0
    DESPERDICIO_CORTE_MM = 3.0
    PREF_SECTION         = 'BonuitCuboconExt'.freeze
    PREF_KEY_PRECIOS     = 'precios_unitarios_json'.freeze

    CATALOGO = {
      'PERALM110' => { nombre: 'Perfil Principal 20x20 mm (Barra 3m)',     categoria: 'perfil',   unidad: 'barra 3m' },
      'PERALM111' => { nombre: 'Perfil Soporte Tablero 25x20 (Barra 3m)', categoria: 'perfil',   unidad: 'barra 3m' },
      'PERALM112' => { nombre: 'Perfil Soporte Vidrio 27.6x20 (Barra 3m)',categoria: 'perfil',   unidad: 'barra 3m' },
      'CUBOCON1'  => { nombre: 'Conector 2 Vías Recta',                   categoria: 'conector', unidad: 'und' },
      'CUBOCON2'  => { nombre: 'Conector 2 Vías en L',                    categoria: 'conector', unidad: 'und' },
      'CUBOCON3'  => { nombre: 'Conector 3 Vías Esquina',                 categoria: 'conector', unidad: 'und' },
      'CUBOCON4'  => { nombre: 'Conector 4 Vías Columna Pasante',         categoria: 'conector', unidad: 'und' },
      'CUBOCON5'  => { nombre: 'Conector 5 Vías Columna en T',            categoria: 'conector', unidad: 'und' },
      'CUBOCON6'  => { nombre: 'Conector 6 Vías Cruz 3D',                 categoria: 'conector', unidad: 'und' },
      'CUBOCON7'  => { nombre: 'Conector 3 Vías en T Plana',              categoria: 'conector', unidad: 'und' },
      'CUBOCON8'  => { nombre: 'Conector 4 Vías Cruz Plana',              categoria: 'conector', unidad: 'und' },
      'CUBOCON10' => { nombre: 'Pata Nivelador',                          categoria: 'conector', unidad: 'und' }
    }.freeze

    PRECIOS_DEFECTO = {
      'PERALM110' => 0.0,
      'PERALM111' => 0.0,
      'PERALM112' => 0.0,
      'CUBOCON1'  => 0.0,
      'CUBOCON2'  => 0.0,
      'CUBOCON3'  => 0.0,
      'CUBOCON4'  => 0.0,
      'CUBOCON5'  => 0.0,
      'CUBOCON6'  => 0.0,
      'CUBOCON7'  => 0.0,
      'CUBOCON8'  => 0.0,
      'CUBOCON10' => 0.0
    }.freeze

    def self.cargar_precios
      raw = Sketchup.read_default(PREF_SECTION, PREF_KEY_PRECIOS, nil)
      precios = PRECIOS_DEFECTO.dup
      if raw && !raw.empty?
        begin
          parsed = JSON.parse(raw)
          parsed.each do |k, v|
            precios[k] = v.to_f if precios.key?(k)
          end
        rescue => e
          puts "[Bônuit BOM] Error leyendo precios: #{e.message}"
        end
      end
      precios
    end

    def self.guardar_precios(hash_precios)
      precios = cargar_precios
      hash_precios.each do |k, v|
        precios[k.to_s] = [v.to_f, 0.0].max if precios.key?(k.to_s)
      end
      Sketchup.write_default(PREF_SECTION, PREF_KEY_PRECIOS, JSON.generate(precios))
      precios
    end

    # Extrae la referencia limpia desde un valor de atributo dinámico o nombre
    def self.extraer_referencia(ent)
      dict = 'dynamic_attributes'
      cdef = ent.definition
      tipo_raw = ent.get_attribute(dict, 'tipo') || cdef.get_attribute(dict, 'tipo')
      tipo_str = tipo_raw.to_s.upcase

      return $1 if tipo_str =~ /(PERALM11[012])/
      return $1 if tipo_str =~ /(CUBOCON(?:10|[1-8]))\b/

      # Fallback por nombre de definición o instancia
      nombre_busqueda = "#{cdef.name} #{ent.name}".upcase
      return $1 if nombre_busqueda =~ /(PERALM11[012])/
      return $1 if nombre_busqueda =~ /(CUBOCON(?:10|[1-8]))\b/

      # Si es la definición padre genérica sin atributo tipo aún seteado
      return 'PERALM110' if cdef.name.include?('Bonuit_Perfil')
      return 'CUBOCON3'  if cdef.name.include?('Bonuit_Conector')

      nil
    end

    # Obtiene el largo real en mm del perfil (respeta rotación 3D y DC)
    def self.obtener_largo_perfil_mm(ent)
      dict = 'dynamic_attributes'
      cdef = ent.definition

      largo_dc = ent.get_attribute(dict, 'largo_mm') || cdef.get_attribute(dict, 'largo_mm')
      return largo_dc.to_f.round(1) if largo_dc && largo_dc.to_f > 0.0

      lenz = ent.get_attribute(dict, 'lenz') || cdef.get_attribute(dict, 'lenz')
      return (lenz.to_f * 25.4).round(1) if lenz && lenz.to_f > 0.0

      z_scale = ent.transformation.zaxis.length
      (cdef.bounds.depth.to_mm * z_scale).round(1)
    end

    # Recorre recursivamente el modelo sin duplicar subcomponentes internos
    def self.recorrer_entidades(entities, perfiles_tramos, conectores_conteo)
      entities.each do |ent|
        next unless ent.valid?
        next if ent.hidden?

        if ent.is_a?(Sketchup::ComponentInstance)
          ref = extraer_referencia(ent)
          if ref && CATALOGO.key?(ref)
            if CATALOGO[ref][:categoria] == 'perfil'
              largo_mm = obtener_largo_perfil_mm(ent)
              perfiles_tramos[ref] ||= []
              perfiles_tramos[ref] << largo_mm
            else
              conectores_conteo[ref] = (conectores_conteo[ref] || 0) + 1
            end
            # No descender dentro del componente Bônuit para no contar subcomponentes ocultos
            next
          else
            # Componente ensamblado del usuario (ej. un módulo): buscar adentro
            recorrer_entidades(ent.definition.entities, perfiles_tramos, conectores_conteo)
          end
        elsif ent.is_a?(Sketchup::Group)
          recorrer_entidades(ent.entities, perfiles_tramos, conectores_conteo)
        end
      end
    end

    # Optimización 1D (First Fit Decreasing) en barras de 3.000 mm restando 3 mm por corte
    def self.calcular_barras_optimizadas(tramos_mm)
      return { barras: 0, largo_neto_mm: 0.0, largo_con_corte_mm: 0.0, exceden_3m: 0 } if tramos_mm.empty?

      ordenados = tramos_mm.sort.reverse
      barras = []
      exceden = 0
      largo_neto = 0.0
      largo_con_corte = 0.0

      ordenados.each do |largo|
        largo_neto += largo
        consumo = largo + DESPERDICIO_CORTE_MM
        largo_con_corte += consumo

        if largo > LARGO_BARRA_MM
          exceden += 1
          barras << 0.0
          next
        end

        # Si largo + 3mm supera 3000mm por apenas el kerf (ej. 2998-3000mm), cabe en 1 barra completa
        consumo_fit = [consumo, LARGO_BARRA_MM].min

        colocado = false
        barras.each_with_index do |restante, idx|
          if restante >= consumo_fit
            barras[idx] = restante - consumo_fit
            colocado = true
            break
          end
        end

        unless colocado
          barras << (LARGO_BARRA_MM - consumo_fit)
        end
      end

      {
        barras: barras.size,
        largo_neto_mm: largo_neto.round(1),
        largo_con_corte_mm: largo_con_corte.round(1),
        exceden_3m: exceden
      }
    end

    # Genera el payload completo para la UI
    def self.generar_reporte
      model = Sketchup.active_model
      perfiles_tramos = {}
      conectores_conteo = {}

      recorrer_entidades(model.active_entities, perfiles_tramos, conectores_conteo) if model
      precios = cargar_precios

      items_compra = []
      cortes_taller = []
      total_general = 0.0

      # 1. Procesar Perfiles
      %w[PERALM110 PERALM111 PERALM112].each do |ref|
        tramos = perfiles_tramos[ref] || []
        next if tramos.empty?

        opt = calcular_barras_optimizadas(tramos)
        precio_u = precios[ref].to_f
        subtotal = opt[:barras] * precio_u
        total_general += subtotal

        items_compra << {
          ref: ref,
          nombre: CATALOGO[ref][:nombre],
          categoria: 'Perfil',
          cantidad: opt[:barras],
          unidad: 'barra(s) 3m',
          detalle: "#{tramos.size} tramo(s) | Neto: #{(opt[:largo_neto_mm] / 1000.0).round(2)} m | Con 3mm/corte: #{(opt[:largo_con_corte_mm] / 1000.0).round(2)} m",
          exceden_3m: opt[:exceden_3m],
          precio_unitario: precio_u,
          subtotal: subtotal
        }

        # Agrupar cortes iguales para taller
        agrupados = tramos.group_by { |l| l.round(1) }
        agrupados.keys.sort.reverse.each do |largo_val|
          cant = agrupados[largo_val].size
          cortes_taller << {
            ref: ref,
            largo_mm: largo_val,
            largo_con_kerf_mm: (largo_val + DESPERDICIO_CORTE_MM).round(1),
            cantidad: cant
          }
        end
      end

      # 2. Procesar Conectores
      %w[CUBOCON1 CUBOCON2 CUBOCON3 CUBOCON4 CUBOCON5 CUBOCON6 CUBOCON7 CUBOCON8 CUBOCON10].each do |ref|
        cant = conectores_conteo[ref] || 0
        next if cant <= 0

        precio_u = precios[ref].to_f
        subtotal = cant * precio_u
        total_general += subtotal

        items_compra << {
          ref: ref,
          nombre: CATALOGO[ref][:nombre],
          categoria: 'Conector',
          cantidad: cant,
          unidad: 'und',
          detalle: 'Policarbonato negro mate',
          exceden_3m: 0,
          precio_unitario: precio_u,
          subtotal: subtotal
        }
      end

      {
        modelo: (model && !model.title.empty?) ? model.title : 'Modelo sin guardar',
        barra_util_mm: LARGO_BARRA_MM,
        desperdicio_corte_mm: DESPERDICIO_CORTE_MM,
        items_compra: items_compra,
        cortes_taller: cortes_taller,
        total_general: total_general.round(2),
        precios: precios,
        catalogo: CATALOGO.transform_values { |v| v[:nombre] }
      }
    end
  end
end
