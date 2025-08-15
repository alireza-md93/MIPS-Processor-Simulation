`define lui     	control[11]
`define regWrite 	control[10]
`define memToReg 	control[9]
`define memWrite 	control[8]
`define ALUCont 	control[7:5]
`define ALUSrc 		control[4]
`define sign		control[3]
`define regDst 		control[2]
`define branchE 	control[1]
`define branchNE 	control[0]

module controller(input  wire [5:0]  opcode,
				  input  wire [5:0]  func,
				  output reg  [11:0] control);

parameter [2:0] add = 	3'b000;
parameter [2:0] sub = 	3'b001;
parameter [2:0] And = 	3'b010;
parameter [2:0] Or = 	3'b011;
parameter [2:0] Xor = 	3'b100;
parameter [2:0] Nor = 	3'b101;
parameter [2:0] slt = 	3'b110;
parameter [2:0] sltu = 	3'b111;

always@(*)
begin				  
	case(opcode)
		6'b000000://R-format
		begin
			`lui = 0;
			`regWrite = 1;
			`memToReg = 0;
			`memWrite = 0;
			`ALUSrc = 0;
			`sign = 0;
			`regDst = 1;
			`branchE = 0;
			`branchNE = 0;
			case(func)
				6'b100000: `ALUCont = add; //add
				6'b100010: `ALUCont = sub; //sub
				6'b100001: `ALUCont = add; //addu
				6'b100011: `ALUCont = sub; //subu
				6'b100100: `ALUCont = And; //and
				6'b100101: `ALUCont = Or;  //or
				6'b100110: `ALUCont = Xor; //xor
				6'b100111: `ALUCont = Nor; //nor
				6'b101010: `ALUCont = slt; //slt
				6'b101011: `ALUCont = sltu;//sltu
			endcase
		end
			
		6'b001000://addi
		begin
			`lui = 0;
			`regWrite = 1;
			`memToReg = 0;
			`memWrite = 0;
			`ALUCont = add;
			`ALUSrc = 1;
			`sign = 1;
			`regDst = 0;
			`branchE = 0;
			`branchNE = 0;
		end
			
		6'b001001://addiu
		begin
			`lui = 0;
			`regWrite = 1;
			`memToReg = 0;
			`memWrite = 0;
			`ALUCont = add;
			`ALUSrc = 1;
			`sign = 0;
			`regDst = 0;
			`branchE = 0;
			`branchNE = 0;
		end
			
		6'b001100://andi
		begin
			`lui = 0;
			`regWrite = 1;
			`memToReg = 0;
			`memWrite = 0;
			`ALUCont = And;
			`ALUSrc = 1;
			`sign = 1;
			`regDst = 0;
			`branchE = 0;
			`branchNE = 0;
		end
			
		6'b001010://slti
		begin
			`lui = 0;
			`regWrite = 1;
			`memToReg = 0;
			`memWrite = 0;
			`ALUCont = slt;
			`ALUSrc = 1;
			`sign = 1;
			`regDst = 0;
			`branchE = 0;
			`branchNE = 0;
		end
			
		6'b001011://sltiu
		begin
			`lui = 0;
			`regWrite = 1;
			`memToReg = 0;
			`memWrite = 0;
			`ALUCont = sltu;
			`ALUSrc = 1;
			`sign = 0;
			`regDst = 0;
			`branchE = 0;
			`branchNE = 0;
		end
			
		6'b001101://ori
		begin
			`lui = 0;
			`regWrite = 1;
			`memToReg = 0;
			`memWrite = 0;
			`ALUCont = Or;
			`ALUSrc = 1;
			`sign = 0;
			`regDst = 0;
			`branchE = 0;
			`branchNE = 0;
		end
			
		6'b001110://xori
		begin
			`lui = 0;
			`regWrite = 1;
			`memToReg = 0;
			`memWrite = 0;
			`ALUCont = Xor;
			`ALUSrc = 1;
			`sign = 0;
			`regDst = 0;
			`branchE = 0;
			`branchNE = 0;
		end
			
		6'b001111://lui
		begin
			`lui = 1;
			`regWrite = 1;
			`memToReg = 0;
			`memWrite = 0;
			`ALUCont = add;
			`ALUSrc = 1;
			`sign = 0;
			`regDst = 0;
			`branchE = 0;
			`branchNE = 0;
		end
			
		6'b000100://beq
		begin
			`lui = 0;
			`regWrite = 0;
			`memToReg = 0;
			`memWrite = 0;
			`ALUCont = add;
			`ALUSrc = 0;
			`sign = 0;
			`regDst = 0;
			`branchE = 1;
			`branchNE = 0;
		end
			
		6'b000101://bne
		begin
			`lui = 0;
			`regWrite = 0;
			`memToReg = 0;
			`memWrite = 0;
			`ALUCont = add;
			`ALUSrc = 0;
			`sign = 0;
			`regDst = 0;
			`branchE = 0;
			`branchNE = 1;
		end
			
		6'b100011://lw
		begin
			`lui = 0;
			`regWrite = 1;
			`memToReg = 1;
			`memWrite = 0;
			`ALUCont = add;
			`ALUSrc = 1;
			`sign = 1;
			`regDst = 0;
			`branchE = 0;
			`branchNE = 0;
		end
			
		6'b101011://sw
		begin
			`lui = 0;
			`regWrite = 0;
			`memToReg = 0;
			`memWrite = 1;
			`ALUCont = add;
			`ALUSrc = 1;
			`sign = 1;
			`regDst = 0;
			`branchE = 0;
			`branchNE = 0;
		end
			
	endcase
end

endmodule