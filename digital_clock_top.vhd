library ieee;
use ieee.std_logic_1164.all;
use work.clock_pkg.all;
entity digital_clock_top is
    port (
        clk            : in  std_logic;
        rst            : in  std_logic;
        tick_1hz       : in  std_logic;
        set_time_en    : in  std_logic;
        set_hour       : in  std_logic_vector(4 downto 0);
        set_min        : in  std_logic_vector(5 downto 0);
        set_sec        : in  std_logic_vector(5 downto 0);
        city_sel       : in  std_logic;
        fmt_12h        : in  std_logic;
        view_sel       : in  std_logic;
        timer_mode     : in  std_logic;
        timer_start    : in  std_logic;
        timer_pause    : in  std_logic;
        timer_clr      : in  std_logic;
        timer_load_en  : in  std_logic;
        timer_init_h   : in  std_logic_vector(6 downto 0);
        timer_init_m   : in  std_logic_vector(5 downto 0);
        timer_init_s   : in  std_logic_vector(5 downto 0);
        alarm_en       : in  std_logic;
        alarm_set_en   : in  std_logic;
        alarm_set_h    : in  std_logic_vector(4 downto 0);
        alarm_set_m    : in  std_logic_vector(5 downto 0);
        alarm_ack      : in  std_logic;
        seg_h1         : out std_logic_vector(6 downto 0);
        seg_h0         : out std_logic_vector(6 downto 0);
        seg_m1         : out std_logic_vector(6 downto 0);
        seg_m0         : out std_logic_vector(6 downto 0);
        seg_s1         : out std_logic_vector(6 downto 0);
        seg_s0         : out std_logic_vector(6 downto 0);
        is_pm          : out std_logic;
        countdown_done : out std_logic;
        alarm_ring     : out std_logic
    );
end entity digital_clock_top;
architecture structural of digital_clock_top is
    signal s_gmt_h, s_teh_h       : hour24_t;
    signal s_gmt_m, s_teh_m       : min_sec_t;
    signal s_gmt_s, s_teh_s       : min_sec_t;
    signal s_clk_disp_h           : hour99_t;
    signal s_clk_disp_m           : min_sec_t;
    signal s_clk_disp_s           : min_sec_t;
    signal s_clk_is_pm            : std_logic;
    signal s_tmr_h                : hour99_t;
    signal s_tmr_m                : min_sec_t;
    signal s_tmr_s                : min_sec_t;
begin
    u_time_counter : entity work.time_counter
        port map (
            clk         => clk,
            rst         => rst,
            tick_1hz    => tick_1hz,
            set_time_en => set_time_en,
            set_hour    => set_hour,
            set_min     => set_min,
            set_sec     => set_sec,
            gmt_hour    => s_gmt_h,
            gmt_min     => s_gmt_m,
            gmt_sec     => s_gmt_s
        );
    u_tz_format : entity work.timezone_format
        port map (
            gmt_hour  => s_gmt_h,
            gmt_min   => s_gmt_m,
            gmt_sec   => s_gmt_s,
            city_sel  => city_sel,
            fmt_12h   => fmt_12h,
            teh_hour  => s_teh_h,
            teh_min   => s_teh_m,
            teh_sec   => s_teh_s,
            disp_hour => s_clk_disp_h,
            disp_min  => s_clk_disp_m,
            disp_sec  => s_clk_disp_s,
            clk_is_pm => s_clk_is_pm
        );
    u_timer : entity work.timer_unit
        port map (
            clk            => clk,
            rst            => rst,
            tick_1hz       => tick_1hz,
            timer_mode     => timer_mode,
            timer_start    => timer_start,
            timer_pause    => timer_pause,
            timer_clr      => timer_clr,
            timer_load_en  => timer_load_en,
            timer_init_h   => timer_init_h,
            timer_init_m   => timer_init_m,
            timer_init_s   => timer_init_s,
            timer_hour     => s_tmr_h,
            timer_min      => s_tmr_m,
            timer_sec      => s_tmr_s,
            countdown_done => countdown_done
        );
    u_alarm : entity work.alarm_unit
        port map (
            clk          => clk,
            rst          => rst,
            teh_hour     => s_teh_h,
            teh_min      => s_teh_m,
            teh_sec      => s_teh_s,
            alarm_en     => alarm_en,
            alarm_set_en => alarm_set_en,
            alarm_set_h  => alarm_set_h,
            alarm_set_m  => alarm_set_m,
            alarm_ack    => alarm_ack,
            alarm_ring   => alarm_ring
        );
    u_display : entity work.display_mux
        port map (
            view_sel   => view_sel,
            clk_hour   => s_clk_disp_h,
            clk_min    => s_clk_disp_m,
            clk_sec    => s_clk_disp_s,
            clk_is_pm  => s_clk_is_pm,
            timer_hour => s_tmr_h,
            timer_min  => s_tmr_m,
            timer_sec  => s_tmr_s,
            seg_h1     => seg_h1,
            seg_h0     => seg_h0,
            seg_m1     => seg_m1,
            seg_m0     => seg_m0,
            seg_s1     => seg_s1,
            seg_s0     => seg_s0,
            is_pm      => is_pm
        );
end architecture structural;
