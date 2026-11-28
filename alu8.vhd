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
