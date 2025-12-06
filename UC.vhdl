library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity UC is
  Port (
    opcode    : in  std_logic_vector(5 downto 0);
    RegDst    : out std_logic;  
    ExtOp     : out std_logic;
    ALUSrc    : out std_logic; 
    Branch    : out std_logic;
    Jump      : out std_logic;
    ALUOp     : out std_logic_vector(1 downto 0);
    MemWrite  : out std_logic;
    MemtoReg  : out std_logic;
    RegWrite  : out std_logic;
    BranchType: out std_logic  -- 0 = BEQ, 1 = BNE
  );
end UC;

architecture Behavioral of UC is
begin

  process(opcode)
  begin
  
    RegDst     <= '0';
    ExtOp      <= '0';
    ALUSrc     <= '0';
    Branch     <= '0';
    Jump       <= '0';
    ALUOp      <= "00";
    MemWrite   <= '0';
    MemtoReg   <= '0';
    RegWrite   <= '0';
    BranchType <= '0';

    case opcode is

      when "000000" =>  -- R-type add 
        RegDst    <= '1';
        RegWrite  <= '1';
        ALUOp     <= "10";

      when "100011" =>  -- LW
        ExtOp     <= '1';
        ALUSrc    <= '1';
        MemtoReg  <= '1';
        RegWrite  <= '1';
        ALUOp     <= "00";

      when "101011" =>  -- SW
        ExtOp     <= '1';
        ALUSrc    <= '1';
        MemWrite  <= '1';
        ALUOp     <= "00";

      when "001000" =>  -- ADDI
        ExtOp     <= '1';
        ALUSrc    <= '1';
        RegWrite  <= '1';
        ALUOp     <= "00";

      when "000100" =>  -- BEQ
        ExtOp      <= '1';
        Branch     <= '1';
        ALUOp      <= "01";  
        BranchType <= '0';   

      when "000101" =>  -- BNE
        ExtOp      <= '1';
        Branch     <= '1';
        ALUOp      <= "01";  
        BranchType <= '1';   

      when "001100" =>  -- ANDI
        ALUSrc    <= '1';
        RegWrite  <= '1';
        ALUOp     <= "11";  

      when "000010" =>  -- JUMP
        Jump      <= '1';

      when others =>
        null;

    end case;
  end process;

end Behavioral;
