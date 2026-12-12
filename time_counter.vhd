library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.clock_pkg.all;
entity time_counter is
    port (
        clk         : in  std_logic;
        rst         : in  std_logic;
        tick_1hz    : in  std_logic;
        set_time_en : in  std_logic;
        set_hour    : in  std_logic_vector(4 downto 0);
        set_min     : in  std_logic_vector(5 downto 0);
        set_sec     : in  std_logic_vector(5 downto 0);
        gmt_hour    : out hour24_t;
        gmt_min     : out min_sec_t;
        gmt_sec     : out min_sec_t
    );
end entity time_counter;
architecture behavioral of time_counter is
    signal r_hour : hour24_t  := 0;
    signal r_min  : min_sec_t := 0;
    signal r_sec  : min_sec_t := 0;
begin
    p_gmt_clock : process(clk, rst)
        variable v_set_h : integer range 0 to 31;
        variable v_set_m : integer range 0 to 63;
        variable v_set_s : integer range 0 to 63;
    begin
        if rst = '1' then
            r_hour <= 0;
            r_min  <= 0;
            r_sec  <= 0;
        elsif rising_edge(clk) then
            if set_time_en = '1' then
                v_set_h := to_integer(unsigned(set_hour));
                v_set_m := to_integer(unsigned(set_min));
                v_set_s := to_integer(unsigned(set_sec));
                if v_set_h <= 23 then
                    r_hour <= v_set_h;
                else
                    r_hour <= 23;
                end if;
                if v_set_m <= 59 then
                    r_min <= v_set_m;
                else
                    r_min <= 59;
                end if;
                if v_set_s <= 59 then
                    r_sec <= v_set_s;
                else
                    r_sec <= 59;
                end if;
            elsif tick_1hz = '1' then
                if r_sec = 59 then
                    r_sec <= 0;
                    if r_min = 59 then
                        r_min <= 0;
                        if r_hour = 23 then
                            r_hour <= 0;
                        else
                            r_hour <= r_hour + 1;
                        end if;
                    else
                        r_min <= r_min + 1;
                    end if;
                else
                    r_sec <= r_sec + 1;
                end if;
            end if;
        end if;
    end process p_gmt_clock;
    gmt_hour <= r_hour;
    gmt_min  <= r_min;
    gmt_sec  <= r_sec;
end architecture behavioral;
