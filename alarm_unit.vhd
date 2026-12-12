library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.clock_pkg.all;
entity alarm_unit is
    port (
        clk          : in  std_logic;
        rst          : in  std_logic;
        teh_hour     : in  hour24_t;
        teh_min      : in  min_sec_t;
        teh_sec      : in  min_sec_t;
        alarm_en     : in  std_logic;
        alarm_set_en : in  std_logic;
        alarm_set_h  : in  std_logic_vector(4 downto 0);
        alarm_set_m  : in  std_logic_vector(5 downto 0);
        alarm_ack    : in  std_logic;
        alarm_ring   : out std_logic
    );
end entity alarm_unit;
architecture behavioral of alarm_unit is
    signal r_alarm_h : hour24_t  := 0;
    signal r_alarm_m : min_sec_t := 0;
    signal r_ring    : std_logic := '0';
    signal r_fired   : std_logic := '0';
begin
    p_alarm : process(clk, rst)
        variable v_h : integer range 0 to 31;
        variable v_m : integer range 0 to 63;
    begin
        if rst = '1' then
            r_alarm_h <= 0;
            r_alarm_m <= 0;
            r_ring    <= '0';
            r_fired   <= '0';
        elsif rising_edge(clk) then
            if (teh_hour /= r_alarm_h) or (teh_min /= r_alarm_m) or (teh_sec /= 0) then
                r_fired <= '0';
            end if;
            if alarm_set_en = '1' then
                v_h := to_integer(unsigned(alarm_set_h));
                v_m := to_integer(unsigned(alarm_set_m));

                if v_h <= 23 then
                    r_alarm_h <= v_h;
                else
                    r_alarm_h <= 23;
                end if;

                if v_m <= 59 then
                    r_alarm_m <= v_m;
                else
                    r_alarm_m <= 59;
                end if;
                r_ring  <= '0';
                r_fired <= '0';
            elsif alarm_en = '0' then
                r_ring  <= '0';
                r_fired <= '0';
            elsif alarm_ack = '1' then
                r_ring <= '0';
            elsif (teh_hour = r_alarm_h) and (teh_min = r_alarm_m) and
                  (teh_sec = 0) and (r_fired = '0') then
                r_ring  <= '1';
                r_fired <= '1';
            end if;
        end if;
    end process p_alarm;
    alarm_ring <= r_ring;
end architecture behavioral;
