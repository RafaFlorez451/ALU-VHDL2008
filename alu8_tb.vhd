-- ============================================================
-- Banco de pruebas de ALU8 (VHDL-2008, ejecutar con GHDL)
--   Parte 1: 18 pruebas de aceptación de la guía
--   Parte 2: 25 casos propios (límites aritméticos, lógica,
--            desplazamientos, comparaciones y reservados)
--   Parte 3: verificación exhaustiva: 256 x 256 x 16 OP
--            = 1 048 576 combinaciones (incluye las 4 reservadas)
--            contra un modelo de referencia independiente.
-- Todas las comprobaciones usan aserciones.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity alu8_tb is
end entity alu8_tb;

architecture sim of alu8_tb is

  signal A, B, Y    : std_logic_vector(7 downto 0) := (others => '0');
  signal OP         : std_logic_vector(3 downto 0) := (others => '0');
  signal Z, N, C, V : std_logic;

  -- Un caso dirigido: entradas y resultado esperado (flags en orden Z N C V)
  type caso_t is record
    a, b : std_logic_vector(7 downto 0);
    op   : std_logic_vector(3 downto 0);
    y    : std_logic_vector(7 downto 0);
    zncv : std_logic_vector(3 downto 0);  -- Z N C V
  end record;
  type tabla_t is array (natural range <>) of caso_t;

  -- Parte 1: tabla de la sección 9 de la guía
  constant ACEPTACION : tabla_t := (
    ("00000011", "00000010", "0000", "00000101", "0000"),
    ("11111111", "00000001", "0000", "00000000", "1010"),
    ("01111111", "00000001", "0000", "10000000", "0101"),
    ("00001001", "00000011", "0001", "00000110", "0010"),
    ("00000000", "00000001", "0001", "11111111", "0100"),
    ("01111111", "00000000", "0010", "10000000", "0101"),
    ("11111111", "00000000", "0010", "00000000", "1010"),
    ("00000000", "00000000", "0011", "11111111", "0100"),
    ("10000000", "00000000", "0011", "01111111", "0011"),
    ("01010101", "00001111", "0100", "00000101", "0000"),
    ("01010101", "00001111", "0101", "01011111", "0000"),
    ("01010101", "00001111", "0110", "01011010", "0000"),
    ("01010101", "00000000", "0111", "10101010", "0100"),
    ("10000001", "00000000", "1000", "00000010", "0000"),
    ("10000001", "00000000", "1001", "01000000", "0000"),
    ("10101010", "10101010", "1010", "00000001", "0000"),
    ("10101010", "01010101", "1011", "00000001", "0000"),
    ("00000000", "00000000", "1100", "00000000", "1000")
  );

  -- Parte 2: casos propios
  constant PROPIOS : tabla_t := (
    -- Límites aritméticos
    (x"80", x"80", "0000", x"00", "1011"),  -- ADD -128+-128: carry, overflow negativo, cero
    (x"40", x"40", "0000", x"80", "0101"),  -- ADD 64+64: overflow positivo
    (x"FF", x"FF", "0000", x"FE", "0110"),  -- ADD 255+255: carry sin overflow
    (x"7F", x"80", "0000", x"FF", "0100"),  -- ADD 127+(-128) = -1: ni carry ni overflow
    (x"80", x"01", "0001", x"7F", "0011"),  -- SUB -128-1: overflow, sin préstamo
    (x"7F", x"FF", "0001", x"80", "0101"),  -- SUB 127-(-1)=128: overflow, con préstamo
    (x"05", x"05", "0001", x"00", "1010"),  -- SUB A=B: cero, C=1 (A>=B)
    (x"00", x"80", "0001", x"80", "0101"),  -- SUB 0-(-128): overflow, préstamo
    (x"80", x"00", "0010", x"81", "0100"),  -- INC -128 -> -127
    (x"01", x"00", "0011", x"00", "1010"),  -- DEC 1 -> 0: cero, sin préstamo
    (x"FF", x"00", "0011", x"FE", "0110"),  -- DEC 255 -> 254
    -- Lógica y desplazamientos
    (x"FF", x"00", "0100", x"00", "1000"),  -- AND con 0 borra todo
    (x"FF", x"FF", "0110", x"00", "1000"),  -- XOR consigo mismo = 0
    (x"FF", x"00", "0111", x"00", "1000"),  -- NOT 11111111
    (x"80", x"00", "1000", x"00", "1000"),  -- SHL descarta el MSB; C sigue en 0
    (x"01", x"00", "1001", x"00", "1000"),  -- SHR descarta el LSB
    (x"7F", x"00", "1000", x"FE", "0100"),  -- SHL deja N=1
    -- Comparaciones (sin signo) y reservados
    (x"00", x"00", "1010", x"01", "0000"),  -- EQ 0 = 0
    (x"12", x"13", "1010", x"00", "1000"),  -- EQ difieren solo en el LSB
    (x"80", x"7F", "1011", x"01", "0000"),  -- GT 128 > 127 (sin signo)
    (x"7F", x"7F", "1011", x"00", "1000"),  -- GT iguales -> 0
    (x"00", x"FF", "1011", x"00", "1000"),  -- GT 0 > 255 -> 0
    (x"FF", x"FF", "1101", x"00", "1000"),  -- reservado 1101
    (x"AA", x"55", "1110", x"00", "1000"),  -- reservado 1110
    (x"80", x"80", "1111", x"00", "1000")   -- reservado 1111
  );

  -- Modelo de referencia (conductual, independiente del hardware)
  procedure modelo (pa, pb : in  std_logic_vector(7 downto 0);
                    pop  : in  std_logic_vector(3 downto 0);
                    py   : out std_logic_vector(7 downto 0);
                    zncv : out std_logic_vector(3 downto 0)) is
    variable ua, ub   : integer;   -- sin signo 0..255
    variable sa, sb   : integer;   -- con signo -128..127
    variable res, sr  : integer;
    variable cc, vv   : std_logic := '0';
    variable yy       : std_logic_vector(7 downto 0);
  begin
    ua := to_integer(unsigned(pa));  ub := to_integer(unsigned(pb));
    sa := to_integer(signed(pa));    sb := to_integer(signed(pb));
    cc := '0'; vv := '0'; res := 0; sr := 0;
    case pop is
      when "0000" => res := ua + ub; sr := sa + sb;
                     if res > 255 then cc := '1'; end if;
      when "0001" => res := ua - ub; sr := sa - sb;
                     if ua >= ub then cc := '1'; end if;
      when "0010" => res := ua + 1;  sr := sa + 1;
                     if res > 255 then cc := '1'; end if;
      when "0011" => res := ua - 1;  sr := sa - 1;
                     if ua >= 1 then cc := '1'; end if;
      when others => null;
    end case;
    if pop(3 downto 2) = "00" then
      yy := std_logic_vector(to_unsigned(res mod 256, 8));
      if sr > 127 or sr < -128 then vv := '1'; end if;
    else
      case pop is
        when "0100" => yy := pa and pb;
        when "0101" => yy := pa or pb;
        when "0110" => yy := pa xor pb;
        when "0111" => yy := not pa;
        when "1000" => yy := std_logic_vector(shift_left(unsigned(pa), 1));
        when "1001" => yy := std_logic_vector(shift_right(unsigned(pa), 1));
        when "1010" => if ua = ub then yy := x"01"; else yy := x"00"; end if;
        when "1011" => if ua > ub then yy := x"01"; else yy := x"00"; end if;
        when others => yy := x"00";
      end case;
    end if;
    py := yy;
    if yy = x"00" then zncv(3) := '1'; else zncv(3) := '0'; end if;
    zncv(2) := yy(7);
    zncv(1) := cc;
    zncv(0) := vv;
  end procedure;

  function nombre (cod : std_logic_vector(3 downto 0)) return string is
  begin
    case cod is
      when "0000" => return "ADD"; when "0001" => return "SUB";
      when "0010" => return "INC"; when "0011" => return "DEC";
      when "0100" => return "AND"; when "0101" => return "OR ";
      when "0110" => return "XOR"; when "0111" => return "NOT";
      when "1000" => return "SHL"; when "1001" => return "SHR";
      when "1010" => return "EQ "; when "1011" => return "GT ";
      when others => return "RES";
    end case;
  end function;

begin

  dut : entity work.alu8
    port map (A => A, B => B, OP => OP, Y => Y, Z => Z, N => N, C => C, V => V);

  pruebas : process
    variable l        : line;
    variable fallos   : natural := 0;
    variable total    : natural := 0;
    variable y_ref    : std_logic_vector(7 downto 0);
    variable f_ref    : std_logic_vector(3 downto 0);
    variable f_obt    : std_logic_vector(3 downto 0);

    procedure ejecutar_tabla (titulo : string; t : tabla_t) is
      variable ok : boolean;
    begin
      write(l, string'("")); writeline(output, l);
      write(l, titulo); writeline(output, l);
      write(l, string'("#   A        B        OP   Nom  Y esperado ZNCV | Y obtenido ZNCV | Res"));
      writeline(output, l);
      for i in t'range loop
        A <= t(i).a; B <= t(i).b; OP <= t(i).op;
        wait for 10 ns;
        f_obt := Z & N & C & V;
        ok := (Y = t(i).y) and (f_obt = t(i).zncv);
        assert ok
          report titulo & ": falla el caso " & integer'image(i + 1) severity error;
        if not ok then fallos := fallos + 1; end if;
        total := total + 1;
        write(l, integer'image(i + 1), left, 4);
        write(l, to_string(t(i).a) & " " & to_string(t(i).b) & " " &
                 to_string(t(i).op) & " " & nombre(t(i).op) & "  " &
                 to_string(t(i).y) & "   " & to_string(t(i).zncv) & " | " &
                 to_string(Y) & "   " & to_string(f_obt) & " | ");
        if ok then write(l, string'("OK")); else write(l, string'("FALLO")); end if;
        writeline(output, l);
      end loop;
    end procedure;

  begin
    -- Validar que el modelo de referencia coincide con la tabla de la guía
    for i in ACEPTACION'range loop
      modelo(ACEPTACION(i).a, ACEPTACION(i).b, ACEPTACION(i).op, y_ref, f_ref);
      assert y_ref = ACEPTACION(i).y and f_ref = ACEPTACION(i).zncv
        report "El modelo de referencia no coincide con la guía en el caso " &
               integer'image(i + 1) severity failure;
    end loop;

    ejecutar_tabla("PARTE 1 - Pruebas de aceptacion de la guia (18)", ACEPTACION);
    ejecutar_tabla("PARTE 2 - Casos propios (25)", PROPIOS);

    -- Parte 3: exhaustiva
    write(l, string'("")); writeline(output, l);
    write(l, string'("PARTE 3 - Verificacion exhaustiva 256 x 256 x 16 ..."));
    writeline(output, l);
    for o in 0 to 15 loop
      for ia in 0 to 255 loop
        for ib in 0 to 255 loop
          A  <= std_logic_vector(to_unsigned(ia, 8));
          B  <= std_logic_vector(to_unsigned(ib, 8));
          OP <= std_logic_vector(to_unsigned(o, 4));
          wait for 1 ns;
          modelo(A, B, OP, y_ref, f_ref);
          f_obt := Z & N & C & V;
          total := total + 1;
          if Y /= y_ref or f_obt /= f_ref then
            fallos := fallos + 1;
            assert false report "Exhaustiva: falla A=" & to_hstring(A) & " B=" &
              to_hstring(B) & " OP=" & to_string(OP) severity error;
          end if;
        end loop;
      end loop;
    end loop;
    write(l, string'("Combinaciones exhaustivas revisadas: 1048576 (786432 validas + 262144 reservadas)"));
    writeline(output, l);

    write(l, string'("")); writeline(output, l);
    write(l, string'("RESUMEN: ") & integer'image(total) & " comprobaciones, " &
             integer'image(fallos) & " fallos");
    writeline(output, l);
    assert fallos = 0 report "HAY FALLOS EN LA VERIFICACION" severity failure;
    std.env.finish;
  end process;

end architecture sim;
