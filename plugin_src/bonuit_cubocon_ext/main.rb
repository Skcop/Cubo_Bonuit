# ==============================================================================
# CONTROLADOR PRINCIPAL DE LA EXTENSIÓN: BÔNUIT CUBOCON
# Archivo: bonuit_cubocon_ext/main.rb
# Barra de herramientas de 2 botones + diálogos HtmlDialog
# ==============================================================================

require 'sketchup.rb'
require 'json'
require_relative 'bom_calculator'

module BonuitCuboconExt
  EXT_DIR        = File.dirname(__FILE__).freeze
  COMPONENTS_DIR = File.join(EXT_DIR, 'components').freeze
  ICONS_DIR      = File.join(EXT_DIR, 'icons').freeze
  UI_DIR         = File.join(EXT_DIR, 'ui').freeze

  @insert_dialog = nil
  @bom_dialog    = nil

  # ----------------------------------------------------------------------------
  # ACCIÓN BOTÓN 1: SELECTOR E INSERCIÓN DE COMPONENTES DINÁMICOS
  # ----------------------------------------------------------------------------
  def self.abrir_selector_insercion
    if @insert_dialog && @insert_dialog.visible?
      @insert_dialog.bring_to_front
      return
    end

    @insert_dialog = UI::HtmlDialog.new(
      dialog_title: 'Insertar Componente Bônuit',
      preferences_key: 'BonuitCuboconInsertDlg_v02',
      scrollable: true,
      resizable: true,
      width: 480,
      height: 350,
      min_width: 420,
      min_height: 310,
      style: UI::HtmlDialog::STYLE_DIALOG
    )

    @insert_dialog.set_file(File.join(UI_DIR, 'insert_dialog.html'))

    @insert_dialog.add_action_callback('insertar_componente') do |_ctx, tipo|
      insertar_skp(tipo.to_s)
    end

    @insert_dialog.center
    @insert_dialog.show
  end

  def self.insertar_skp(tipo)
    archivo = case tipo
              when 'perfil'   then 'Bonuit_Perfil_Dinamico.skp'
              when 'conector' then 'Bonuit_Conector_Dinamico.skp'
              else nil
              end

    unless archivo
      UI.messagebox("Tipo de componente no reconocido: #{tipo}")
      return
    end

    ruta = File.join(COMPONENTS_DIR, archivo)
    unless File.exist?(ruta)
      UI.messagebox("No se encontró el archivo del componente:\n#{ruta}")
      return
    end

    model = Sketchup.active_model
    unless model
      UI.messagebox("No hay un modelo activo en SketchUp.")
      return
    end

    begin
      defn = model.definitions.load(ruta)
      if defn
        @insert_dialog.close if @insert_dialog && @insert_dialog.visible?
        # Activa la herramienta nativa de colocación para ubicar con clic en 3D
        model.place_component(defn, false)
      else
        UI.messagebox("No se pudo cargar la definición desde:\n#{ruta}")
      end
    rescue => e
      UI.messagebox("Error al insertar componente: #{e.message}")
    end
  end

  # ----------------------------------------------------------------------------
  # ACCIÓN BOTÓN 2: TABLA DE DESPIECE, PRESUPUESTO Y CONFIGURACIÓN DE PRECIOS
  # ----------------------------------------------------------------------------
  def self.abrir_presupuesto_bom
    if @bom_dialog && @bom_dialog.visible?
      @bom_dialog.bring_to_front
      enviar_datos_bom
      return
    end

    @bom_dialog = UI::HtmlDialog.new(
      dialog_title: 'Bônuit Cubocon - Despiece y Presupuesto (v0.2.0)',
      preferences_key: 'BonuitCuboconBomDlg_v02',
      scrollable: true,
      resizable: true,
      width: 860,
      height: 640,
      min_width: 680,
      min_height: 480,
      style: UI::HtmlDialog::STYLE_DIALOG
    )

    @bom_dialog.set_file(File.join(UI_DIR, 'bom_dialog.html'))

    @bom_dialog.add_action_callback('solicitar_datos') do |_ctx|
      enviar_datos_bom
    end

    @bom_dialog.add_action_callback('guardar_precios') do |_ctx, json_str|
      begin
        hash_precios = JSON.parse(json_str.to_s)
        BomCalculator.guardar_precios(hash_precios)
        enviar_datos_bom
      rescue => e
        UI.messagebox("Error al guardar precios: #{e.message}")
      end
    end

    @bom_dialog.add_action_callback('exportar_csv') do |_ctx|
      exportar_bom_csv
    end

    @bom_dialog.center
    @bom_dialog.show
  end

  def self.enviar_datos_bom
    return unless @bom_dialog && @bom_dialog.visible?

    reporte = BomCalculator.generar_reporte
    json_payload = JSON.generate(reporte)
    @bom_dialog.execute_script("window.renderBomData(#{json_payload});")
  end

  def self.exportar_bom_csv
    reporte = BomCalculator.generar_reporte
    if reporte[:items_compra].empty?
      UI.messagebox("No hay componentes Bônuit en el modelo para exportar.")
      return
    end

    ruta = UI.savepanel('Guardar Presupuesto Bônuit (CSV)', '', 'Presupuesto_Bonuit.csv')
    return unless ruta

    begin
      File.open(ruta, 'w:UTF-8') do |f|
        f.write("\uFEFF") # BOM UTF-8 para que Excel abra tildes correctamente
        f.puts "RESUMEN DE COMPRA Y PRESUPUESTO - BONUIT CUBOCON"
        f.puts "Modelo;#{reporte[:modelo]}"
        f.puts "Regla Perfiles;Barras de 3000 mm (con 3 mm de desperdicio por corte)"
        f.puts ""
        f.puts "Referencia;Descripcion;Categoria;Cantidad;Unidad;Detalle;Precio Unitario;Subtotal"
        reporte[:items_compra].each do |it|
          f.puts "#{it[:ref]};#{it[:nombre]};#{it[:categoria]};#{it[:cantidad]};#{it[:unidad]};#{it[:detalle]};#{it[:precio_unitario]};#{it[:subtotal]}"
        end
        f.puts ";;;;;;TOTAL GENERAL;#{reporte[:total_general]}"
        f.puts ""
        f.puts "LISTA DE CORTES PARA TALLER"
        f.puts "Referencia;Largo Neto (mm);Consumo con Corte (+3mm);Cantidad"
        reporte[:cortes_taller].each do |c|
          f.puts "#{c[:ref]};#{c[:largo_mm]};#{c[:largo_con_kerf_mm]};#{c[:cantidad]}"
        end
      end
      UI.messagebox("Presupuesto exportado con éxito en:\n#{ruta}")
    rescue => e
      UI.messagebox("Error al exportar CSV: #{e.message}")
    end
  end

  # ----------------------------------------------------------------------------
  # MENÚS Y BARRA DE HERRAMIENTAS DE 2 BOTONES
  # ----------------------------------------------------------------------------
  unless file_loaded?(__FILE__)
    cmd_insert = UI::Command.new('Insertar Componente Bônuit') {
      abrir_selector_insercion
    }
    cmd_insert.tooltip = 'Insertar Componente Bônuit'
    cmd_insert.status_bar_text = 'Elige e inserta Perfil Dinámico o Conector Dinámico Bônuit en el modelo.'
    cmd_insert.small_icon = File.join(ICONS_DIR, 'insert_24.png')
    cmd_insert.large_icon = File.join(ICONS_DIR, 'insert_32.png')

    cmd_bom = UI::Command.new('Despiece y Presupuesto Bônuit') {
      abrir_presupuesto_bom
    }
    cmd_bom.tooltip = 'Despiece y Presupuesto Bônuit'
    cmd_bom.status_bar_text = 'Calcula cantidades, barras de 3m (-3mm/corte) y presupuesto total con precios configurables.'
    cmd_bom.small_icon = File.join(ICONS_DIR, 'bom_24.png')
    cmd_bom.large_icon = File.join(ICONS_DIR, 'bom_32.png')

    # Barra de herramientas flotante / acoplable
    toolbar = UI::Toolbar.new('Bônuit Cubocon')
    toolbar.add_item(cmd_insert)
    toolbar.add_item(cmd_bom)
    toolbar.restore

    # Menú en Extensiones / Plugins
    menu = UI.menu('Plugins').add_submenu('Bônuit Cubocon')
    menu.add_item(cmd_insert)
    menu.add_item(cmd_bom)

    file_loaded(__FILE__)
  end
end
