library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library vunit_lib;
context vunit_lib.vunit_context; 

library lib;

entity tb_rom is
    generic (runner_cfg : string; test_rom_path : string; addr_width: integer := 4);
end entity tb_rom;

architecture sim of tb_rom is
    signal addr   : std_logic_vector(3 downto 0) := (others => '0');
    signal data   : std_logic_vector(7 downto 0) := (others => '0');

    constant CLK_PERIOD : time := 10 ns;

begin

    DUT: entity lib.rom generic map (
        DATA_WIDTH => 8,
        ADDR_WIDTH => addr_width,
        INIT_FILE => test_rom_path
    ) port map (
        addr => addr,
        data => data
    );

    main: process
    begin
        test_runner_setup(runner, runner_cfg);

        for i in 0 to 2**addr_width-1 loop
            addr <= std_logic_vector(to_unsigned(i, addr_width));
            wait for CLK_PERIOD * 1;
            check_equal(to_integer(unsigned(data)), i*2, "data should equal addr*2");
        end loop;


        wait for CLK_PERIOD * 1;

        test_runner_cleanup(runner);
    end process;

end architecture sim;
