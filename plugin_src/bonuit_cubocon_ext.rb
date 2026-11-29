# ==============================================================================
# EXTENSIÓN OFICIAL: BÔNUIT CUBOCON (MADECENTRO)
# Archivo registrador: bonuit_cubocon_ext.rb
# Compatible con: SketchUp 2017 - 2026+
# ==============================================================================

require 'sketchup.rb'
require 'extensions.rb'

module BonuitCuboconExt
  PLUGIN_ID      = 'bonuit_cubocon_ext'.freeze
  PLUGIN_NAME    = 'Bônuit Cubocon - Sistema Modular'.freeze
  PLUGIN_VERSION = '0.2.0'.freeze
  PLUGIN_DIR     = File.dirname(__FILE__).freeze

  unless file_loaded?(__FILE__)
    ext = SketchupExtension.new(PLUGIN_NAME, File.join(PLUGIN_ID, 'main'))
    ext.description = 'Inserta componentes Bônuit (Perfiles PERALM y Conectores CUBOCON) y genera despiece optimizado en barras de 3m (-3mm/corte) con presupuesto configurable.'
    ext.version     = PLUGIN_VERSION
    ext.copyright   = '© 2026 By WorkApp 360 & Antigravity AI'
    ext.creator     = 'By WorkApp 360 & Antigravity AI'
    Sketchup.register_extension(ext, true)
    file_loaded(__FILE__)
  end
end
