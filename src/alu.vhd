library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
    generic (
        INPUT_WIDTH : positive := 8
    );
    port (
        operand1 : in  std_logic_vector(INPUT_WIDTH-1 downto 0);
        operand2 : in  std_logic_vector(INPUT_WIDTH-1 downto 0);
        opcode   : in  std_logic_vector(1 downto 0);
        result   : out std_logic_vector(INPUT_WIDTH-1 downto 0)
    );
end entity alu;

architecture rtl of alu is
    signal adder_result : std_logic_vector(INPUT_WIDTH-1 downto 0) := (others => '0');
    signal adder_carry  : std_logic := '0';

    signal lshifter_result : std_logic_vector(INPUT_WIDTH-1 downto 0) := (others => '0');
    signal lshifter_carry  : std_logic := '0';

    signal rshifter_result : std_logic_vector(INPUT_WIDTH-1 downto 0) := (others => '0');
    signal rshifter_carry  : std_logic := '0';

    signal arshifter_result : std_logic_vector(INPUT_WIDTH-1 downto 0) := (others => '0');
    signal arshifter_carry  : std_logic := '0';
begin
    ADDER: entity work.adder generic map (INPUT_WIDTH => INPUT_WIDTH) port map (
        input1 => operand1,
        input2 => operand2,
        result => adder_result,
        carry  => adder_carry
    );

    LEFT_SHIFTER: entity work.left_shifter generic map (INPUT_WIDTH => INPUT_WIDTH) port map (
        operand => operand1,
        amount  => operand2,
        result => lshifter_result,
        carry  => lshifter_carry
    );

    RIGHT_SHIFTER: entity work.right_shifter generic map (INPUT_WIDTH => INPUT_WIDTH) port map (
        operand => operand1,
        amount  => operand2,
        result => rshifter_result,
        carry  => rshifter_carry
    );

    ARITHMETIC_RIGHT_SHIFTER: entity work.arithmetic_right_shifter generic map (INPUT_WIDTH => INPUT_WIDTH) port map (
        operand => operand1,
        amount  => operand2,
        result => arshifter_result,
        carry  => arshifter_carry
    );

    with opcode select
        result <= adder_result when "00",
                  lshifter_result when "01",
                  rshifter_result when "10",
                  arshifter_result when "11",
                  (others => '0') when others;

end architecture rtl;
