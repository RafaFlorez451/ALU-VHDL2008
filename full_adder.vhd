library ieee;
use ieee.std_logic_1164.all;

entity full_adder is
  port (
    a, b, cin : in  std_logic;
    s, cout   : out std_logic
  );
end entity full_adder;

architecture gates of full_adder is
  signal p : std_logic;
begin
  p    <= a xor b;
  s    <= p xor cin;
  cout <= (a and b) or (cin and p);
end architecture gates;
