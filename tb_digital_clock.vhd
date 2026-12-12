library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.clock_pkg.all;
entity tb_digital_clock is
end entity tb_digital_clock;
architecture sim of tb_digital_clock is
    constant CLK_PERIOD : time := 20 ns;
    signal clk            : std_logic := '0';
    signal rst            : std_logic := '0';
    signal tick_1hz       : std_logic := '0';
    signal set_time_en    : std_logic := '0';
    signal set_hour       : std_logic_vector(4 downto 0) := (others => '0');
    signal set_min        : std_logic_vector(5 downto 0) := (others => '0');
    signal set_sec        : std_logic_vector(5 downto 0) := (others => '0');
    signal city_sel       : std_logic := '0';
    signal fmt_12h        : std_logic := '0';
    signal view_sel       : std_logic := '0';
    signal timer_mode     : std_logic := '0';
    signal timer_start    : std_logic := '0';
    signal timer_pause    : std_logic := '0';
    signal timer_clr      : std_logic := '0';
    signal timer_load_en  : std_logic := '0';
    signal timer_init_h   : std_logic_vector(6 downto 0) := (others => '0');
    signal timer_init_m   : std_logic_vector(5 downto 0) := (others => '0');
    signal timer_init_s   : std_logic_vector(5 downto 0) := (others => '0');
    signal alarm_en       : std_logic := '0';
    signal alarm_set_en   : std_logic := '0';
    signal alarm_set_h    : std_logic_vector(4 downto 0) := (others => '0');
    signal alarm_set_m    : std_logic_vector(5 downto 0) := (others => '0');
    signal alarm_ack      : std_logic := '0';
    signal seg_h1         : std_logic_vector(6 downto 0);
    signal seg_h0         : std_logic_vector(6 downto 0);
    signal seg_m1         : std_logic_vector(6 downto 0);
    signal seg_m0         : std_logic_vector(6 downto 0);
    signal seg_s1         : std_logic_vector(6 downto 0);
    signal seg_s0         : std_logic_vector(6 downto 0);
    signal is_pm          : std_logic;
    signal countdown_done : std_logic;
    signal alarm_ring     : std_logic;
    signal sim_done       : boolean := false;
    signal test_id        : integer := 0;
    signal disp_text      : string(1 to 8) := "00:00:00";
    function seg7_to_char(s : std_logic_vector(6 downto 0)) return character is
    begin
        case s is
            when SEG_0  => return '0';
            when SEG_1  => return '1';
            when SEG_2  => return '2';
            when SEG_3  => return '3';
            when SEG_4  => return '4';
            when SEG_5  => return '5';
            when SEG_6  => return '6';
            when SEG_7  => return '7';
            when SEG_8  => return '8';
            when SEG_9  => return '9';
            when others => return '?';
        end case;
    end function seg7_to_char;
begin
    p_clk : process
    begin
        while not sim_done loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process p_clk;
    disp_text <= seg7_to_char(seg_h1) & seg7_to_char(seg_h0) & ':' &
                 seg7_to_char(seg_m1) & seg7_to_char(seg_m0) & ':' &
                 seg7_to_char(seg_s1) & seg7_to_char(seg_s0);
    dut : entity work.digital_clock_top
        port map (
            clk            => clk,
            rst            => rst,
            tick_1hz       => tick_1hz,
            set_time_en    => set_time_en,
            set_hour       => set_hour,
            set_min        => set_min,
            set_sec        => set_sec,
            city_sel       => city_sel,
            fmt_12h        => fmt_12h,
            view_sel       => view_sel,
            timer_mode     => timer_mode,
            timer_start    => timer_start,
            timer_pause    => timer_pause,
            timer_clr      => timer_clr,
            timer_load_en  => timer_load_en,
            timer_init_h   => timer_init_h,
            timer_init_m   => timer_init_m,
            timer_init_s   => timer_init_s,
            alarm_en       => alarm_en,
            alarm_set_en   => alarm_set_en,
            alarm_set_h    => alarm_set_h,
            alarm_set_m    => alarm_set_m,
            alarm_ack      => alarm_ack,
            seg_h1         => seg_h1,
            seg_h0         => seg_h0,
            seg_m1         => seg_m1,
            seg_m0         => seg_m0,
            seg_s1         => seg_s1,
            seg_s0         => seg_s0,
            is_pm          => is_pm,
            countdown_done => countdown_done,
            alarm_ring     => alarm_ring
        );
    p_stim : process
        procedure do_ticks(n : in natural) is
        begin
            for i in 1 to n loop
                wait until falling_edge(clk);
                tick_1hz <= '1';
                wait until falling_edge(clk);
                tick_1hz <= '0';
                wait for 2 ns;
            end loop;
        end procedure do_ticks;
        procedure load_gmt(h : in natural; m : in natural; s : in natural) is
        begin
            wait until falling_edge(clk);
            set_hour    <= std_logic_vector(to_unsigned(h, 5));
            set_min     <= std_logic_vector(to_unsigned(m, 6));
            set_sec     <= std_logic_vector(to_unsigned(s, 6));
            set_time_en <= '1';
            wait until falling_edge(clk);
            set_time_en <= '0';
            wait for 2 ns;
        end procedure load_gmt;
        procedure load_countdown(h : in natural; m : in natural; s : in natural) is
        begin
            wait until falling_edge(clk);
            timer_init_h  <= std_logic_vector(to_unsigned(h, 7));
            timer_init_m  <= std_logic_vector(to_unsigned(m, 6));
            timer_init_s  <= std_logic_vector(to_unsigned(s, 6));
            timer_load_en <= '1';
            wait until falling_edge(clk);
            timer_load_en <= '0';
            wait for 2 ns;
        end procedure load_countdown;
        procedure set_alarm(h : in natural; m : in natural) is
        begin
            wait until falling_edge(clk);
            alarm_set_h  <= std_logic_vector(to_unsigned(h, 5));
            alarm_set_m  <= std_logic_vector(to_unsigned(m, 6));
            alarm_set_en <= '1';
            wait until falling_edge(clk);
            alarm_set_en <= '0';
            wait for 2 ns;
        end procedure set_alarm;
        procedure check_display(
            expected_str : in string(1 to 8);
            expected_pm  : in std_logic;
            msg          : in string
        ) is
        begin
            wait for 1 ns;
            assert disp_text = expected_str
                report "[FAIL] " & msg & " | Expected display=" & expected_str &
                       ", Got=" & disp_text
                severity error;
            assert is_pm = expected_pm
                report "[FAIL] " & msg & " | PM mismatch"
                severity error;
        end procedure check_display;

    begin
        report "========== Digital Clock Simulation Started ==========" severity note;
        test_id <= 1;
        rst <= '1';
        wait for 30 ns;
        rst <= '0';
        wait until falling_edge(clk);
        city_sel <= '0'; fmt_12h <= '0'; view_sel <= '0';
        check_display("00:00:00", '0', "T1.1 Reset GMT 24h");
        assert alarm_ring = '0' and countdown_done = '0'
            report "[FAIL] T1.1 Flags not zero after reset" severity error;
        city_sel <= '1';
        wait for 5 ns;
        check_display("03:30:00", '0', "T1.2 Reset Tehran 24h (+03:30)");
        test_id <= 2;
        city_sel <= '0'; fmt_12h <= '0'; view_sel <= '0';
        load_gmt(23, 59, 58);
        check_display("23:59:58", '0', "T2.1 Load GMT 23:59:58");
        do_ticks(1);
        check_display("23:59:59", '0', "T2.2 GMT 23:59:59");
        do_ticks(1);
        check_display("00:00:00", '0', "T2.3 GMT Midnight Rollover 00:00:00");
        do_ticks(1);
        check_display("00:00:01", '0', "T2.4 GMT 00:00:01");
        load_gmt(20, 29, 59);
        city_sel <= '1';
        wait for 5 ns;
        check_display("23:59:59", '0', "T2.5 Tehran 23:59:59 (GMT 20:29:59)");
        do_ticks(1);
        check_display("00:00:00", '0', "T2.6 Tehran Midnight Rollover (GMT 20:30:00)");
        test_id <= 3;
        view_sel <= '0';
        load_gmt(0, 15, 30);
        city_sel <= '0'; fmt_12h <= '1'; wait for 5 ns;
        check_display("12:15:30", '0', "T3.1 GMT Midnight 12h AM");
        city_sel <= '1'; fmt_12h <= '1'; wait for 5 ns;
        check_display("03:45:30", '0', "T3.2 Tehran 12h AM");
        load_gmt(8, 45, 0);
        city_sel <= '0'; fmt_12h <= '1'; wait for 5 ns;
        check_display("08:45:00", '0', "T3.3 GMT 08:45 AM");

        city_sel <= '1'; fmt_12h <= '1'; wait for 5 ns;
        check_display("12:15:00", '1', "T3.4 Tehran 12:15 PM (Noon 12h)");

        city_sel <= '1'; fmt_12h <= '0'; wait for 5 ns;
        check_display("12:15:00", '0', "T3.5 Tehran 12:15 in 24h (is_pm=0)");
        load_gmt(15, 20, 45);
        city_sel <= '0'; fmt_12h <= '1'; wait for 5 ns;
        check_display("03:20:45", '1', "T3.6 GMT 03:20:45 PM");

        city_sel <= '1'; fmt_12h <= '1'; wait for 5 ns;
        check_display("06:50:45", '1', "T3.7 Tehran 06:50:45 PM");
        test_id <= 4;
        load_gmt(10, 0, 0);
        city_sel   <= '0';
        fmt_12h    <= '0';
        view_sel   <= '1';
        timer_mode <= '0';
        wait until falling_edge(clk);
        timer_clr <= '1';
        wait until falling_edge(clk);
        timer_clr <= '0';
        check_display("00:00:00", '0', "T4.1 Stopwatch cleared");
        wait until falling_edge(clk);
        timer_start <= '1';
        wait until falling_edge(clk);
        timer_start <= '0';
        do_ticks(3);
        check_display("00:00:03", '0', "T4.2 Stopwatch counted to 00:00:03");
        wait until falling_edge(clk);
        timer_pause <= '1';
        wait until falling_edge(clk);
        timer_pause <= '0';
        do_ticks(2);
        check_display("00:00:03", '0', "T4.3 Stopwatch paused at 00:00:03");
        wait until falling_edge(clk);
        timer_start <= '1';
        wait until falling_edge(clk);
        timer_start <= '0';
        view_sel <= '0';
        do_ticks(3);
        check_display("10:00:08", '0', "T4.4 Clock kept running during Timer use");
        view_sel <= '1';
        wait for 5 ns;
        check_display("00:00:06", '0', "T4.5 Stopwatch ran in background to 00:00:06");
        do_ticks(54);
        check_display("00:01:00", '0', "T4.6 Stopwatch minute rollover 00:01:00");
        do_ticks(1);
        check_display("00:01:01", '0', "T4.7 Stopwatch 00:01:01");
        wait until falling_edge(clk);
        timer_pause <= '1';
        wait until falling_edge(clk);
        timer_pause <= '0';
        test_id <= 5;
        view_sel   <= '1';
        timer_mode <= '1';
        load_countdown(0, 0, 5);
        check_display("00:00:05", '0', "T5.1 Countdown loaded 00:00:05");
        assert countdown_done = '0' report "[FAIL] T5.1 countdown_done should be 0" severity error;
        wait until falling_edge(clk);
        timer_start <= '1';
        wait until falling_edge(clk);
        timer_start <= '0';
        do_ticks(2);
        check_display("00:00:03", '0', "T5.2 Countdown at 00:00:03");
        wait until falling_edge(clk);
        timer_pause <= '1';
        wait until falling_edge(clk);
        timer_pause <= '0';
        do_ticks(2);
        check_display("00:00:03", '0', "T5.3 Countdown paused at 00:00:03");
        wait until falling_edge(clk);
        timer_start <= '1';
        wait until falling_edge(clk);
        timer_start <= '0';
        do_ticks(2);
        check_display("00:00:01", '0', "T5.4 Countdown at 00:00:01");
        assert countdown_done = '0' report "[FAIL] T5.4 premature countdown_done" severity error;
        do_ticks(1);
        check_display("00:00:00", '0', "T5.5 Countdown reached 00:00:00");
        assert countdown_done = '1' report "[FAIL] T5.5 countdown_done not asserted" severity error;
        do_ticks(2);
        check_display("00:00:00", '0', "T5.6 Countdown stays at 00:00:00");
        load_countdown(0, 1, 1);
        assert countdown_done = '0' report "[FAIL] T5.7 countdown_done not cleared on load" severity error;
        wait until falling_edge(clk);
        timer_start <= '1';
        wait until falling_edge(clk);
        timer_start <= '0';
        do_ticks(2);
        check_display("00:00:59", '0', "T5.7 Countdown minute borrow 00:00:59");
        wait until falling_edge(clk);
        timer_pause <= '1';
        wait until falling_edge(clk);
        timer_pause <= '0';
        test_id <= 6;
        load_gmt(3, 59, 58);
        set_alarm(7, 30);
        alarm_en <= '1';
        city_sel <= '0';
        view_sel <= '1';
        wait for 5 ns;
        do_ticks(1);
        assert alarm_ring = '0' report "[FAIL] T6.1 Alarm rang early at 07:29:59" severity error;
        do_ticks(1);
        wait until falling_edge(clk);
        assert alarm_ring = '1' report "[FAIL] T6.2 Alarm did not ring at Tehran 07:30:00" severity error;
        view_sel <= '0';
        city_sel <= '1';
        fmt_12h  <= '0';
        do_ticks(2);
        check_display("07:30:02", '0', "T6.3 Tehran 07:30:02 while ringing");
        assert alarm_ring = '1' report "[FAIL] T6.3 Alarm should stay ringing before ack" severity error;
        wait until falling_edge(clk);
        alarm_ack <= '1';
        wait until falling_edge(clk);
        alarm_ack <= '0';
        wait for 2 ns;
        assert alarm_ring = '0' report "[FAIL] T6.4 Alarm did not silence on ack" severity error;
        do_ticks(2);
        assert alarm_ring = '0' report "[FAIL] T6.5 Alarm re-triggered after ack" severity error;
        test_id <= 7;
        load_gmt(6, 29, 59);
        set_alarm(10, 0);
        alarm_en <= '1';
        do_ticks(1);
        wait until falling_edge(clk);
        assert alarm_ring = '1' report "[FAIL] T7.1 Alarm did not ring at 10:00:00" severity error;
        wait until falling_edge(clk);
        alarm_en <= '0';
        wait until falling_edge(clk);
        assert alarm_ring = '0' report "[FAIL] T7.2 Alarm did not silence when disabled" severity error;
        load_gmt(6, 29, 59);
        do_ticks(1);
        wait until falling_edge(clk);
        assert alarm_ring = '0' report "[FAIL] T7.3 Disabled alarm rang unexpectedly" severity error;
        test_id <= 8;
        alarm_en <= '1';
        load_gmt(6, 29, 59);
        do_ticks(1);
        wait until falling_edge(clk);
        assert alarm_ring = '1' report "[FAIL] T8.1 Setup alarm ring failed" severity error;
        rst <= '1';
        wait for 30 ns;
        rst <= '0';
        wait until falling_edge(clk);
        city_sel <= '0'; fmt_12h <= '0'; view_sel <= '0';
        check_display("00:00:00", '0', "T8.2 Clock reset to 00:00:00 GMT");
        assert alarm_ring = '0' and countdown_done = '0'
            report "[FAIL] T8.3 Flags not cleared by mid-operation reset" severity error;

        report "========== ALL 8 TEST SUITES PASSED SUCCESSFULLY ==========" severity note;
        sim_done <= true;
        wait;
    end process p_stim;
end architecture sim;
