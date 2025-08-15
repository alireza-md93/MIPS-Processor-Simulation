
`timescale 1ns/1ns

module testbench;

   reg clk = 1;
   always @(clk)
      clk <= #5 ~clk;

   reg reset;
   initial begin
      reset = 1;
      @(posedge clk);
      @(posedge clk);
      @(posedge clk);
      #1;
      reset = 0;
   end

   multi_cycle_mips uut(
      .clk(clk),
      .reset(reset)
   );

   initial
      $readmemh(`programFilePath, uut.mem.mem_data);

   parameter end_pc = 32'h7C;

   integer firstWord = `startAddress/4; // word-aligned address of the first line of the image
   integer outputFile;
   integer i;
   initial begin
      outputFile = $fopen(`outFilePath, "w");
      if (outputFile == 0) begin
         $display("Error opening output file.");
         $stop;
      end

      while (uut.dut.path.inst_reg !== 32'h1000FFFF) begin // Wait for the program to finish at an infinite loop
         @(posedge clk);
      end

      #(100); // Wait a bit to ensure the last instruction is processed to end of the pipeline
      for(i=0; i<`outputLines; i=i+1) begin
         $fwrite(outputFile, "%x\n", uut.mem.mem_data[firstWord+i]); // 32+ for iosort32
      end
      $display("Output written to %s", `outFilePath);
      $fclose(outputFile);
      $finish;
   end

endmodule

