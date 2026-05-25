library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library vunit_lib;
context vunit_lib.vunit_context; 

library lib;

entity tb_alu is
    generic (runner_cfg : string);
end entity tb_alu;

architecture sim of tb_alu is
    signal operand1   : std_logic_vector(7 downto 0) := (others => '0');
    signal operand2   : std_logic_vector(7 downto 0) := (others => '0');
    signal result     : std_logic_vector(7 downto 0) := (others => '0');
    signal opcode     : std_logic_vector(1 downto 0) := "00";

    constant CLK_PERIOD : time := 10 ns;

begin

    DUT: entity lib.alu generic map (INPUT_WIDTH => 8) port map (
        operand1 => operand1,
        operand2 => operand2,
        result => result,
        opcode  => opcode
    );

    main: process
    begin
        test_runner_setup(runner, runner_cfg);

        /* Test the adder */
        opcode <= "00";

        operand1 <= std_logic_vector(to_unsigned(5, operand1'length));
        operand2 <= std_logic_vector(to_unsigned(8, operand2'length));
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(result)), 13, "5 + 8 = 13");

        operand1 <= std_logic_vector(to_unsigned(196, operand1'length));
        operand2 <= std_logic_vector(to_unsigned(34, operand2'length));
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(result)), 230, "196 + 34 = 230");

        /* Test the left-shifter */
        opcode <= "01";

        operand1 <= std_logic_vector(to_unsigned(183, operand1'length));
        operand2 <= std_logic_vector(to_unsigned(4, operand2'length));
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(result)), 112, "183 << 4 (mod 8) = 112");

        /* Test the right-shifter */
        opcode <= "10";

        operand1 <= std_logic_vector(to_unsigned(183, operand1'length));
        operand2 <= std_logic_vector(to_unsigned(4, operand2'length));
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(unsigned(result)), 11, "183 >> 4 = 11");


        /* Test the arithmetic-right-shifter */
        opcode <= "11";

        operand1 <= std_logic_vector(to_signed(-80, operand1'length));
        operand2 <= std_logic_vector(to_unsigned(4, operand2'length));
        wait for CLK_PERIOD * 1;
        check_equal(to_integer(signed(result)), -5, "-80 a>> 4 = -5");

        wait for CLK_PERIOD * 1;

        test_runner_cleanup(runner);
    end process;

end architecture sim;
