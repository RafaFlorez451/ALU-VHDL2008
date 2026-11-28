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
  with op2 select
    r <= a and b when "00",
         a or  b when "01",
         a xor b when "10",
         not a   when others;
end architecture rtl;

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

library ieee;
use ieee.std_logic_1164.all;

entity alu8 is
  port (
    A  : in  std_logic_vector(7 downto 0);
    B  : in  std_logic_vector(7 downto 0);
    OP : in  std_logic_vector(3 downto 0);
    Y  : out std_logic_vector(7 downto 0);
    Z  : out std_logic;
    N  : out std_logic;
    C  : out std_logic;
    V  : out std_logic
  );
end entity alu8;

architecture structural of alu8 is

  signal r_arith, r_logic, r_shift : std_logic_vector(7 downto 0);
  signal c_arith, v_arith          : std_logic;
  signal eq, gt                    : std_logic;
  signal y_int                     : std_logic_vector(7 downto 0);
  signal es_arit                   : std_logic;
begin

  u_arith : entity work.arith_unit
    port map (a => A, b => B, op2 => OP(1 downto 0),
              r => r_arith, c => c_arith, v => v_arith);

  u_logic : entity work.logic_unit
    port map (a => A, b => B, op2 => OP(1 downto 0), r => r_logic);

  u_shift : entity work.shift_unit
    port map (a => A, dir => OP(0), r => r_shift);

  u_cmp : entity work.comparator8
    port map (a => A, b => B, eq => eq, gt => gt);

  with OP select
    y_int <= r_arith            when "0000" | "0001" | "0010" | "0011",
             r_logic            when "0100" | "0101" | "0110" | "0111",
             r_shift            when "1000" | "1001",
             "0000000" & eq     when "1010",
             "0000000" & gt     when "1011",
             "00000000"         when others;

  Y <= y_int;

  es_arit <= not OP(3) and not OP(2);

  Z <= not (y_int(7) or y_int(6) or y_int(5) or y_int(4) or
            y_int(3) or y_int(2) or y_int(1) or y_int(0));
  N <= y_int(7);
  C <= c_arith and es_arit;
  V <= v_arith and es_arit;

end architecture structural;
