library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity register_n is
    generic (
        N : positive := 8
    );
    port (
        clk      : in  std_logic;
        latch    : in  std_logic;
        reset    : in  std_logic;
        enable   : in  std_logic;
        data_in  : in std_logic_vector(N-1 downto 0);
        data_out : out std_logic_vector(N-1 downto 0)
    );
end entity register_n;

architecture rtl of register_n is
    signal value : std_logic_vector(N-1 downto 0) := (others => '0');

begin
    process(clk)
    begin
        if rising_edge(clk) then
            if enable then
                if reset then
                    value <= (others => '0');
                elsif latch then
                    value <= data_in;
                end if;
            end if;
        end if;
    end process;
    data_out <= value;
end architecture rtl;
