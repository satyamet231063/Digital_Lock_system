-- ============================================================
-- Project : Smart Digital Lock System
-- File    : digital_lock.vhd
-- Author  : Satyam Dubey | Nexys A7 FPGA | Vivado 2023.x
-- Desc    : 5-state Moore FSM password lock with alarm/lockout
--           and 7-segment status display
-- ============================================================
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity digital_lock is
    Generic (
        CORRECT_PASSWORD : STD_LOGIC_VECTOR(3 downto 0) := "1010";
        MAX_ATTEMPTS     : integer := 3
    );
    Port (
        clk         : in  STD_LOGIC;
        reset       : in  STD_LOGIC;
        enter_btn   : in  STD_LOGIC;
        password    : in  STD_LOGIC_VECTOR(3 downto 0);
        unlock      : out STD_LOGIC;
        alarm       : out STD_LOGIC;
        locked_out  : out STD_LOGIC;
        attempt_led : out STD_LOGIC_VECTOR(2 downto 0);
        seg_display : out STD_LOGIC_VECTOR(6 downto 0)
    );
end digital_lock;

architecture Behavioral of digital_lock is
    type lock_state_t is (LOCKED, CHECKING, UNLOCKED, ALARM_STATE, LOCKOUT);
    signal state, next_state : lock_state_t := LOCKED;
    signal wrong_attempts    : integer range 0 to MAX_ATTEMPTS := 0;
    signal enter_prev        : STD_LOGIC := '0';
    signal enter_pulse       : STD_LOGIC := '0';
    -- 7-seg patterns active-low (gfedcba)
    constant SEG_L  : STD_LOGIC_VECTOR(6 downto 0) := "1000111"; -- L
    constant SEG_U  : STD_LOGIC_VECTOR(6 downto 0) := "1000001"; -- U
    constant SEG_E  : STD_LOGIC_VECTOR(6 downto 0) := "0000110"; -- E
    constant SEG_A  : STD_LOGIC_VECTOR(6 downto 0) := "0001000"; -- A
    constant SEG_OFF: STD_LOGIC_VECTOR(6 downto 0) := "1111111";
begin
    -- Rising-edge detector for enter button
    edge_detect: process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                enter_prev <= '0'; enter_pulse <= '0';
            else
                enter_prev  <= enter_btn;
                enter_pulse <= enter_btn and (not enter_prev);
            end if;
        end if;
    end process;

    -- FSM Sequential
    fsm_seq: process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                state <= LOCKED; wrong_attempts <= 0;
            else
                state <= next_state;
                if state = CHECKING then
                    if password /= CORRECT_PASSWORD then
                        if wrong_attempts < MAX_ATTEMPTS then
                            wrong_attempts <= wrong_attempts + 1;
                        end if;
                    else
                        wrong_attempts <= 0;
                    end if;
                end if;
            end if;
        end if;
    end process;

    -- FSM Combinational Next-State
    fsm_comb: process(state, enter_pulse, password, wrong_attempts)
    begin
        next_state <= state;
        case state is
            when LOCKED =>
                if enter_pulse = '1' then next_state <= CHECKING; end if;
            when CHECKING =>
                if password = CORRECT_PASSWORD then
                    next_state <= UNLOCKED;
                elsif (wrong_attempts + 1) >= MAX_ATTEMPTS then
                    next_state <= ALARM_STATE;
                else
                    next_state <= LOCKED;
                end if;
            when UNLOCKED =>
                if enter_pulse = '1' then next_state <= LOCKED; end if;
            when ALARM_STATE => next_state <= LOCKOUT;
            when LOCKOUT     => null; -- only reset escapes
            when others      => next_state <= LOCKED;
        end case;
    end process;

    -- Output Logic
    output_logic: process(state, wrong_attempts)
    begin
        unlock <= '0'; alarm <= '0'; locked_out <= '0';
        seg_display <= SEG_L;
        attempt_led <= std_logic_vector(to_unsigned(MAX_ATTEMPTS - wrong_attempts, 3));
        case state is
            when UNLOCKED    =>
                unlock <= '1'; seg_display <= SEG_U; attempt_led <= "111";
            when ALARM_STATE =>
                alarm  <= '1'; seg_display <= SEG_A; attempt_led <= "000";
            when LOCKOUT     =>
                alarm <= '1'; locked_out <= '1'; seg_display <= SEG_E; attempt_led <= "000";
            when others => seg_display <= SEG_L;
        end case;
    end process;
end Behavioral;
