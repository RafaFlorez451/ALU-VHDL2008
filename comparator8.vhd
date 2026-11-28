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
  igual(8) <= '1';
  mayor(8) <= '0';

  gen_cmp : for i in 7 downto 0 generate
    igual(i) <= igual(i + 1) and (a(i) xnor b(i));
    mayor(i) <= mayor(i + 1) or (igual(i + 1) and a(i) and not b(i));
  end generate gen_cmp;

  eq <= igual(0);
  gt <= mayor(0);
end architecture structural;
