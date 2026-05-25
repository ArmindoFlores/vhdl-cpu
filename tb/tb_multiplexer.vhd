library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library vunit_lib;
context vunit_lib.vunit_context; 

library lib;

entity tb_multiplexer is
    generic (runner_cfg : string);
end entity tb_multiplexer;

architecture sim of tb_multiplexer is
    signal input1   : std_logic_vector(7 downto 0) := (others => '0');
    signal input2   : std_logic_vector(7 downto 0) := (others => '1');
    signal input3   : std_logic_vector(7 downto 0) := "10101010";
    signal input4   : std_logic_vector(7 downto 0) := "01010101";
    signal data_out : std_logic_vector(7 downto 0) := (others => '0');
    signal selector : std_logic_vector(1 downto 0) := (others => '0');

    constant CLK_PERIOD : time := 10 ns;

begin

    DUT: entity lib.multiplexer generic map (INPUT_WIDTH => 8, N_INPUTS => 4) port map (
        inputs(7 downto 0)   => input1,
        inputs(15 downto 8)  => input2,
        inputs(23 downto 16) => input3,
        inputs(31 downto 24) => input4,
        selector => selector,
        result => data_out
    );

    main: process
    begin
        test_runner_setup(runner, runner_cfg);

        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(data_out)), 0, "Multiplexer should output input1 (=0)");

        selector <= "01";
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(data_out)), 255, "Multiplexer should output input2 (=255)");

        selector <= "10";
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(data_out)), 170, "Multiplexer should output input3 (=170)");

        selector <= "11";
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(data_out)), 85, "Multiplexer should output input4 (=85)"); 

        wait for CLK_PERIOD * 1;

        test_runner_cleanup(runner);
    end process;

end architecture sim;
