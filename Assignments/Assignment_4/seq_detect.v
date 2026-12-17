module seq_detect(
    input clk,
    input rst,
    input x,
    output reg y
    );
    
    /*
        SEQUENCE TO BE DETECTED WAS 0101_10000 (MAY 16)
        -> STATES REQUIRED 9
    */
    
    //STATES DECLARATION
    reg [3:0] state, n_state;
    
    localparam [3:0] s0 = 4'h0;
    localparam [3:0] s1 = 4'h1;
    localparam [3:0] s2 = 4'h2;
    localparam [3:0] s3 = 4'h3;
    localparam [3:0] s4 = 4'h4;
    localparam [3:0] s5 = 4'h5;
    localparam [3:0] s6 = 4'h6;
    localparam [3:0] s7 = 4'h7;
    localparam [3:0] s8 = 4'h8;
    localparam [3:0] s9 = 4'h9;
    
    always@(posedge clk) begin
        if(rst) begin
            y = 1'b0;
            state = s0;
            
        end
        else begin
            state = n_state;
        end
    end
    
    always@(posedge clk) begin
        y=0;
        case(state)
            s0: n_state = x ? s0 : s1 ; 
            s1: n_state = x ? s2 : s1 ;
            s2: n_state = x ? s2 : s3 ;
            s3: n_state = x ? s4 : s3 ;
            s4: n_state = x ? s5 : s4 ;
            s5: n_state = x ? s5 : s6 ;
            s6: n_state = x ? s6 : s7 ;
            s7: n_state = x ? s7 : s8 ;
            
            //OVERLAPPING CODE
            s8: begin
                if(x) begin
                    n_state = s2 ;
                    y = 0;
                end
                else begin
                    n_state = s1 ;
                    y = 1;
                end
                end
                
                /*
                NON-OVERLAPPING CODE
                
                s8: begin
                    if(x) begin
                        n_state = s0 ;
                        y = 0;
                    end
                    else begin
                        n_state = s0 ;
                        y = 1;
                    end
                    end
                    
                */
            
            default: n_state = s0;
        endcase
    end
endmodule
