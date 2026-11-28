library ieee;
use ieee.std_logic_1164.all;

entity addsub8 is
  port (
    x    : in  std_logic_vector(7 downto 0);
    yb   : in  std_logic_vector(7 downto 0);
    sub  : in  std_logic;
    r    : out std_logic_vector(7 downto 0);
    cout : out std_logic;
    ovf  : out std_logic
  );
end entity addsub8;

architecture structural of addsub8 is
  signal y_mod : std_logic_vector(7 downto 0);
  signal c     : std_logic_vector(8 downto 0);
begin
  c(0) <= sub;

  y_mod <= yb xor (7 downto 0 => sub);

  gen_fa : for i in 0 to 7 generate
    fa_i : entity work.full_adder
      port map (
        a    => x(i),
        b    => y_mod(i),
        cin  => c(i),
        s    => r(i),
        cout => c(i + 1)
      );
  end generate gen_fa;

  cout <= c(8);
  ovf  <= c(7) xor c(8);
end architecture structural;
