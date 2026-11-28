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
