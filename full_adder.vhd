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
