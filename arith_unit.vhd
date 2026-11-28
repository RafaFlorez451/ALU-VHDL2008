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
