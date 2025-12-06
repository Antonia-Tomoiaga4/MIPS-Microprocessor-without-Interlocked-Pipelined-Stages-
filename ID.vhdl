
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity ID is
  Port (clk: in std_logic;
        en:in std_logic;
        Instr: in std_logic_vector(25 downto 0);
        WD: in std_logic_vector(31 downto 0);
        RegWrite: in std_logic;
        RegDst: in std_logic;
        ExtOp:in std_logic;
        RD1:out std_logic_vector(31 downto 0);
        RD2:out std_logic_vector(31 downto 0);
        Ext_Imm: out std_logic_vector(31 downto 0);
        func:out std_logic_vector(5 downto 0);
        sa: out std_logic_vector(4 downto 0) );
end ID;

architecture Behavioral of ID is
type reg_array is array (0 to 31) of STD_LOGIC_VECTOR(31 downto 0);
    signal reg_file : reg_array := (others => x"00000000");
    signal WA :std_logic_vector(4 downto 0);
begin

--write adress ,regDst e 1 pt R type se scrie in rd(15-11)
--regDste 0 pt I type se scrie in rt(20-16)
 WA <= Instr(15 downto 11) when RegDst = '1' else Instr(20 downto 16); 

  
    process(clk)			
    begin
        if rising_edge(clk) then
            if en = '1' and RegWrite = '1' then
                reg_file(conv_integer(WA)) <= WD; 
            end if;
        end if;
    end process;		
    
    RD1 <= reg_file(conv_integer(Instr(25 downto 21))); -- rs
    RD2 <= reg_file(conv_integer(Instr(20 downto 16))); -- rt
    
   
    Ext_Imm(15 downto 0) <= Instr(15 downto 0); 
    Ext_Imm(31 downto 16) <= (others => Instr(15)) when ExtOp = '1' else (others => '0');   
    func<=Instr(5 downto 0);
    sa<=Instr(10 downto 6);
    
end Behavioral;
