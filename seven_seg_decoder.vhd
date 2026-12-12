library ieee;
use ieee.std_logic_1164.all;
use work.clock_pkg.all;
entity seven_seg_decoder is
    port (
        bcd_in  : in  bcd_t;
        seg_out : out seg7_t
    );
end entity seven_seg_decoder;
architecture dataflow of seven_seg_decoder is
begin
    with bcd_in select
        seg_out <= SEG_0     when "0000",
                   SEG_1     when "0001",
                   SEG_2     when "0010",
                   SEG_3     when "0011",
                   SEG_4     when "0100",
                   SEG_5     when "0101",
                   SEG_6     when "0110",
                   SEG_7     when "0111",
                   SEG_8     when "1000",
                   SEG_9     when "1001",
                   SEG_BLANK when others;
end architecture dataflow;
