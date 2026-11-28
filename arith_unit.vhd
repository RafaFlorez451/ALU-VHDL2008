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
