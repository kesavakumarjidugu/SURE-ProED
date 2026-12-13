`timescale 1ns / 1ps

`include "pulse_gen.v"

module pulse_gen_tb();
    reg clk;
    reg rst;
    wire p;
    
    pulse_gen #(.duration(3),.period(6)) pgg (.clk(clk),.rst(rst),.p(p));
    
    initial begin
        clk=0;
        forever #2 clk=~clk;
    end
    
    initial begin
        #2 rst = 1;
        
        #6 rst = 0;
        
        #66 $stop;
    end
endmodule
