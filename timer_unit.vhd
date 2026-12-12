library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.clock_pkg.all;
entity timer_unit is
    port (
        clk            : in  std_logic;
        rst            : in  std_logic;
        tick_1hz       : in  std_logic;
        timer_mode     : in  std_logic;
        timer_start    : in  std_logic;
        timer_pause    : in  std_logic;
        timer_clr      : in  std_logic;
        timer_load_en  : in  std_logic;
        timer_init_h   : in  std_logic_vector(6 downto 0);
        timer_init_m   : in  std_logic_vector(5 downto 0);
        timer_init_s   : in  std_logic_vector(5 downto 0);
        timer_hour     : out hour99_t;
        timer_min      : out min_sec_t;
        timer_sec      : out min_sec_t;
        countdown_done : out std_logic
    );
end entity timer_unit;
architecture behavioral of timer_unit is
    signal sw_h   : hour99_t  := 0;
    signal sw_m   : min_sec_t := 0;
    signal sw_s   : min_sec_t := 0;
    signal sw_run : std_logic := '0';
    signal cd_h    : hour99_t  := 0;
    signal cd_m    : min_sec_t := 0;
    signal cd_s    : min_sec_t := 0;
    signal cd_run  : std_logic := '0';
    signal cd_done : std_logic := '0';
begin
    p_timer_seq : process(clk, rst)
        variable v_ld_h : integer range 0 to 127;
        variable v_ld_m : integer range 0 to 63;
        variable v_ld_s : integer range 0 to 63;
    begin
        if rst = '1' then
            sw_h    <= 0;
            sw_m    <= 0;
            sw_s    <= 0;
            sw_run  <= '0';
            cd_h    <= 0;
            cd_m    <= 0;
            cd_s    <= 0;
            cd_run  <= '0';
            cd_done <= '0';
        elsif rising_edge(clk) then
            if tick_1hz = '1' then
                if sw_run = '1' then
                    if sw_s = 59 then
                        sw_s <= 0;
                        if sw_m = 59 then
                            sw_m <= 0;
                            if sw_h = 99 then
                                sw_h <= 0;
                            else
                                sw_h <= sw_h + 1;
                            end if;
                        else
                            sw_m <= sw_m + 1;
                        end if;
                    else
                        sw_s <= sw_s + 1;
                    end if;
                end if;
                if cd_run = '1' then
                    if cd_h = 0 and cd_m = 0 and cd_s = 0 then
                        cd_run  <= '0';
                        cd_done <= '1';
                    else
                        if cd_s > 0 then
                            cd_s <= cd_s - 1;
                        elsif cd_m > 0 then
                            cd_s <= 59;
                            cd_m <= cd_m - 1;
                        else
                            cd_s <= 59;
                            cd_m <= 59;
                            cd_h <= cd_h - 1;
                        end if;
                        if cd_h = 0 and cd_m = 0 and cd_s = 1 then
                            cd_run  <= '0';
                            cd_done <= '1';
                        end if;
                    end if;
                end if;
            end if;
            if timer_load_en = '1' then
                v_ld_h := to_integer(unsigned(timer_init_h));
                v_ld_m := to_integer(unsigned(timer_init_m));
                v_ld_s := to_integer(unsigned(timer_init_s));
                if v_ld_h <= 99 then
                    cd_h <= v_ld_h;
                else
                    cd_h <= 99;
                end if;
                if v_ld_m <= 59 then
                    cd_m <= v_ld_m;
                else
                    cd_m <= 59;
                end if;
                if v_ld_s <= 59 then
                    cd_s <= v_ld_s;
                else
                    cd_s <= 59;
                end if;

                cd_run  <= '0';
                cd_done <= '0';
            end if;
            case timer_mode is
                when '0' =>
                    if timer_clr = '1' then
                        sw_h   <= 0;
                        sw_m   <= 0;
                        sw_s   <= 0;
                        sw_run <= '0';
                    elsif timer_pause = '1' then
                        sw_run <= '0';
                    elsif timer_start = '1' then
                        sw_run <= '1';
                    end if;

                when '1' =>
                    if timer_clr = '1' then
                        cd_h    <= 0;
                        cd_m    <= 0;
                        cd_s    <= 0;
                        cd_run  <= '0';
                        cd_done <= '0';
                    elsif timer_pause = '1' then
                        cd_run <= '0';
                    elsif timer_start = '1' and timer_load_en = '0' then
                        if cd_h /= 0 or cd_m /= 0 or cd_s /= 0 then
                            cd_run  <= '1';
                            cd_done <= '0';
                        end if;
                    end if;

                when others =>
                    null;
            end case;
        end if;
    end process p_timer_seq;
    p_timer_mux : process(timer_mode, sw_h, sw_m, sw_s, cd_h, cd_m, cd_s)
    begin
        case timer_mode is
            when '0' =>
                timer_hour <= sw_h;
                timer_min  <= sw_m;
                timer_sec  <= sw_s;
            when others =>
                timer_hour <= cd_h;
                timer_min  <= cd_m;
                timer_sec  <= cd_s;
        end case;
    end process p_timer_mux;

    countdown_done <= cd_done;

end architecture behavioral;
