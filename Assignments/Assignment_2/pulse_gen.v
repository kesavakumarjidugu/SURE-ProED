// PULSE GENERATOR

module pulse_gen #(parameter duration = 3, parameter period =6)(
    input clk,
    input rst,
    output reg p
    );
    
    reg [period-1:0] count;     //Temporary register to count clock pulses
    
    always@(posedge clk or posedge rst) begin
        if(rst) begin       //reset block
            count = 0;
            p = 0;
        end
        else begin          //counts upto pulse period and resets automatically
            count <= (count==period-1) ? 0 : (count +1'b1);    
        end
     end
     
     always@(posedge clk) begin
        if(!rst) begin
            if(count > duration-1)    //stays high untill specified pulse duration
                p = 1'b0;
            else 
                p = 1'b1;
         end
     end
endmodule
