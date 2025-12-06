library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.numeric_std.all;  

entity test_env is
    Port ( clk : in STD_LOGIC;
           btn : in STD_LOGIC_VECTOR(4 downto 0); 
           sw : in STD_LOGIC_VECTOR (15 downto 0);
           led : out STD_LOGIC_VECTOR (15 downto 0);
           an : out STD_LOGIC_VECTOR (7 downto 0);
           cat : out STD_LOGIC_VECTOR (6 downto 0));
end test_env;

architecture Behavioral of test_env is

component MPG is
  Port (en: out std_logic;
        input: in std_logic;
        clk: in std_logic);
end component;

component SSD is
  Port (clk: in std_logic;
        digits: in std_logic_vector(31 downto 0);
        an: out std_logic_vector(7 downto 0);
        cat: out std_logic_vector(6 downto 0));
end component;

component EX is
  Port (
    PCinc        : in  std_logic_vector(31 downto 0);
    RD1          : in  std_logic_vector(31 downto 0);
    RD2          : in  std_logic_vector(31 downto 0);
    Ext_Imm      : in  std_logic_vector(31 downto 0);
    func         : in  std_logic_vector(5 downto 0);
    sa           : in  std_logic_vector(4 downto 0);
    ALUSrc       : in  std_logic;
    ALUOp        : in  std_logic_vector(1 downto 0);
    BranchAdress : out std_logic_vector(31 downto 0);
    ALURes       : out std_logic_vector(31 downto 0);
    Zero         : out std_logic
  );
end component;

component MEM is
  Port (
    clk       : in  std_logic;
    enable    : in  std_logic;
    MemWrite  : in  std_logic;
    ALUResIn  : in  std_logic_vector(31 downto 0);
    RD2       : in  std_logic_vector(31 downto 0);
    ALUResOut : out std_logic_vector(31 downto 0);
    MemData   : out std_logic_vector(31 downto 0)
  );
end component;

component IFetch is
  Port (clk: in std_logic;
        rst: in std_logic;
        en: in std_logic;
        branch_adress: in std_logic_vector(31 downto 0);
        jump_adress: in std_logic_vector(31 downto 0);
        Jump: in std_logic;
        PCsrc: in std_logic;
        instruction: out std_logic_vector(31 downto 0);
        pc_inc: out std_logic_vector(31 downto 0));
end component;

component ID is
  Port (clk: in std_logic;
        en: in std_logic;
        Instr: in std_logic_vector(25 downto 0);
        WD: in std_logic_vector(31 downto 0);
        RegWrite: in std_logic;
        RegDst: in std_logic;
        ExtOp: in std_logic;
        RD1: out std_logic_vector(31 downto 0);
        RD2: out std_logic_vector(31 downto 0);
        Ext_Imm: out std_logic_vector(31 downto 0);
        func: out std_logic_vector(5 downto 0);
        sa: out std_logic_vector(4 downto 0));
end component;

component UC is
  Port (opcode: in std_logic_vector(5 downto 0);
        RegDst: out std_logic;
        ExtOp: out std_logic;
        ALUSrc: out std_logic;
        Branch: out std_logic;
        Jump: out std_logic;
        ALUOp: out std_logic_vector(1 downto 0);
        MemWrite: out std_logic;
        MemtoReg: out std_logic;
        RegWrite: out std_logic;
        BranchType :out  std_logic);
end component; 


signal Instruction, PCp4, RD1, RD2, WD, Ext_imm : STD_LOGIC_VECTOR(31 downto 0); 
signal JumpAddress, BranchAddress, ALURes, ALUResOut, MemData : STD_LOGIC_VECTOR(31 downto 0);
signal func : STD_LOGIC_VECTOR(5 downto 0);
signal sa : STD_LOGIC_VECTOR(4 downto 0);
signal zero : STD_LOGIC;
signal digits : STD_LOGIC_VECTOR(31 downto 0);
signal en, PCSrc : STD_LOGIC; 
signal RegDst, ExtOp, ALUSrc, Branch, Jump, MemWrite, MemtoReg, RegWrite : STD_LOGIC;
signal ALUOp : STD_LOGIC_VECTOR(1 downto 0); 
signal BranchType :STD_LOGIC;

begin

    
    monopulse : MPG port map(en, btn(0), clk);
    inst_IF : IFetch port map(clk, btn(1), en, BranchAddress, JumpAddress, Jump, PCSrc, Instruction, PCp4);
    inst_ID : ID port map(clk, en, Instruction(25 downto 0), WD, RegWrite, RegDst, ExtOp, RD1, RD2, Ext_imm, func, sa);
    inst_UC : UC port map(Instruction(31 downto 26), RegDst, ExtOp, ALUSrc, Branch, Jump, ALUOp, MemWrite, MemtoReg, RegWrite,BranchType);
    inst_EX : EX port map(PCp4, RD1, RD2, Ext_imm, func, sa, ALUSrc, ALUOp, BranchAddress, ALURes, Zero); 
    inst_MEM : MEM port map(clk, en, MemWrite, ALURes, RD2, ALUResOut, MemData);

    --wd in rf,muxul MemtoReg decide ce se scrie in rf, daca op a fost lw se va scrie 
    --cuv citit, daca a fost alta op se va scrie rez de la alu
    WD <= MemData when MemtoReg = '1' else ALUResOut;
    --salt conditionat
    PCSrc <= (Zero and (not BranchType)) or (not Zero and BranchType); 
    
    JumpAddress <= PCp4(31 downto 28) & Instruction(25 downto 0) & "00";

   
    with sw(7 downto 5) select
        digits <=  Instruction when "000", 
                   PCp4 when "001",
                   RD1 when "010",
                   RD2 when "011",
                   Ext_Imm when "100",
                   ALURes when "101",
                   MemData when "110",
                   WD when "111",
                   (others => 'X') when others; 

  
    display : SSD port map(clk, digits, an, cat);

    led(9 downto 0) <= ALUOp & RegDst & ExtOp & ALUSrc & Branch & Jump & MemWrite & MemtoReg & RegWrite;
    
end Behavioral;
