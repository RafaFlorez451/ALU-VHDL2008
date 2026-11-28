# ALU de 8 bits en VHDL-2008 – Circuitos Digitales I

ALU combinacional de 8 bits con 12 operaciones y banderas Z, N, C y V.

## Archivos

| Archivo | Módulo | Contenido |
|---|---|---|
| `full_adder.vhd` | `full_adder` | Sumador completo de 1 bit (compuertas) |
| `addsub8.vhd` | `addsub8` | Sumador/restador de 8 bits: 8 FA en cascada + XOR de complemento a dos |
| `arith_unit.vhd` | `arith_unit` | ADD, SUB, INC, DEC reutilizando un solo `addsub8` |
| `logic_unit.vhd` | `logic_unit` | AND, OR, XOR, NOT |
| `shift_unit.vhd` | `shift_unit` | SHL, SHR lógicos de una posición |
| `comparator8.vhd` | `comparator8` | EQ y GT sin signo (comparador iterativo desde el MSB) |
| `alu8.vhd` | `alu8` | Entidad superior: selector de resultado y banderas |
| `alu8_completo.vhd` | — | Todos los módulos en un solo archivo (para RapidRTL) |
| `alu8_tb.vhd` | `alu8_tb` | Banco de pruebas con aserciones |
| `registro_simulacion.txt` | — | Registro de ejecución del banco de pruebas |

Jerarquía:

```
alu8
├── arith_unit
│   └── addsub8
│       └── full_adder ×8  (for ... generate)
├── logic_unit
├── shift_unit
└── comparator8
```

## Tabla de operaciones

| OP | Nombre | Operación |
|---|---|---|
| 0000 | ADD | A + B |
| 0001 | SUB | A − B |
| 0010 | INC | A + 1 |
| 0011 | DEC | A − 1 |
| 0100 | AND | A AND B |
| 0101 | OR | A OR B |
| 0110 | XOR | A XOR B |
| 0111 | NOT | NOT A |
| 1000 | SHL | A << 1 (entra 0) |
| 1001 | SHR | A >> 1 (entra 0) |
| 1010 | EQ | 00000001 si A = B |
| 1011 | GT | 00000001 si A > B sin signo |
| 1100–1111 | RESERVADO | Y = 00000000, Z = 1 |

## Uso en RapidRTL

1. Seleccionar el estándar VHDL-2008.
2. Agregar los siete archivos de módulos (o solo `alu8_completo.vhd`).
3. Seleccionar `alu8` como entidad superior y generar el esquema.
4. Para ver cada bloque por separado, seleccionar como entidad superior `full_adder`, `addsub8`, etc.

## Ejecución del banco de pruebas con GHDL

```
ghdl -a --std=08 full_adder.vhd addsub8.vhd arith_unit.vhd logic_unit.vhd shift_unit.vhd comparator8.vhd alu8.vhd alu8_tb.vhd
ghdl -e --std=08 alu8_tb
ghdl -r --std=08 alu8_tb > registro_simulacion.txt
```

Comprobación de síntesis: `ghdl --synth --std=08 alu8`

## Verificación

- Parte 1: las 18 pruebas de aceptación de la guía.
- Parte 2: 25 casos propios (acarreo, préstamo, overflow positivo y negativo, límites de INC/DEC, lógica, desplazamientos, comparaciones y reservados).
- Parte 3: verificación exhaustiva de 256 × 256 × 16 = 1 048 576 combinaciones (786 432 válidas + 262 144 reservadas) contra un modelo de referencia conductual.

Resultado: 1 048 619 comprobaciones, 0 fallos (ver `registro_simulacion.txt`).

## Referencias

IEEE Std 1076-2008 (VHDL); paquetes IEEE.STD_LOGIC_1164 e IEEE.NUMERIC_STD; documentación de GHDL.
