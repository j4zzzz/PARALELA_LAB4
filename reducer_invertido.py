#!/usr/bin/env python3
import sys

palabra_actual = None
documentos_actuales = set()

for linea in sys.stdin:
    linea = linea.strip()
    if not linea:
        continue
        
    partes = linea.split('\t', 1)
    if len(partes) != 2:
        continue
        
    palabra, archivo = partes

    if palabra_actual == palabra:
        documentos_actuales.add(archivo)
    else:
        if palabra_actual:
            lista_ordenada = sorted(list(documentos_actuales))
            documentos_str = ",".join(lista_ordenada)
            total_docs = len(lista_ordenada)
            print(f"{palabra_actual}\t{total_docs}\t{documentos_str}")
        
        palabra_actual = palabra
        documentos_actuales = set([archivo])

if palabra_actual:
    lista_ordenada = sorted(list(documentos_actuales))
    documentos_str = ",".join(lista_ordenada)
    total_docs = len(lista_ordenada)
    print(f"{palabra_actual}\t{total_docs}\t{documentos_str}")
