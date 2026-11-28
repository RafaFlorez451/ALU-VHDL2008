-- ============================================================
-- Módulo 2: Sumador/restador de 8 bits por propagación de acarreo
--   R = X + (Yb xor SUB) + SUB
--   SUB = 0 -> suma      R = X + Yb
--   SUB = 1 -> resta     R = X + not(Yb) + 1 = X - Yb  (complemento a dos)
--
-- Ocho sumadores completos en cascada: Cout(i) -> Cin(i+1).
-- c(0) = SUB es el acarreo de entrada (el "+1" del complemento a dos).
-- Cout = c(8)                    -> acarreo sin signo
-- Ovf  = c(7) xor c(8)           -> desbordamiento con signo
-- ============================================================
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
  signal y_mod : std_logic_vector(7 downto 0);  -- Yb xor SUB
  signal c     : std_logic_vector(8 downto 0);  -- cadena de acarreos
begin
  c(0) <= sub;

  -- Cada XOR deja pasar Yb (SUB=0) o lo invierte (SUB=1)
  y_mod <= yb xor (7 downto 0 => sub);

  -- for ... generate: crea 8 instancias físicas del sumador completo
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
