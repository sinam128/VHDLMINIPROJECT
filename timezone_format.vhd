library ieee;
use ieee.std_logic_1164.all;
use work.clock_pkg.all;
entity timezone_format is
    port (
        gmt_hour  : in  hour24_t;
        gmt_min   : in  min_sec_t;
        gmt_sec   : in  min_sec_t;
        city_sel  : in  std_logic;
        fmt_12h   : in  std_logic;
        teh_hour  : out hour24_t;
        teh_min   : out min_sec_t;
        teh_sec   : out min_sec_t;
        disp_hour : out hour99_t;
        disp_min  : out min_sec_t;
        disp_sec  : out min_sec_t;
        clk_is_pm : out std_logic
    );
end entity timezone_format;
architecture behavioral of timezone_format is
    signal s_teh_hour : hour24_t;
    signal s_teh_min  : min_sec_t;
    signal s_sel_hour : hour24_t;
    signal s_sel_min  : min_sec_t;
begin
    p_tehran_calc : process(gmt_hour, gmt_min)
        variable v_min_sum  : integer range 0 to 89;
        variable v_carry_h  : integer range 0 to 1;
        variable v_hour_sum : integer range 0 to 27;
    begin
        v_min_sum := gmt_min + TEHRAN_OFFSET_M;
        if v_min_sum >= 60 then
            s_teh_min <= v_min_sum - 60;
            v_carry_h := 1;
        else
            s_teh_min <= v_min_sum;
            v_carry_h := 0;
        end if;

        v_hour_sum := gmt_hour + TEHRAN_OFFSET_H + v_carry_h;
        if v_hour_sum >= 24 then
            s_teh_hour <= v_hour_sum - 24;
        else
            s_teh_hour <= v_hour_sum;
        end if;
    end process p_tehran_calc;
    teh_hour <= s_teh_hour;
    teh_min  <= s_teh_min;
    teh_sec  <= gmt_sec;
    with city_sel select
        s_sel_hour <= s_teh_hour when '1',
                      gmt_hour   when others;

    with city_sel select
        s_sel_min  <= s_teh_min  when '1',
                      gmt_min    when others;
    p_format_12_24 : process(s_sel_hour, fmt_12h)
    begin
        if fmt_12h = '0' then
            disp_hour <= s_sel_hour;
            clk_is_pm <= '0';
        else
            if s_sel_hour = 0 then
                disp_hour <= 12;
                clk_is_pm <= '0';
            elsif s_sel_hour < 12 then
                disp_hour <= s_sel_hour;
                clk_is_pm <= '0';
            elsif s_sel_hour = 12 then
                disp_hour <= 12;
                clk_is_pm <= '1';
            else
                disp_hour <= s_sel_hour - 12;
                clk_is_pm <= '1';
            end if;
        end if;
    end process p_format_12_24;
    disp_min <= s_sel_min;
    disp_sec <= gmt_sec;
end architecture behavioral;
