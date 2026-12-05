module top_module( 
    input [1023:0] in,
    input [7:0] sel,
    output [3:0] out 
);
    assign out = {
        in[{sel, 2'b11}], // Base + 3
        in[{sel, 2'b10}], // Base + 2
        in[{sel, 2'b01}], // Base + 1
        in[{sel, 2'b00}]  // Base + 0
    };
endmodule
