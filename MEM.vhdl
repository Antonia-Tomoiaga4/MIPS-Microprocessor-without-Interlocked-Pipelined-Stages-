library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use ieee.numeric_std.all;

entity MEM is
  Port (
    clk       : in  std_logic;
    enable    : in  std_logic;
    MemWrite  : in  std_logic;
    ALUResIn  : in  std_logic_vector(31 downto 0);
    RD2       : in  std_logic_vector(31 downto 0);
    ALUResOut : out std_logic_vector(31 downto 0);
    MemData   : out std_logic_vector(31 downto 0)
  );
end MEM;

architecture Behavioral of MEM is
  type RAM_TYPE is array (0 to 63) of std_logic_vector(31 downto 0);
  signal RAM : RAM_TYPE := (
  0  => x"00000001",  
  1  => x"00000002", 
  2  => x"00000003",  
  3  => x"00000004",  
  4  => x"00000005",  
  5  => x"00000006",  
  6  => x"00000007",  
  7  => x"00000008",  
  8  => x"00000009",  
  9  => x"0000000A",  
  others => (others => '0')
);

  signal adr : integer range 0 to 63;
begin

  --calc adresa mem
  adr <= conv_integer(ALUResIn(7 downto 2)); --se iau doar biti 7-2 pt ca memorie trb sa fie aliniata la 4 biti  si ultimi 2 biti sunt mereu 0

  process(clk) --scrierea in mem e sincrona 
  begin
    if rising_edge(clk) then
      if enable = '1' and MemWrite = '1' then
        RAM(adr) <= RD2; --rd2 e scris in memorie la adresa adr care e rezultatul alu pt sw 
      end if;
    end if;
  end process;

  MemData <= RAM(adr); --val citita din ram pt lw
  ALUResOut <= ALUResIn;

end Behavioral;