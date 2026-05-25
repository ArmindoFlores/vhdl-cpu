library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

entity arithmetic_right_shifter is
    generic (
        INPUT_WIDTH : positive := 8
    );
    port (
        operand : in  std_logic_vector(INPUT_WIDTH-1 downto 0);
        amount : in  std_logic_vector(INPUT_WIDTH-1 downto 0);
        result : out std_logic_vector(INPUT_WIDTH-1 downto 0);
        carry  : out std_logic
    );
end entity arithmetic_right_shifter;

architecture rtl of arithmetic_right_shifter is
    signal shift_amount : natural range 0 to INPUT_WIDTH-1;
begin

    shift_amount <= to_integer(unsigned(amount)) when to_integer(unsigned(amount)) < INPUT_WIDTH
                    else INPUT_WIDTH - 1;

    result <= std_logic_vector(
        shift_right(signed(operand), shift_amount)
    );

    carry <= operand(shift_amount - 1)
        when shift_amount /= 0
        else '0';

end architecture rtl;
