module top_module( 
    input [2:0] in,
    output [1:0] out );
    always@(*) begin
        case(in)
            3'h0             : out = 2'b00;
            3'h1, 3'h2, 3'h4 : out = 2'b01;
            3'h3, 3'h5, 3'h6 : out = 2'b10;
            3'h7             : out = 2'b11;
        endcase
    end
endmodule
