library ieee;
use ieee.std_logic_1164.all;
use work.clock_pkg.all;
entity display_mux is
    port (
        view_sel   : in  std_logic;
        clk_hour   : in  hour99_t;
        clk_min    : in  min_sec_t;
        clk_sec    : in  min_sec_t;
        clk_is_pm  : in  std_logic;
        timer_hour : in  hour99_t;
        timer_min  : in  min_sec_t;
        timer_sec  : in  min_sec_t;
        seg_h1     : out seg7_t;
        seg_h0     : out seg7_t;
        seg_m1     : out seg7_t;
        seg_m0     : out seg7_t;
        seg_s1     : out seg7_t;
        seg_s0     : out seg7_t;
        is_pm      : out std_logic
    );
end entity display_mux;
architecture structural of display_mux is
    signal s_show_h : hour99_t;
    signal s_show_m : hour99_t;
    signal s_show_s : hour99_t;

    signal bcd_h1, bcd_h0 : bcd_t;
    signal bcd_m1, bcd_m0 : bcd_t;
    signal bcd_s1, bcd_s0 : bcd_t;
begin

    -- Select between Clock and Timer values using CASE inside combinational process
    p_view_select : process(view_sel, clk_hour, clk_min, clk_sec, clk_is_pm,
                            timer_hour, timer_min, timer_sec)
    begin
        case view_sel is
            when '0' =>
                s_show_h <= clk_hour;
                s_show_m <= clk_min;
                s_show_s <= clk_sec;
                is_pm    <= clk_is_pm;
            when others =>
                s_show_h <= timer_hour;
                s_show_m <= timer_min;
                s_show_s <= timer_sec;
                is_pm    <= '0';
        end case;
    end process p_view_select;
    u_bcd_hour : entity work.bin_to_bcd
        port map (
            bin_in   => s_show_h,
            tens_out => bcd_h1,
            ones_out => bcd_h0
        );
    u_bcd_min : entity work.bin_to_bcd
        port map (
            bin_in   => s_show_m,
            tens_out => bcd_m1,
            ones_out => bcd_m0
        );

    u_bcd_sec : entity work.bin_to_bcd
        port map (
            bin_in   => s_show_s,
            tens_out => bcd_s1,
            ones_out => bcd_s0
        );
    u_seg_h1 : entity work.seven_seg_decoder
        port map (bcd_in => bcd_h1, seg_out => seg_h1);

    u_seg_h0 : entity work.seven_seg_decoder
        port map (bcd_in => bcd_h0, seg_out => seg_h0);

    u_seg_m1 : entity work.seven_seg_decoder
        port map (bcd_in => bcd_m1, seg_out => seg_m1);

    u_seg_m0 : entity work.seven_seg_decoder
        port map (bcd_in => bcd_m0, seg_out => seg_m0);

    u_seg_s1 : entity work.seven_seg_decoder
        port map (bcd_in => bcd_s1, seg_out => seg_s1);

    u_seg_s0 : entity work.seven_seg_decoder
        port map (bcd_in => bcd_s0, seg_out => seg_s0);
end architecture structural;
