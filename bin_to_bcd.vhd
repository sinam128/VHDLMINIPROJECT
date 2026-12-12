library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.clock_pkg.all;
entity bin_to_bcd is
    port (
        bin_in   : in  hour99_t;
        tens_out : out bcd_t;
        ones_out : out bcd_t
    );
end entity bin_to_bcd;
architecture behavioral of bin_to_bcd is
begin
    p_bcd : process(bin_in)
        variable v_tens : integer range 0 to 9;
        variable v_ones : integer range 0 to 9;
    begin
        v_tens   := bin_in / 10;
        v_ones   := bin_in mod 10;
        tens_out <= std_logic_vector(to_unsigned(v_tens, 4));
        ones_out <= std_logic_vector(to_unsigned(v_ones, 4));
    end process p_bcd;
end architecture behavioral;
