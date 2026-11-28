-- ALU8 completa en un solo archivo (para pegar en RapidRTL). Entidad superior: alu8

-- ============================================================
-- Módulo 1: Sumador completo de 1 bit (FA)
--   S    = A xor B xor Cin
--   Cout = (A and B) or (Cin and (A xor B))
--
--   A B Cin | S Cout
--   0 0 0   | 0 0
--   0 0 1   | 1 0
--   0 1 0   | 1 0
--   0 1 1   | 0 1
--   1 0 0   | 1 0
--   1 0 1   | 0 1
--   1 1 0   | 0 1
--   1 1 1   | 1 1
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity full_adder is
  port (
    a, b, cin : in  std_logic;
    s, cout   : out std_logic
  );
end entity full_adder;

architecture gates of full_adder is
  signal p : std_logic;  -- señal de propagación (a xor b)
begin
  p    <= a xor b;
  s    <= p xor cin;
  cout <= (a and b) or (cin and p);
end architecture gates;

-- ============================================================
-- Módulo 2: Sumador/restador de 8 bits por propagación de acarreo
--   R = X + (Yb xor SUB) + SUB
--   SUB = 0 -> suma      R = X + Yb
--   SUB = 1 -> resta     R = X + not(Yb) + 1 = X - Yb  (complemento a dos)
--
-- Ocho sumadores completos en cascada: Cout(i) -> Cin(i+1).
-- c(0) = SUB es el acarreo de entrada (el "+1" del complemento a dos).
-- Cout = c(8)                    -> acarreo sin signo
-- Ovf  = c(7) xor c(8)           -> desbordamiento con signo
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity addsub8 is
  port (
    x    : in  std_logic_vector(7 downto 0);
    yb   : in  std_logic_vector(7 downto 0);
    sub  : in  std_logic;
    r    : out std_logic_vector(7 downto 0);
    cout : out std_logic;
    ovf  : out std_logic
  );
end entity addsub8;

architecture structural of addsub8 is
  signal y_mod : std_logic_vector(7 downto 0);  -- Yb xor SUB
  signal c     : std_logic_vector(8 downto 0);  -- cadena de acarreos
begin
  c(0) <= sub;

  -- Cada XOR deja pasar Yb (SUB=0) o lo invierte (SUB=1)
  y_mod <= yb xor (7 downto 0 => sub);

  -- for ... generate: crea 8 instancias físicas del sumador completo
  gen_fa : for i in 0 to 7 generate
    fa_i : entity work.full_adder
      port map (
        a    => x(i),
        b    => y_mod(i),
        cin  => c(i),
        s    => r(i),
        cout => c(i + 1)
      );
  end generate gen_fa;

  cout <= c(8);
  ovf  <= c(7) xor c(8);
end architecture structural;

-- ============================================================
-- Módulo 3: Unidad aritmética (ADD, SUB, INC, DEC)
-- Reutiliza UN solo sumador/restador (addsub8).
--
--   op2 | Operación | Segundo operando | SUB
--   00  | ADD A+B   | B                | 0
--   01  | SUB A-B   | B                | 1
--   10  | INC A+1   | 00000001         | 0
--   11  | DEC A-1   | 00000001         | 1
--
--   SUB = op2(0)                  (bit 0 decide sumar o restar)
--   operando = B si op2(1)='0'    (bit 1 decide B o la constante 1)
--
-- Banderas de carry resultantes (convención de la guía):
--   ADD: acarreo de salida      SUB: 1 si A >= B (sin préstamo)
--   INC: acarreo de A+1         DEC: 1 si A >= 1 (sin préstamo)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity arith_unit is
  port (
    a, b : in  std_logic_vector(7 downto 0);
    op2  : in  std_logic_vector(1 downto 0);
    r    : out std_logic_vector(7 downto 0);
    c    : out std_logic;
    v    : out std_logic
  );
end entity arith_unit;

architecture structural of arith_unit is
  signal operand : std_logic_vector(7 downto 0);
  signal sub     : std_logic;
begin
  sub <= op2(0);

  -- Multiplexor 2:1 del segundo operando
  operand <= b when op2(1) = '0' else "00000001";

  u_addsub : entity work.addsub8
    port map (
      x    => a,
      yb   => operand,
      sub  => sub,
      r    => r,
      cout => c,
      ovf  => v
    );
end architecture structural;

-- ============================================================
-- Módulo 4: Unidad lógica bit a bit
--   op2 | Operación
--   00  | A AND B
--   01  | A OR  B
--   10  | A XOR B
--   11  | NOT A     (B no interviene)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity logic_unit is
  port (
    a, b : in  std_logic_vector(7 downto 0);
    op2  : in  std_logic_vector(1 downto 0);
    r    : out std_logic_vector(7 downto 0)
  );
end entity logic_unit;

architecture rtl of logic_unit is
begin
  -- Multiplexor 4:1 de 8 bits
  with op2 select
    r <= a and b when "00",
         a or  b when "01",
         a xor b when "10",
         not a   when others;
end architecture rtl;

-- ============================================================
-- Módulo 5: Unidad de desplazamiento lógico (una posición)
--   dir = 0 -> SHL: Y = A(6..0) & '0'   entra 0 en Y(0), se descarta A(7)
--   dir = 1 -> SHR: Y = '0' & A(7..1)   entra 0 en Y(7), se descarta A(0)
-- Es solo recableado + un multiplexor 2:1; no hay compuertas de cálculo.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity shift_unit is
  port (
    a   : in  std_logic_vector(7 downto 0);
    dir : in  std_logic;
    r   : out std_logic_vector(7 downto 0)
  );
end entity shift_unit;

architecture rtl of shift_unit is
begin
  r <= a(6 downto 0) & '0' when dir = '0' else
       '0' & a(7 downto 1);
end architecture rtl;

-- ============================================================
-- Módulo 6: Comparador de magnitud sin signo (iterativo, desde el MSB)
--   e(i)      = A(i) xnor B(i)                bit i igual
--   igual(i)  = igual(i+1) and e(i)           todos los bits de 7..i iguales
--   mayor(i)  = mayor(i+1) or (igual(i+1) and A(i) and not B(i))
--
--   A > B  si en el primer bit (desde el MSB) donde difieren, A tiene 1 y B 0.
--   EQ = igual(0)   GT = mayor(0)
-- Se comparan como números sin signo: 10000000 (128) > 01111111 (127).
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity comparator8 is
  port (
    a, b : in  std_logic_vector(7 downto 0);
    eq   : out std_logic;
    gt   : out std_logic
  );
end entity comparator8;

architecture structural of comparator8 is
  signal igual : std_logic_vector(8 downto 0);
  signal mayor : std_logic_vector(8 downto 0);
begin
  igual(8) <= '1';   -- antes del MSB no hay diferencias
  mayor(8) <= '0';

  gen_cmp : for i in 7 downto 0 generate
    igual(i) <= igual(i + 1) and (a(i) xnor b(i));
    mayor(i) <= mayor(i + 1) or (igual(i + 1) and a(i) and not b(i));
  end generate gen_cmp;

  eq <= igual(0);
  gt <= mayor(0);
end architecture structural;

-- ============================================================
-- Entidad superior: ALU8 (combinacional, sin reloj)
--
--   OP   | Nombre | Unidad que produce Y
--   0000 | ADD    | aritmética
--   0001 | SUB    | aritmética
--   0010 | INC    | aritmética
--   0011 | DEC    | aritmética
--   0100 | AND    | lógica
--   0101 | OR     | lógica
--   0110 | XOR    | lógica
--   0111 | NOT    | lógica
--   1000 | SHL    | desplazamiento
--   1001 | SHR    | desplazamiento
--   1010 | EQ     | comparador  (Y = 0000000 & eq)
--   1011 | GT     | comparador  (Y = 0000000 & gt)
--   11xx | RESERV | Y = 00000000
--
-- Banderas:
--   Z = 1 si Y = 00000000 (todas las operaciones)
--   N = Y(7)
--   C, V = salidas de la unidad aritmética solo si OP(3..2) = "00"; si no, 0
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity alu8 is
  port (
    A  : in  std_logic_vector(7 downto 0);
    B  : in  std_logic_vector(7 downto 0);
    OP : in  std_logic_vector(3 downto 0);
    Y  : out std_logic_vector(7 downto 0);
    Z  : out std_logic;
    N  : out std_logic;
    C  : out std_logic;
    V  : out std_logic
  );
end entity alu8;

architecture structural of alu8 is
  -- Señales internas: salida de cada bloque
  signal r_arith, r_logic, r_shift : std_logic_vector(7 downto 0);
  signal c_arith, v_arith          : std_logic;
  signal eq, gt                    : std_logic;
  signal y_int                     : std_logic_vector(7 downto 0);
  signal es_arit                   : std_logic;
begin

  -- ---------- Bloques funcionales (todos calculan en paralelo) ----------
  u_arith : entity work.arith_unit
    port map (a => A, b => B, op2 => OP(1 downto 0),
              r => r_arith, c => c_arith, v => v_arith);

  u_logic : entity work.logic_unit
    port map (a => A, b => B, op2 => OP(1 downto 0), r => r_logic);

  u_shift : entity work.shift_unit
    port map (a => A, dir => OP(0), r => r_shift);

  u_cmp : entity work.comparator8
    port map (a => A, b => B, eq => eq, gt => gt);

  -- ---------- Selector de resultado (multiplexor) ----------
  with OP select
    y_int <= r_arith            when "0000" | "0001" | "0010" | "0011",
             r_logic            when "0100" | "0101" | "0110" | "0111",
             r_shift            when "1000" | "1001",
             "0000000" & eq     when "1010",
             "0000000" & gt     when "1011",
             "00000000"         when others;   -- 1100..1111 reservados

  Y <= y_int;

  -- ---------- Banderas ----------
  es_arit <= not OP(3) and not OP(2);          -- OP = 00xx

  Z <= not (y_int(7) or y_int(6) or y_int(5) or y_int(4) or
            y_int(3) or y_int(2) or y_int(1) or y_int(0));   -- NOR de 8 entradas
  N <= y_int(7);
  C <= c_arith and es_arit;
  V <= v_arith and es_arit;

end architecture structural;
