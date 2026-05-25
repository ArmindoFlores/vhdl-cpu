library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library vunit_lib;
context vunit_lib.vunit_context; 

library lib;

entity tb_adder is
    generic (runner_cfg : string);
end entity tb_adder;

architecture sim of tb_adder is
    signal input1   : std_logic_vector(7 downto 0) := (others => '0');
    signal input2   : std_logic_vector(7 downto 0) := (others => '0');
    signal result   : std_logic_vector(7 downto 0) := (others => '0');
    signal carry    : std_logic := '0';

    constant CLK_PERIOD : time := 10 ns;

begin

    DUT: entity lib.adder generic map (INPUT_WIDTH => 8) port map (
        input1 => input1,
        input2 => input2,
        result => result,
        carry  => carry
    );

    main: process
    begin
        test_runner_setup(runner, runner_cfg);

        input1 <= std_logic_vector(to_unsigned(5, input1'length));
        input2 <= std_logic_vector(to_unsigned(8, input2'length));
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(result)), 13, "5 + 8 = 13");
        check_equal(carry, '0', "5 + 8 => C = 0");

        input1 <= std_logic_vector(to_unsigned(61, input1'length));
        input2 <= std_logic_vector(to_unsigned(92, input2'length));
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(result)), 153, "61 + 92 = 153");
        check_equal(carry, '0', "61 + 92 => C = 0");

        input1 <= std_logic_vector(to_unsigned(221, input1'length));
        input2 <= std_logic_vector(to_unsigned(46, input2'length));
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(result)), 11, "221 + 46 = 11");
        check_equal(carry, '1', "221 + 46 => C = 1");

        wait for CLK_PERIOD * 1;

        test_runner_cleanup(runner);
    end process;

end architecture sim;
