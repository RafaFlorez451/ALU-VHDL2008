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
