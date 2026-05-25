library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

entity multiplexer is
    generic (
        INPUT_WIDTH : positive := 8;
        N_INPUTS : positive := 2
    );
    port (
        inputs   : in std_logic_vector(N_INPUTS * INPUT_WIDTH - 1 downto 0);
        selector : in std_logic_vector(natural(ceil(log2(real(N_INPUTS)))) - 1 downto 0);
        result   : out std_logic_vector(INPUT_WIDTH-1 downto 0)
    );
end entity multiplexer;

architecture rtl of multiplexer is
begin
    result <= inputs((to_integer(unsigned(selector)) + 1) * INPUT_WIDTH - 1 downto to_integer(unsigned(selector)) * INPUT_WIDTH);
end architecture rtl;
