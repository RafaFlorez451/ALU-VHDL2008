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
