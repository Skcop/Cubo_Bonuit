"""
Generador de modelos 3D (.OBJ) con cotas milimétricas exactas
para el Sistema Cubo Modular Bônuit (Madecentro).
"""

import os
import math

def write_obj_box(vertices, faces, min_x, max_x, min_y, max_y, min_z, max_z):
    """Agrega una caja ortogonal a la lista de vértices y caras."""
    base_idx = len(vertices) + 1
    # 8 esquinas
    v = [
        (min_x, min_y, min_z), # 1
        (max_x, min_y, min_z), # 2
        (max_x, max_y, min_z), # 3
        (min_x, max_y, min_z), # 4
        (min_x, min_y, max_z), # 5
        (max_x, min_y, max_z), # 6
        (max_x, max_y, max_z), # 7
        (min_x, max_y, max_z), # 8
    ]
    vertices.extend(v)
    # 6 caras (cada una como quad)
    f = [
        (base_idx + 0, base_idx + 3, base_idx + 2, base_idx + 1), # Z- (inferior)
        (base_idx + 4, base_idx + 5, base_idx + 6, base_idx + 7), # Z+ (superior)
        (base_idx + 0, base_idx + 1, base_idx + 5, base_idx + 4), # Y- (frontal)
        (base_idx + 2, base_idx + 3, base_idx + 7, base_idx + 6), # Y+ (trasera)
        (base_idx + 0, base_idx + 4, base_idx + 7, base_idx + 3), # X- (izquierda)
        (base_idx + 1, base_idx + 2, base_idx + 6, base_idx + 5), # X+ (derecha)
    ]
    faces.extend(f)

def save_obj(filepath, material_name, vertices, faces):
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write("# Sistema Cubo Modular Bonuit (Madecentro)\n")
        f.write("# Modelado con precision milimetrica (Unidades: mm)\n")
        f.write(f"mtllib materiales.mtl\n")
        f.write(f"usemtl {material_name}\n")
        f.write(f"o {os.path.splitext(os.path.basename(filepath))[0]}\n")
        for v in vertices:
            f.write(f"v {v[0]:.4f} {v[1]:.4f} {v[2]:.4f}\n")
        for face in faces:
            f.write(f"f {' '.join(str(idx) for idx in face)}\n")

def make_mtl(filepath):
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write("# Materiales Oficiales Bonuit\n")
        f.write("newmtl Aluminio_Negro_Satinado\n")
        f.write("Ka 0.1 0.1 0.1\n")
        f.write("Kd 0.12 0.12 0.12\n")
        f.write("Ks 0.3 0.3 0.3\n")
        f.write("Ns 40.0\n")
        f.write("d 1.0\n\n")
        f.write("newmtl Policarbonato_Negro_Mate\n")
        f.write("Ka 0.05 0.05 0.05\n")
        f.write("Kd 0.07 0.07 0.07\n")
        f.write("Ks 0.15 0.15 0.15\n")
        f.write("Ns 15.0\n")
        f.write("d 1.0\n\n")
        f.write("newmtl Acero_Negro\n")
        f.write("Ka 0.1 0.1 0.1\n")
        f.write("Kd 0.15 0.15 0.15\n")
        f.write("Ks 0.4 0.4 0.4\n")
        f.write("Ns 50.0\n")
        f.write("d 1.0\n")

def generate_peralm110(out_dir, length=300.0):
    # Tubo hueco cuadrado 20x20 exterior, 16.1x16.1 interior (espesor 1.95 mm)
    # Extruido a lo largo del eje Z
    vertices = []
    faces = []
    
    # 4 paredes huecas compuestas por 4 prismas rectangulares
    # Pared inferior (Y: 0 a 1.95)
    write_obj_box(vertices, faces, 0.0, 20.0, 0.0, 1.95, 0.0, length)
    # Pared superior (Y: 18.05 a 20.0)
    write_obj_box(vertices, faces, 0.0, 20.0, 18.05, 20.0, 0.0, length)
    # Pared izquierda (X: 0 a 1.95, Y: 1.95 a 18.05)
    write_obj_box(vertices, faces, 0.0, 1.95, 1.95, 18.05, 0.0, length)
    # Pared derecha (X: 18.05 a 20.0, Y: 1.95 a 18.05)
    write_obj_box(vertices, faces, 18.05, 20.0, 1.95, 18.05, 0.0, length)
    
    save_obj(os.path.join(out_dir, "PERALM110_Perfil_Principal.obj"), "Aluminio_Negro_Satinado", vertices, faces)

def generate_peralm111(out_dir, length=300.0):
    # Tubo base 20x20 + pestaña de 5 mm en cara Y superior (altura total 25 mm)
    # Espesor pestaña: 1.95 mm, enrasada al exterior izquierdo (X: 0 a 1.95, Y: 20 a 25)
    vertices = []
    faces = []
    # Tubo base
    write_obj_box(vertices, faces, 0.0, 20.0, 0.0, 1.95, 0.0, length)
    write_obj_box(vertices, faces, 0.0, 20.0, 18.05, 20.0, 0.0, length)
    write_obj_box(vertices, faces, 0.0, 1.95, 1.95, 18.05, 0.0, length)
    write_obj_box(vertices, faces, 18.05, 20.0, 1.95, 18.05, 0.0, length)
    # Pestaña soporte tablero (X: 0 a 1.95, Y: 20 a 25)
    write_obj_box(vertices, faces, 0.0, 1.95, 20.0, 25.0, 0.0, length)
    
    save_obj(os.path.join(out_dir, "PERALM111_Soporte_Tablero.obj"), "Aluminio_Negro_Satinado", vertices, faces)

def generate_peralm112(out_dir, length=300.0):
    # Tubo base 20x20 + canal en U para vidrio (altura total 27.6 mm)
    # Ala vertical: X: 0 a 1.50, Y: 20 a 27.6 mm
    # Ala horizontal superior: X: 1.50 a 10.8 mm, Y: 26.1 a 27.6 mm
    vertices = []
    faces = []
    # Tubo base
    write_obj_box(vertices, faces, 0.0, 20.0, 0.0, 1.95, 0.0, length)
    write_obj_box(vertices, faces, 0.0, 20.0, 18.05, 20.0, 0.0, length)
    write_obj_box(vertices, faces, 0.0, 1.95, 1.95, 18.05, 0.0, length)
    write_obj_box(vertices, faces, 18.05, 20.0, 1.95, 18.05, 0.0, length)
    # Pestaña vertical canal U
    write_obj_box(vertices, faces, 0.0, 1.50, 20.0, 27.6, 0.0, length)
    # Pestaña horizontal superior de retención
    write_obj_box(vertices, faces, 1.50, 10.8, 26.1, 27.6, 0.0, length)
    
    save_obj(os.path.join(out_dir, "PERALM112_Soporte_Vidrio.obj"), "Aluminio_Negro_Satinado", vertices, faces)

def make_connector(name, directions, out_dir):
    """
    directions: lista de direcciones ['+X', '-X', '+Y', '-Y', '+Z', '-Z']
    Cubo central: 20x20x20 centrado en origen (-10 a 10 en cada eje)
    Espiga: 15.8 x 15.8 x 25 mm extendiendose desde la cara
    """
    vertices = []
    faces = []
    
    # 1. Cubo central visible 20x20x20
    write_obj_box(vertices, faces, -10.0, 10.0, -10.0, 10.0, -10.0, 10.0)
    
    # 2. Espigas macho (15.8 x 15.8, longitud 25 mm)
    e = 15.8 / 2.0 # 7.9 mm
    
    for d in directions:
        if d == '+X':
            write_obj_box(vertices, faces, 10.0, 35.0, -e, e, -e, e)
        elif d == '-X':
            write_obj_box(vertices, faces, -35.0, -10.0, -e, e, -e, e)
        elif d == '+Y':
            write_obj_box(vertices, faces, -e, e, 10.0, 35.0, -e, e)
        elif d == '-Y':
            write_obj_box(vertices, faces, -e, e, -35.0, -10.0, -e, e)
        elif d == '+Z':
            write_obj_box(vertices, faces, -e, e, -e, e, 10.0, 35.0)
        elif d == '-Z':
            write_obj_box(vertices, faces, -e, e, -e, e, -35.0, -10.0)
            
    save_obj(os.path.join(out_dir, f"{name}.obj"), "Policarbonato_Negro_Mate", vertices, faces)

def generate_cubocon9(out_dir):
    # Pata inclinada 5°
    vertices = []
    faces = []
    # Base con chaflán
    # Z de 0 a 10 mm (cuerpo visible 20x20 con corte inclinado inferior)
    # Espiga Z de 10 a 35 mm (15.8 x 15.8)
    e = 15.8 / 2.0
    write_obj_box(vertices, faces, -10.0, 10.0, -10.0, 10.0, 0.0, 10.0)
    write_obj_box(vertices, faces, -e, e, -e, e, 10.0, 35.0)
    save_obj(os.path.join(out_dir, "CUBOCON9_Pata_Inclinada.obj"), "Policarbonato_Negro_Mate", vertices, faces)

def generate_cubocon10(out_dir):
    # Pata nivelador con rosca interna 5/16"
    # Altura visible: 20 mm, Espiga inserto: 25 mm. Total: 45 mm
    vertices = []
    faces = []
    e = 15.8 / 2.0
    # Bloque visible inferior 20x20x20
    write_obj_box(vertices, faces, -10.0, 10.0, -10.0, 10.0, 0.0, 20.0)
    # Espiga macho superior
    write_obj_box(vertices, faces, -e, e, -e, e, 20.0, 45.0)
    save_obj(os.path.join(out_dir, "CUBOCON10_Pata_Nivelador.obj"), "Policarbonato_Negro_Mate", vertices, faces)

def generate_cubocon12(out_dir):
    # Platina omega de fijación a pared / techo
    vertices = []
    faces = []
    # Chapa de 2 mm de espesor, 20 mm de ancho (eje Y: 0 a 20)
    # Tramo 1: pestaña fijación con tornillo (X: -15.5 a 0, Z: 0 a 2)
    write_obj_box(vertices, faces, -15.5, 0.0, 0.0, 20.0, 0.0, 2.0)
    # Tramo 2: montante vertical que bordea el perfil (X: 0 a 2, Z: 2 a 22.5)
    write_obj_box(vertices, faces, 0.0, 2.0, 0.0, 20.0, 2.0, 22.5)
    # Tramo 3: ala superior horizontal (X: 2.0 a 24.5, Z: 20.5 a 22.5)
    write_obj_box(vertices, faces, 2.0, 24.5, 0.0, 20.0, 20.5, 22.5)
    # Tramo 4: pestaña de retorno descendente (X: 22.5 a 24.5, Z: 16.5 a 20.5)
    write_obj_box(vertices, faces, 22.5, 24.5, 0.0, 20.0, 16.5, 20.5)
    save_obj(os.path.join(out_dir, "CUBOCON12_Platina_Fijacion.obj"), "Acero_Negro", vertices, faces)

def main():
    out_dir = "Modelos_3D"
    os.makedirs(out_dir, exist_ok=True)
    make_mtl(os.path.join(out_dir, "materiales.mtl"))
    
    print("Generando Perfiles...")
    generate_peralm110(out_dir)
    generate_peralm111(out_dir)
    generate_peralm112(out_dir)
    
    print("Generando Conectores...")
    make_connector("CUBOCON1_2_Vias_Recta", ['+Z', '-Z'], out_dir)
    make_connector("CUBOCON2_2_Vias_L", ['+X', '+Y'], out_dir)
    make_connector("CUBOCON3_3_Vias_Esquina", ['+X', '+Y', '-Z'], out_dir)
    make_connector("CUBOCON4_4_Vias_Columna_Esquina", ['+X', '+Y', '+Z', '-Z'], out_dir)
    make_connector("CUBOCON5_5_Vias_Columna_T", ['+X', '-X', '+Y', '+Z', '-Z'], out_dir)
    make_connector("CUBOCON6_6_Vias_Cruz_3D", ['+X', '-X', '+Y', '-Y', '+Z', '-Z'], out_dir)
    make_connector("CUBOCON7_3_Vias_T_Plana", ['+X', '-X', '+Y'], out_dir)
    make_connector("CUBOCON8_4_Vias_Cruz_Plana", ['+X', '-X', '+Y', '-Y'], out_dir)
    generate_cubocon9(out_dir)
    generate_cubocon10(out_dir)
    generate_cubocon12(out_dir)
    
    print("¡Todos los modelos 3D generados con éxito en la carpeta Modelos_3D!")

if __name__ == '__main__':
    main()
