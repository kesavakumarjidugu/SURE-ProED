module top_module( 
    input [99:0] a, b,
    input cin,
    output cout,
    output [99:0] sum );
    wire w;
    assign {cout,sum} = a + b + cin;
endmodule
