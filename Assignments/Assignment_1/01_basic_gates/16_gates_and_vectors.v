module top_module( 
    input [3:0] in,
    output [2:0] out_both,
    output [3:1] out_any,
    output [3:0] out_different );
    
    // out_both
    //assign out_both [0] = in[0] & in [1];
    //assign out_both [1] = in[1] & in [2];
    //assign out_both [2] = in[2] & in [3];
    
    // out_any
    //assign out_any [1] = in[0] | in [1];
    //assign out_any [2] = in[1] | in [2];
    //assign out_any [3] = in[2] | in [3];
    
    // out_different
    //assign out_different [0] = in[0] ^ in [1];
    //assign out_different [1] = in[1] ^ in [2];
    //assign out_different [2] = in[2] ^ in [3];
    assign out_different [3] = in[3] ^ in [0];
    
    genvar i; // Elaboration-time loop variable
    generate
        for (i = 0; i < 3; i = i + 1) begin : gen_loop
                assign out_both [i] = in[i] & in [i+1];
                assign out_any [i+1] = in[i] | in [i+1];
            	assign out_different [i] = in[i] ^ in [i+1];
        end
    endgenerate
    
endmodule
