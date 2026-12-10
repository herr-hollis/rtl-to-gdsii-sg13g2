`timescale 1ns/1ps

module tb_adder_4b;
 reg clk_tb;
 reg rst_tb;
 reg [3:0] a_in_tb;
 reg [3:0] b_in_tb;
 reg cin_in_tb;
 wire [3:0] sum_out_tb;
 wire cout_out_tb;


  adder_4b uut (
   .clk(clk_tb),
   .rst(rst_tb),
   .a_in(a_in_tb),
   .b_in(b_in_tb),
   .cin_in(cin_in_tb),
   .sum_out(sum_out_tb),
  .cout_out(cout_out_tb)
  );
  
  always
  begin
   #5 clk_tb=!clk_tb;
   end
   
   initial begin
    $dumpfile("adder_4b_tb.vcd"); $dumpvars;
    
    clk_tb = 0;
    rst_tb = 1;
    a_in_tb = 4'b0000;
    b_in_tb = 4'b0000;
    cin_in_tb = 0;
    
    #15;
    rst_tb=0;
    #10; a_in_tb = 4'b0001; b_in_tb = 4'b0010; cin_in_tb = 0;
    #10; a_in_tb = 4'b0101; b_in_tb = 4'b0011; cin_in_tb = 0;
    #10; a_in_tb = 4'b1111; b_in_tb = 4'b0001; cin_in_tb = 0;
    #10; a_in_tb = 4'b1010; b_in_tb = 4'b0101; cin_in_tb = 1;
    #10; a_in_tb = 4'b0110; b_in_tb = 4'b0110; cin_in_tb = 0;
    #10; a_in_tb = 4'b0111; b_in_tb = 4'b1001; cin_in_tb = 1;
    
    #20;
    $finish;
   end

endmodule
