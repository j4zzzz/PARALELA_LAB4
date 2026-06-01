#!/usr/bin/env python3
import sys
import os
import re

ruta_completa = os.environ.get('mapreduce_map_input_file', 'documento_desconocido')
archivo_origen = os.path.basename(ruta_completa)

patron = re.compile(r'[^a-zA-Z0-9\s]')

for linea in sys.stdin:
    linea = linea.strip().lower()
    linea = patron.sub('', linea)
    
    palabras = linea.split()
    
    for palabra in palabras:
        if palabra:
            print(f"{palabra}\t{archivo_origen}")
