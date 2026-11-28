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
