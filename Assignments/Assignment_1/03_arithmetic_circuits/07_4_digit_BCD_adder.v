module top_module ( 
    input [15:0] a, b,
    input cin,
    output cout,
    output [15:0] sum );
    wire [2:0] w;
    bcd_fadd f1(.a(a[3:0]),.b(b[3:0]),.cin(cin),.cout(w[0]),.sum(sum[3:0]));
    bcd_fadd f2(.a(a[7:4]),.b(b[7:4]),.cin(w[0]),.cout(w[1]),.sum(sum[7:4]));
    bcd_fadd f3(.a(a[11:8]),.b(b[11:8]),.cin(w[1]),.cout(w[2]),.sum(sum[11:8]));
    bcd_fadd f4(.a(a[15:12]),.b(b[15:12]),.cin(w[2]),.cout(cout),.sum(sum[15:12]));
endmodule

