library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library vunit_lib;
context vunit_lib.vunit_context; 

library lib;

entity tb_register is
    generic (runner_cfg : string);
end entity tb_register;

architecture sim of tb_register is
    signal clk      : std_logic := '0';
    signal latch    : std_logic := '0';
    signal reset    : std_logic := '0';
    signal enable   : std_logic := '0';
    signal data_in  : std_logic_vector(7 downto 0) := (others => '0');
    signal data_out : std_logic_vector(7 downto 0) := (others => '0');

    constant CLK_PERIOD : time := 10 ns;

begin

    DUT: entity lib.register_n generic map (N => 8) port map (
        clk => clk,
        latch => latch,
        reset => reset,
        enable => enable,
        data_in => data_in,
        data_out => data_out
    );

    clk <= not clk after CLK_PERIOD / 2;

    main: process
    begin
        test_runner_setup(runner, runner_cfg);

        enable <= '1';
        reset <= '1';
        wait for CLK_PERIOD * 1;
        
        reset <= '0';
        wait for CLK_PERIOD * 10;

        latch <= '1';
        data_in <= "00001101";
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(data_out)), 13, "Register should hold the value '13'");

        latch <= '0';
        data_in <= "10101010";
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(data_out)), 13, "Register should hold the value when latch is low");

        latch <= '1';
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(data_out)), 170, "Register should hold the value '170'");

        enable <= '0';
        data_in <= "00000001";
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(data_out)), 170, "Register should hold the value when enable is low");

        enable <= '1';
        reset <= '1';
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(data_out)), 0, "Register should should reset when reset is high");


        test_runner_cleanup(runner);
    end process;

end architecture sim;
