`define lui     	contE[11]
`define regWrite 	contW[10]
`define memToReg 	contW[9]
`define memWrite 	contM[8]
`define ALUCont 	contE[7:5]
`define ALUSrc 		contE[4]
`define sign		contE[3]
`define regDst 		contE[2]
`define branchE 	contD[1]
`define branchNE 	contD[0]

module datapath(input wire clk,input wire reset,
				//control signals
				input [11:0] control,
				
				//input from memory
				input wire [31:0]inst,//instruction
				input wire [31:0]readData,
				
				//output to memory 
				output reg [31:0]pc,
				output wire[31:0]writeData,
				output wire[31:0]dataAddr,
				output wire      write,
				
				//output to control part
				output wire[5:0] toContOp,
				output wire[5:0] toContFunc);

				
//******************************* signals ***********************************
//***************************************************************************
wire reset_F2D;//reset signal for registering from fetch to decode
wire reset_D2E;//like above
wire reset_E2M;//like above
wire reset_M2W;//like above

wire en_F2D;//enable signal for registering from fetch to decode
wire en_D2E;//like above
wire en_E2M;//like above
wire en_M2W;//like above

wire [11:0] contD;//control signals in decode stage
reg  [11:0] contE;//control signals in execute stage
reg  [11:0] contM;//control signals in memory stage
reg  [11:0] contW;//control signals in write back stage

reg [31:0] inst_reg;//registered instruction in decode stage
reg [31:0] pcPlus4_reg;//registered (pc + 4) in decode stage
wire[31:0] pcPlus4;//pc + 4
wire[31:0] nextPc;//pc that should registered in next clock
wire[31:0] pcBranch;//destination pc of branch instruction
wire pcSrc;//determines the source of next pc
wire equality;//if two registers that should be compared for beq are equal
wire nonEquality;//if two registers that should be compared for bne are not equal

//stall signals
wire lwstall;
wire branchStall;

wire[31:0] resultW;//final result of write back stage

//register data
wire[31:0] rsData;//in decode stage
wire[31:0] rtData;//in decode stage
reg [31:0] rsDataE;
reg [31:0] rtDataE;
wire[31:0] rsForwD;//forwarded rs in decode stage
wire[31:0] rtForwD;//forwarded rt in decode stage
wire[31:0] rsForwE;//forwarded rs in execute stage
wire[31:0] rtForwE;//forwarded rt in execute stage
//register address
wire [4:0] rsAddrD;
wire [4:0] rtAddrD;
wire [4:0] rdAddrD;
reg  [4:0] rsAddrE;
reg  [4:0] rtAddrE;
reg  [4:0] rdAddrE;
//address of the register that should be writen
wire [4:0] writeRegE;
reg  [4:0] writeRegM;
reg  [4:0] writeRegW;
//data that should be writen to the register
wire[31:0] writeDataE;
reg [31:0] writeDataM;

reg [31:0] readDataW;//data read from memory in write back stage

//ALU input and output
wire[31:0] ALUSrcA;//ALU in1
wire[31:0] ALUSrcB;//ALU in2
wire[31:0] ALUResE;//ALU output in execute stage
reg [31:0] ALUResM;//ALU output in memory stage
reg [31:0] ALUResW;//ALU output in write back stage

//extension and shift
wire[31:0] signExtD;//signed extended data in decode stage
wire[31:0] unsgExtD;//unsigned(zero) extended data in execute stage
wire[31:0] shiftedD;//shifted data in decode stage
reg [31:0] signExtE;//signed extended data in decode stage
reg [31:0] unsgExtE;//unsigned(zero) extended data in execute stage
reg [31:0] shiftedE;//shifted data in execute stage
wire[31:0] ext;//final data chosen from signExtE,unsgExtE and shiftedE
//***************************************************************************
//***************************************************************************



//******************************** assign ***********************************
//***************************************************************************

//connecting controller
assign toContFunc = inst_reg[5:0];
assign toContOp = inst_reg[31:26];

assign contD = control;

//connecting data memory
assign writeData = writeDataM;
assign dataAddr = ALUResM;
assign write = `memWrite;

//branch logic
assign equality = (rsForwD == rtForwD);
assign nonEquality = (rsForwD != rtForwD);
assign pcSrc = (equality & `branchE) | (nonEquality & `branchNE); 

//pc calculating
assign pcPlus4 = pc + 32'd4;
assign pcBranch = (signExtD<<2) + pcPlus4_reg;
assign nextPc = pcSrc ? pcBranch : pcPlus4;

//stall logic
assign lwstall = ( ( (rsAddrD==rtAddrE)|(rtAddrD==rtAddrE) ) & contE[9] );
assign branchStall = (   (`branchE|`branchNE) & contE[10] & ( (writeRegE==rsAddrD)|(writeRegE==rtAddrD) )   ) |
					 (   (`branchE|`branchNE) & contM[9]  & ( (writeRegM==rsAddrD)|(writeRegM==rtAddrD) )   );	

//////////////////////////////////////////////////////////////////

//connecting reg file read address port
assign rsAddrD = inst_reg[25:21];
assign rtAddrD = inst_reg[20:16];
assign rdAddrD = inst_reg[15:11];

//connecting reg file write address port
assign writeRegE = (`regDst) ? rdAddrE : rtAddrE;

//extension and shift
assign signExtD = { {16{inst_reg[15]}} , inst_reg[15:0] };
assign unsgExtD = { {16{16'd0}} , inst_reg[15:0] };
assign shiftedD = (inst_reg[15:0]) << 16;

//forwarding in decode stage for source of comparing for conditional branch
assign rsForwD = ( (rsAddrD!=5'd0) & (writeRegM==rsAddrD) & contM[10] ) ? ALUResM : rsData; 
assign rtForwD = ( (rtAddrD!=5'd0) & (writeRegM==rtAddrD) & contM[10] ) ? ALUResM : rtData;

//forwarding in execute stage
assign rsForwE = ( (rsAddrE!=5'd0)&(rsAddrE==writeRegM)&(contM[10]) ) ? ALUResM :
				 ( (rsAddrE!=5'd0)&(rsAddrE==writeRegW)&(contW[10]) ) ? resultW :
				 rsDataE;
assign rtForwE = ( (rtAddrE!=5'd0)&(rtAddrE==writeRegM)&(contM[10]) ) ? ALUResM :
				 ( (rtAddrE!=5'd0)&(rtAddrE==writeRegW)&(contW[10]) ) ? resultW :
				 rtDataE;
assign writeDataE = rtForwE;

//connecting ALU inputs
assign ALUSrcA = rsForwE;
assign ALUSrcB = (`ALUSrc) ? ext : rtForwE;
assign ext = (`sign) ? signExtE :
			 (`lui)  ? shiftedE : unsgExtE;

//choose final data in write back stage to be writen to the register
assign resultW = (`memToReg) ? readDataW : ALUResW;
//***************************************************************************
//***************************************************************************


//pc register
always@(posedge clk)
begin
	if(!reset)
		pc <= 32'd0;
	else if (!lwstall & !branchStall)
		pc <= nextPc;
end

//instanciations	
RegFile	regfile	(.clk(clk), .reset(reset), .write(`regWrite),
				.regWrite(writeRegW),
				.regRead1(inst_reg[25:21]),
				.regRead2(inst_reg[20:16]),
				.writeData(resultW),
				.readData1(rsData),
				.readData2(rtData));
	
ALU alu(.in1(ALUSrcA), .in2(ALUSrcB), .sel((`ALUCont)), .result(ALUResE));


//fetch to decode	
assign reset_F2D = reset & (!pcSrc);	
assign en_F2D = (!lwstall) & (!branchStall);		
always@(posedge clk)
begin
	if(!reset_F2D & en_F2D)
	begin
		inst_reg <= 32'd0;
		pcPlus4_reg <= 32'd0;
	end else if(en_F2D) begin
		inst_reg <= inst;
		pcPlus4_reg <= pcPlus4;
	end
end
	
//decode to execute	
assign reset_D2E = reset & (!lwstall) & (!branchStall);	
assign en_D2E = 1'b1;		
always@(posedge clk)
begin
	if(!reset_D2E)
	begin
		rsDataE <= 32'd0;
		rtDataE <= 32'd0;
		
		rsAddrE <= 5'd0;
		rtAddrE <= 5'd0;
		rdAddrE <= 5'd0;
		
		signExtE <= 32'd0;
		unsgExtE <= 32'd0;
		shiftedE <= 32'd0;
		
		contE <= 11'd0;
	end else if (en_D2E) begin
		rsDataE <= rsData;
		rtDataE <= rtData;
		
		rsAddrE <= rsAddrD;
		rtAddrE <= rtAddrD;
		rdAddrE <= rdAddrD;
		
		signExtE <= signExtD;
		unsgExtE <= unsgExtD;
		shiftedE <= shiftedD;
		
		contE <= contD;
	end
end

//execute to memory	
assign reset_E2M = reset;
assign en_E2M = 1'b1;
always@(posedge clk)
begin
	if(!reset_E2M)
	begin
		writeRegM <= 5'd0;
		writeDataM <= 32'd0;
		ALUResM <= 32'd0;
		
		contM <= 11'd0;
	end else if(en_E2M) begin
		writeRegM <= writeRegE;
		writeDataM <= writeDataE;
		ALUResM <= ALUResE;
		
		contM <= contE;
	end
end
	
//memory to write back	
assign en_M2W = 1'b1;
assign reset_M2W = reset;		
always@(posedge clk)
begin
	if(!reset_M2W)
	begin
		writeRegW <= 5'd0;
		readDataW <= 32'd0;
		ALUResW <= 32'd0;
		
		contW <= 11'd0;
	end else if(en_M2W) begin
		writeRegW <= writeRegM;
		readDataW <= readData;
		ALUResW <= ALUResM;
		
		contW <= contM;
	end
end	

endmodule