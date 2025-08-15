module multi_cycle_mips(input wire clk, input wire reset);

wire [31:0] inst;
wire [31:0] pc;
wire [31:0] readData;
wire [31:0] writeData;
wire        write;
wire [31:0] dataAddr;

mips dut(.clk(clk), .reset(!reset),
		 .inst(inst), .readData(readData),
		 .pc(pc), .writeData(writeData), .dataAddr(dataAddr),.write(write));
		 
Mem mem (.clk(clk), .write(write),
		 .addr(dataAddr), .pc(pc),
		 .writeData(writeData),
		 .readData(readData), .instruct(inst));

endmodule