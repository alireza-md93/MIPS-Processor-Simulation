module ALU(input	[31:0]	in1,
		   input 	[31:0]	in2,
		   input 	[2:0]	sel,
		   output reg[31:0]	result);
		   
parameter [2:0] add = 	3'b000;
parameter [2:0] sub = 	3'b001;
parameter [2:0] And = 	3'b010;
parameter [2:0] Or = 	3'b011;
parameter [2:0] Xor = 	3'b100;
parameter [2:0] Nor = 	3'b101;
parameter [2:0] slt = 	3'b110;
parameter [2:0] sltu = 	3'b111;


wire [32:0] subtResultS;
wire [32:0] subtResultU;
assign subtResultS = {in1[31],in1} - {in2[31],in2};
assign subtResultU = {1'b0,in1} - {1'b0,in2};

always@(*)
	case(sel)
		add:
			result = in1 + in2;
			
		sub:
			result = in1 - in2;
			
		And:
			result = in1 & in2;
		
		Or:
			result = in1 | in2;
			
		Xor:
			result = in1 ^ in2;
			
		Nor:
			result = ~(in1 | in2);
			
		slt:
			if(subtResultS[32]==1'b1)
				result = 32'd1;
			else
				result = 32'd0; 
			
		sltu:
			if(subtResultU[32]==1'b1)
				result = 32'd1;
			else
				result = 32'd0; 
			
	endcase

endmodule