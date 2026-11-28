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
