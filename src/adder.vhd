library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

entity adder is
    generic (
        INPUT_WIDTH : positive := 8
    );
    port (
        input1 : in  std_logic_vector(INPUT_WIDTH-1 downto 0);
        input2 : in  std_logic_vector(INPUT_WIDTH-1 downto 0);
        result : out std_logic_vector(INPUT_WIDTH-1 downto 0);
        carry  : out std_logic
    );
end entity adder;

architecture rtl of adder is
    signal temp: unsigned(INPUT_WIDTH downto 0);
begin
    temp   <= '0' & unsigned(input1) + unsigned(input2);
    result <= std_logic_vector(temp(INPUT_WIDTH-1 downto 0));
    carry  <= temp(INPUT_WIDTH);
end architecture rtl;
