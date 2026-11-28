Estación de monitoreo simulada con USB

Proyecto de la Unidad 4 — Programación de dispositivos

	
Institución	Tecnológico Nacional de México, Campus Culiacán
Asignatura	Lenguajes de Interfaz 
Docente	Dr. José Luis Medina Jiménez

Integrantes	Soto Nieto Jesus Alfonso 
Beltran Montoya Esau 
Fecha	27 de noviembre de 2026
Descripción

Programa en ensamblador MASM x86 de 32 bits (biblioteca Irvine32) que simula una estación de monitoreo de temperatura. El programa detecta cuando se conecta una memoria USB, lee su configuración y sus mediciones, las muestra en una posición fija de la consola con colores y guarda los resultados en la misma memoria, con el sitio y un número consecutivo.

No se usa un sensor físico: la memoria contiene los valores que representan las mediciones. Así se automatiza el registro sin que el usuario seleccione la unidad ni escriba las temperaturas.

Contenido del proyecto
Archivo	Descripción
EstacionUSB.asm	Código fuente del programa en MASM.
sensor.ini	Perfil de la estación (sitio e intervalo). Va en la raíz de la USB.
lecturas.csv	Mediciones de temperatura de entrada. Va en la raíz de la USB.
resultados_esperados.csv	Salida que debe generar el programa con los archivos de ejemplo.
Reporte_Proyecto.pdf	Reporte del proyecto.
