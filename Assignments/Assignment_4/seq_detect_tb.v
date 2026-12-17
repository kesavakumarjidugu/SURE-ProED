//TESTBENCH MODULE FOR SEQUENCE DETECTOR

`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
module seq_detect_tb();
    reg clk;
    reg rst;
    reg x;
    wire y;
    
    seq_detect seqdet (.clk(clk),.rst(rst),.x(x),.y(y));
    
    initial begin
        clk = 1;
        forever #2 clk = ~clk;
    end
    
    initial begin
        #3 rst=1; x=0;
        
        #2 rst=0; x=0;
        
        #4 x=0;
        #2 x=1;
        #4 x=0;
        #2 x=1;
        #9 x=0;
        
        #17 x=1; //21
        #4 x=0;
        #2 x=1;
        #9 x=0;
        
       
        #20 $stop;
    end
endmodule
