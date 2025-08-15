`define memSize 1024
`define addSize 32

module InstMem(
			input 	[`addSize-1:0]	addr,
			output 	[31:0]			readData);
			
reg [31:0] mem_data [0:(`memSize/4)-1];

//initial $readmemh("instructions.txt", mem_data);

assign readData = mem_data[ addr[`addSize-1:2] ];
		
endmodule