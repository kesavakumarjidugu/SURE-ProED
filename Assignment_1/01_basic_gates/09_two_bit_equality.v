module top_module ( input [1:0] A, input [1:0] B, output z ); 
  assign z = (A==B);  //z = 1 if A = B, otherwise z = 0.
endmodule
