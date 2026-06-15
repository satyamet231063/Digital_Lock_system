-- ============================================================
-- File    : digital_lock_tb.vhd
-- Author  : Satyam Dubey
-- Desc    : Self-checking testbench (8 scenarios)
-- ============================================================
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity digital_lock_tb is
end digital_lock_tb;

architecture Behavioral of digital_lock_tb is
    component digital_lock
        Generic(CORRECT_PASSWORD:STD_LOGIC_VECTOR(3 downto 0); MAX_ATTEMPTS:integer);
        Port(clk,reset,enter_btn:in STD_LOGIC;
             password:in STD_LOGIC_VECTOR(3 downto 0);
             unlock,alarm,locked_out:out STD_LOGIC;
             attempt_led:out STD_LOGIC_VECTOR(2 downto 0);
             seg_display:out STD_LOGIC_VECTOR(6 downto 0));
    end component;

    constant CLK_P : time := 10 ns;
    signal clk,reset,enter_btn : STD_LOGIC := '0';
    signal password    : STD_LOGIC_VECTOR(3 downto 0) := "0000";
    signal unlock,alarm,locked_out : STD_LOGIC;
    signal attempt_led : STD_LOGIC_VECTOR(2 downto 0);
    signal seg_display : STD_LOGIC_VECTOR(6 downto 0);

    procedure press(signal btn : out STD_LOGIC) is
    begin
        btn <= '1'; wait for CLK_P*3;
        btn <= '0'; wait for CLK_P*5;
    end procedure;
begin
    UUT: digital_lock generic map("1010", 3)
        port map(clk,reset,enter_btn,password,unlock,alarm,locked_out,attempt_led,seg_display);
    clk <= not clk after CLK_P/2;

    process
    begin
        -- T1: Reset
        reset<='1'; wait for CLK_P*5; reset<='0'; wait for CLK_P*3;
        assert unlock='0' and alarm='0' and locked_out='0' report "FAIL T1" severity ERROR;
        report "PASS T1: Reset OK";

        -- T2: Wrong PW #1
        password<="0001"; wait for CLK_P; press(enter_btn); wait for CLK_P*3;
        assert unlock='0' and alarm='0' report "FAIL T2" severity ERROR;
        report "PASS T2: Wrong PW #1";

        -- T3: Wrong PW #2
        password<="0110"; wait for CLK_P; press(enter_btn); wait for CLK_P*3;
        assert unlock='0' report "FAIL T3" severity ERROR;
        report "PASS T3: Wrong PW #2";

        -- T4: Wrong PW #3 => ALARM + LOCKOUT
        password<="1111"; wait for CLK_P; press(enter_btn); wait for CLK_P*5;
        assert alarm='1' report "FAIL T4 alarm" severity ERROR;
        assert locked_out='1' report "FAIL T4 lockout" severity ERROR;
        report "PASS T4: Alarm + Lockout";

        -- T5: Reset clears lockout
        reset<='1'; wait for CLK_P*5; reset<='0'; wait for CLK_P*3;
        assert alarm='0' and locked_out='0' report "FAIL T5" severity ERROR;
        report "PASS T5: Lockout cleared";

        -- T6: Correct PW => UNLOCK
        password<="1010"; wait for CLK_P; press(enter_btn); wait for CLK_P*5;
        assert unlock='1' and alarm='0' report "FAIL T6" severity ERROR;
        report "PASS T6: UNLOCKED!";

        -- T7: Re-lock
        press(enter_btn); wait for CLK_P*5;
        assert unlock='0' report "FAIL T7" severity ERROR;
        report "PASS T7: Re-locked";

        -- T8: Unlock again
        password<="1010"; wait for CLK_P; press(enter_btn); wait for CLK_P*5;
        assert unlock='1' report "FAIL T8" severity ERROR;
        report "PASS T8: Re-unlocked";

        report "=== ALL 8 TESTS PASSED ===";
        wait;
    end process;
end Behavioral;
