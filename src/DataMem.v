`define memSize 1024
`define addSize 32

module DataMem(input clk, input write,
			input 	[`addSize-1:0]	addr,
			input 	[31:0]			writeData,
			output 	[31:0]			readData);

reg [31:0] mem_data [0:(`memSize/4)-1];

assign readData = mem_data[ addr[`addSize-1:2] ];


always@(posedge clk)
begin
	if( write )
	begin
		mem_data[ addr[`addSize-1:2] ] = writeData;
	end
end
		
endmodule