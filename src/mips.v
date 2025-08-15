module mips    (input wire clk,input wire reset,
				
				//input from memory
				input wire [31:0]inst,//instruction
				input wire [31:0]readData,
				
				//output to memory 
				output wire [31:0]pc,
				output wire[31:0]writeData,
				output wire[31:0]dataAddr,
				output wire      write);
				
wire [11:0] control;
wire [5:0]  toContOp;//opcode
wire [5:0]  toContFunc;//func

datapath path (.clk(clk), .reset(reset),
				.control(control),
				.inst(inst), .readData(readData),
				.pc(pc), .writeData(writeData), .dataAddr(dataAddr), .write(write),
				.toContOp(toContOp), .toContFunc(toContFunc));
				
controller cont (.opcode(toContOp), .func(toContFunc), .control(control));

endmodule