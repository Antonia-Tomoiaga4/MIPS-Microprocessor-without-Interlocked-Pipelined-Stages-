library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity IFetch is
  Port (clk: in std_logic;
        rst: in std_logic; --reset asinron
        en: in std_logic; --enable pt pc
        branch_adress: in std_logic_vector(31 downto 0);
        jump_adress: in std_logic_vector(31 downto 0);
        Jump: in std_logic;  --pt muxul de jump
        PCsrc: in std_logic; --pt muxul de branch 
        instruction: out std_logic_vector(31 downto 0); --iesire instr decod
        pc_inc: out std_logic_vector(31 downto 0));--iesire pc+4
end IFetch;

architecture Behavioral of IFetch is
--mem rom cu instr
  type tRom is array (0 to 31) of std_logic_vector(31 downto 0);
  signal ROM : tRom := (
    B"001000_00000_00001_0000000000000000",    --X"20010000"   addi $1 $0 0
    B"001000_00000_00010_0000000000001010",    --X"2004000A"  addi $4 $0 10
    B"001000_00000_00010_0000000000000100",    --X"20020004"    addi $2 $0 4
    B"001000_00000_00101_0000000000000000",    --X"20050000"   addi $5 $0 0
    B"001000_00000_00111_0000000000000001",    --X"20070001"    addi $7 $0 1 
    B"000100_00001_00100_0000000000001000",    --X"10240008"    beq $1 $4 8
    B"100011_00010_00011_0000000000000000",     --X"8C430000"    lw $3 0($2)
    B"001100_00011_00110_0000000000000001",    --X"30660001"      andi $6 $3 1
    B"000101_00110_00111_0000000000000010",     --X"14C70002"    bne $6 $7 2
    B"000000_00101_00011_0010100000100000",     --X"00A32820"    add $5 $5 $3
    B"001000_00010_00010_0000000000001000",     --X"20420008"    addi $2 $2 8
    B"001000_00001_00001_0000000000000010",    --X"20210002"       addi $1 $1 2
    B"000010_00000000000000000000000110",      --X"08000006"     j 6
    B"101011_00000_00101_0000000000000000",    --X"AC050000"      sw $5 0($0) 
    others => X"00000000"
  );
 
 signal Pc:std_logic_vector(31 downto 0) := (others => '0'); --current adress
 signal pc_aux,pc_next,mux_jump, mux_branch : std_logic_vector(31 downto 0);
  

begin
 
  process(clk,rst)
    begin
    if rst='1' then 
      Pc<= (others => '0');  --reset PC
    elsif rising_edge(clk) then 
        if en='1' then  --next instr
       Pc <=pc_next;
    end if;
    end if;
    end process;
     
     --ignora biti 01 pc
    Instruction <= ROM(conv_integer(Pc(6 downto 2)));
   pc_aux<= Pc+4;
    -- pc+4 sau branch 
     mux_branch <= branch_adress when PCsrc = '1' else pc_aux;
     -- adresa de salt sau rezultatul primului mux 
  mux_jump <= jump_adress when Jump = '1' else mux_branch;
   pc_next <= mux_jump;
  
    end Behavioral;
