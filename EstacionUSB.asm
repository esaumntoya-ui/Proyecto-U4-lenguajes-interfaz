; Estacion de monitoreo USB - Unidad 4
; MASM x86 / Irvine32. Ejecutar con la USB desconectada.
INCLUDE Irvine32.inc
IFNDEF GetLogicalDrives
GetLogicalDrives PROTO STDCALL
ENDIF
IFNDEF GetPrivateProfileStringA
GetPrivateProfileStringA PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD,:DWORD,:DWORD
ENDIF
IFNDEF GetPrivateProfileIntA
GetPrivateProfileIntA PROTO STDCALL :DWORD,:DWORD,:DWORD,:DWORD
ENDIF

.data
rutaIni BYTE 'A:\sensor.ini',0
rutaCsv BYTE 'A:\lecturas.csv',0
rutaSalida BYTE 'A:\resultados.csv',0
seccion BYTE 'sensor',0
claveSitio BYTE 'SITIO',0
claveTiempo BYTE 'INTERVALO_MS',0
vacio BYTE 0
sitio BYTE 49 DUP(0)
largoSitio DWORD ?
intervalo DWORD ?
anterior DWORD ?
actual DWORD ?
nuevas DWORD ?
mascara DWORD ?
letra BYTE ?
hEntrada DWORD -1
hSalida DWORD -1
numero DWORD 0
caracter BYTE ?
fila BYTE 49 DUP(0)
largoFila DWORD 0
encabezado BYTE 'temperatura_c',0
cabSalida BYTE 'sitio,numero,temperatura_c',13,10
coma BYTE ','
finLinea BYTE 13,10
digitos BYTE 11 DUP(0)
largoNumero DWORD ?
inicioNumero DWORD ?
textoEspera BYTE 'Esperando memoria USB...',0
textoDetecta BYTE 'USB detectada: ',0
textoAbrir BYTE 'Leyendo archivo...',0
textoLectura BYTE 'Lectura ',0
textoDos BYTE ': ',0
textoC BYTE ' C',0
textoFin BYTE 'Proceso terminado. Puede retirar la USB.',0
textoError BYTE 'Error al abrir lecturas.csv',0
textoLeer BYTE 'Error al leer lecturas.csv',0
textoEscribir BYTE 'Error al escribir resultados.csv',0
espacios BYTE 79 DUP(' '),0
color DWORD ?
mensaje DWORD ?

.code
main PROC
    call Clrscr
    ; Guardar las unidades que ya estaban conectadas.
    call GetLogicalDrives
    mov anterior,eax
espera:
    mov eax,7
    mov edx,OFFSET textoEspera
    call Estado
buscar:
    mov eax,500
    call Delay
    call GetLogicalDrives
    cmp eax,0
    je buscar
    mov actual,eax
    mov ebx,anterior
    not ebx
    and eax,ebx
    mov nuevas,eax
    mov eax,actual
    mov anterior,eax
    mov mascara,1
    mov letra,'A'
revisar:
    mov eax,nuevas
    and eax,mascara
    cmp eax,0
    je siguiente
    mov al,letra
    mov rutaIni,al
    mov rutaCsv,al
    mov rutaSalida,al
    ; Windows devuelve la longitud del sitio y el intervalo del INI.
    INVOKE GetPrivateProfileStringA, ADDR seccion, ADDR claveSitio, ADDR vacio, ADDR sitio, 49, ADDR rutaIni
    cmp eax,0
    je siguiente
    cmp eax,48
    jae siguiente
    mov largoSitio,eax
    INVOKE GetPrivateProfileIntA, ADDR seccion, ADDR claveTiempo, 0, ADDR rutaIni
    cmp eax,0
    jle siguiente
    mov intervalo,eax
    call Sesion
    ; No repetir hasta que desaparezca la letra de unidad.
retirar:
    mov eax,500
    call Delay
    call GetLogicalDrives
    cmp eax,0
    je retirar
    mov actual,eax
    and eax,mascara
    cmp eax,0
    jne retirar
    mov eax,actual
    mov anterior,eax
    jmp espera
siguiente:
    shl mascara,1
    inc letra
    cmp letra,'Z'
    jbe revisar
    jmp buscar
main ENDP

; EAX = color, EDX = mensaje. Limpiar siempre el mismo renglon.
Estado PROC
    mov color,eax
    mov mensaje,edx
    mov eax,7
    call SetTextColor
    mov dh,2
    mov dl,0
    call Gotoxy
    mov edx,OFFSET espacios
    call WriteString
    mov dh,2
    mov dl,0
    call Gotoxy
    mov eax,color
    call SetTextColor
    mov edx,mensaje
    call WriteString
    ret
Estado ENDP

Sesion PROC
    mov numero,0
    mov hEntrada,-1
    mov hSalida,-1
    mov eax,11
    mov edx,OFFSET textoDetecta
    call Estado
    mov edx,OFFSET sitio
    call WriteString
    mov eax,1000
    call Delay
    mov eax,31
    mov edx,OFFSET textoAbrir
    call Estado
    mov eax,1000
    call Delay
    mov edx,OFFSET rutaCsv
    call OpenInputFile
    cmp eax,-1
    je errorAbrir
    mov hEntrada,eax
    ; La primera fila debe ser el encabezado.
    call LeerFila
    cmp eax,1
    jne errorLectura
    cmp largoFila,13
    jne errorLectura
    mov esi,0
comparar:
    mov al,fila[esi]
    cmp al,encabezado[esi]
    jne errorLectura
    inc esi
    cmp esi,13
    jb comparar
    ; Crear o reemplazar el archivo de salida.
    mov edx,OFFSET rutaSalida
    call CreateOutputFile
    cmp eax,-1
    je errorSalida
    mov hSalida,eax
    mov edx,OFFSET cabSalida
    mov ecx,SIZEOF cabSalida
    call Guardar
    cmp eax,0
    je errorSalida
otraFila:
    call LeerFila
    cmp eax,0
    je terminar
    cmp eax,2
    je errorLectura
    ; Conservar la temperatura exactamente como texto.
    inc numero
    mov eax,intervalo
    call Delay
    mov eax,10
    mov edx,OFFSET textoLectura
    call Estado
    mov eax,numero
    call WriteDec
    mov edx,OFFSET textoDos
    call WriteString
    mov edx,OFFSET fila
    call WriteString
    mov edx,OFFSET textoC
    call WriteString
    ; Escribir sitio, consecutivo y temperatura.
    mov edx,OFFSET sitio
    mov ecx,largoSitio
    call Guardar
    cmp eax,0
    je errorSalida
    mov edx,OFFSET coma
    mov ecx,1
    call Guardar
    cmp eax,0
    je errorSalida
    call NumeroTexto
    mov edx,inicioNumero
    mov ecx,largoNumero
    call Guardar
    cmp eax,0
    je errorSalida
    mov edx,OFFSET coma
    mov ecx,1
    call Guardar
    cmp eax,0
    je errorSalida
    mov edx,OFFSET fila
    mov ecx,largoFila
    call Guardar
    cmp eax,0
    je errorSalida
    mov edx,OFFSET finLinea
    mov ecx,2
    call Guardar
    cmp eax,0
    je errorSalida
    jmp otraFila
terminar:
    call Cerrar
    cmp eax,0
    je errorSalida
    mov eax,10
    mov edx,OFFSET textoFin
    call Estado
    ret
errorAbrir:
    call Cerrar
    mov edx,OFFSET textoError
    jmp mostrarError
errorLectura:
    call Cerrar
    mov edx,OFFSET textoLeer
    jmp mostrarError
errorSalida:
    call Cerrar
    mov edx,OFFSET textoEscribir
mostrarError:
    mov eax,12
    call Estado
    ret
Sesion ENDP

; Leer un byte por llamada. EAX: 0 fin, 1 fila, 2 error.
; Admite CRLF, LF y una ultima fila sin salto de linea.
LeerFila PROC
    mov largoFila,0
leerByte:
    mov eax,hEntrada
    mov edx,OFFSET caracter
    mov ecx,1
    call ReadFromFile
    jc fallo
    cmp eax,0
    je finArchivo
    cmp eax,1
    jne fallo
    mov al,caracter
    cmp al,13
    je leerByte
    cmp al,10
    je finFila
    mov esi,largoFila
    cmp esi,48
    jae fallo
    mov fila[esi],al
    inc largoFila
    jmp leerByte
finFila:
    cmp largoFila,0
    je leerByte
    jmp entregar
finArchivo:
    cmp largoFila,0
    je sinDatos
entregar:
    mov esi,largoFila
    mov fila[esi],0
    mov eax,1
    ret
sinDatos:
    mov eax,0
    ret
fallo:
    mov eax,2
    ret
LeerFila ENDP

; EDX = bytes, ECX = cantidad. EAX = 1 si se guardaron todos.
Guardar PROC USES ebx
    mov ebx,ecx
    mov eax,hSalida
    call WriteToFile
    jc noGuardado
    cmp eax,ebx
    jne noGuardado
    mov eax,1
    ret
noGuardado:
    mov eax,0
    ret
Guardar ENDP

; Convertir el consecutivo a caracteres decimales para el CSV.
NumeroTexto PROC USES ebx edi
    mov eax,numero
    mov ebx,10
    mov edi,OFFSET digitos
    add edi,10
    mov largoNumero,0
convertir:
    mov edx,0
    div ebx
    add dl,'0'
    dec edi
    mov [edi],dl
    inc largoNumero
    cmp eax,0
    jne convertir
    mov inicioNumero,edi
    ret
NumeroTexto ENDP

; Cerrar ambos archivos, incluso si uno de los cierres falla.
Cerrar PROC USES ebx
    mov ebx,1
    cmp hEntrada,-1
    je cerrarSalida
    mov eax,hEntrada
    call CloseFile
    mov hEntrada,-1
    cmp eax,0
    jne cerrarSalida
    mov ebx,0
cerrarSalida:
    cmp hSalida,-1
    je cerrado
    mov eax,hSalida
    call CloseFile
    mov hSalida,-1
    cmp eax,0
    jne cerrado
    mov ebx,0
cerrado:
    mov eax,ebx
    ret
Cerrar ENDP
END main
