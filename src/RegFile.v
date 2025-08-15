module RegFile(input clk, input reset, input write,
			input 	[4:0]	regWrite,
			input 	[4:0]	regRead1,
			input 	[4:0]	regRead2,
			input 	[31:0]	writeData,
			output 	[31:0]	readData1,
			output 	[31:0]	readData2);

integer i;
			
reg [31:0] bankData [0:31];

assign readData1 = ((regRead1===regWrite)&&write) ? writeData : bankData[ regRead1 ]	;
assign readData2 = ((regRead2===regWrite)&&write) ? writeData : bankData[ regRead2 ]	;

always@(posedge clk)
begin
	if( write )
	begin
		bankData[ regWrite ] = writeData;
	end
	
	if(reset == 1'b0)
	begin
		for(i=0; i<32; i=i+1 )
		begin
			bankData[i] = 32'h00000000;
		end
	end
	
	bankData[0] = 32'h00000000;
end
		
endmodule