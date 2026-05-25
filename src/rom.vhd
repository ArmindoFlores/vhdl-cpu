library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity rom is
    generic (
        DATA_WIDTH  : integer := 8;
        ADDR_WIDTH  : integer := 8;
        INIT_FILE   : string
    );
    port (
        addr : in  std_logic_vector(ADDR_WIDTH-1 downto 0);
        data : out std_logic_vector(DATA_WIDTH-1 downto 0)
    );
end entity rom;

architecture rtl of rom is

    constant DEPTH : integer := 2**ADDR_WIDTH;
    type rom_t is array (0 to DEPTH-1) of std_logic_vector(DATA_WIDTH-1 downto 0);

    impure function init_rom(filename : string) return rom_t is
        file     f    : text;
        variable l    : line;
        variable mem  : rom_t := (others => (others => '0'));
        variable bv   : bit_vector(DATA_WIDTH-1 downto 0);
    begin
        file_open(f, filename, read_mode);
        for i in rom_t'range loop
            exit when endfile(f);
            readline(f, l);
            read(l, bv);
            mem(i) := to_stdlogicvector(bv);
        end loop;
        file_close(f);
        return mem;
    end function;

    constant MEM : rom_t := init_rom(INIT_FILE);

begin
    data <= MEM(to_integer(unsigned(addr)));
end architecture rtl;
