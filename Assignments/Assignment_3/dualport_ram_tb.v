//TESTBENCH MODULE

`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

module dpram_tb();
    //PARAMETER SIGNALS
    parameter DataWidth = 8;
    parameter DataDepth = 256;
    parameter AddrWidth = 8;
    parameter MaskEnable = 0;
    parameter InitFile = "";
    parameter InitValue = 0;
    parameter InitCount = 0;
    parameter VendorImpl = "";
    parameter VendorDebug = 0;
    
    //WRITE CONTROL SIGNALS FOR PORT A
    reg write_clk;
    reg write_en;
    reg [AddrWidth-1:0] write_addr;
    reg [DataWidth-1:0] write_data;
    reg [DataWidth-1:0] write_mask;
    
    //READ CONTROL SIGNALS FOR PORT B
    reg read_clk;
    reg read_en;
    reg [AddrWidth-1:0] read_addr;
    wire [DataWidth-1:0] read_data;
    
    integer i,j,k;    //VARIABLES USED IN LOOPS FOR AUTOMATIC ASSIGNMENT
    reg [AddrWidth:0] true;
    reg [AddrWidth:0] false;
    
    //RAM INSTANTIATION
    ram_dp #(
        .DataWidth(DataWidth),
        .DataDepth(DataDepth),
        .AddrWidth(AddrWidth),
        .MaskEnable(MaskEnable),
        .InitFile(InitFile),
        .InitValue(InitValue),
        .InitCount(InitCount),
        .VendorImpl(VendorImpl),
        .VendorDebug(VendorDebug)
    ) ram (
        //write
        .write_clk(write_clk),
        .write_en(write_en),
        .write_addr(write_addr),
        .write_data(write_data),
        .write_mask(write_mask),
    
        //read
        .read_clk(read_clk),
        .read_en(read_en),
        .read_addr(read_addr),
        .read_data(read_data)
    );
    
    //USING INVERTED CLOCKS FOR WRITE AND READ OPERATIONS
    initial begin
        write_clk = 0;
        forever #2  write_clk =~write_clk;
    end
    
    initial begin
        read_clk = 1;
        forever #2  read_clk = ~read_clk;
    end
    
    
    //TESTING THE RAM WITH MANUAL ASSIGNMENTS
    initial begin
        
        //INITIALIZING WITH DEFULT VALUES
        write_en = 0; 
        write_mask = 0;
        write_addr =8'h00;
        write_data = 8'h00;
        
        read_en = 0;
        read_addr = 8'h00;
        

        #4
        write_en = 1; 
        write_mask = 0;
        write_addr = 8'h00;
        write_data = 8'h56;
        
        read_en = 1;
        read_addr = 8'h00;
        
        #4
        write_en = 1; 
        write_mask = 0;
        write_addr = 8'h01;
        write_data = 8'h23;
        
        read_en = 1;
        read_addr = 8'h00;
        
        #4
        write_en = 1; 
        write_mask = 0;
        write_addr = 8'h02;
        write_data = 8'h11;
        
        read_en = 1;
        read_addr = 8'h01;
        
         #4
        write_en = 0; 
        write_mask = 0;
        write_addr = 8'h02;
        write_data = 8'h56;
        
        read_en = 1;
        read_addr = 8'h02;       
 
    end
   
   
   
   //TESTING THE RAM WITH AUTOMATIC ASSIGNMENTS

    // WRITE LOOP
    initial begin
        #30;
        write_en = 1; // Enable writing before starting the loop
        for (i = 0; i < DataDepth; i = i + 1) begin
            @(posedge write_clk); // Sync with the 4ns write clock
            #1;                   // Small offset after clock edge to avoid race conditions
            write_addr = i;
            write_data = i;
        end
        @(posedge write_clk);
        #1 write_en = 0;          // Disable write_en when done
    end
    
    // READ LOOP
    initial begin
        #34; // Start reading 1 clock cycle after writing begins (or after write loop finishes)
        read_en = 1;
        for (j = 0; j < DataDepth; j = j + 1) begin
            @(posedge read_clk); // Sync with the 4ns read clock
            #1;
            read_addr = j;
        end
    end




    // TEST CASES COMPARATOR
    initial begin
        true=0;
        false=0;
        #34; // Start reading 1 clock cycle after writing begins (or after write loop finishes)
        @(posedge read_clk);
        for (k = 0; k < DataDepth; k = k + 1) begin
            @(posedge read_clk); // Sync with the 4ns read clock
            #2;
            if(k==read_data) begin
                true = true +1;
            end
            else begin
                false = false+1;
            end      
        end
        
        
        $display("----------------------------------");
        $display("\t\tMEMORY TEST COMPLETED\n");
        $display("ADDRESSES TESTED  :%d",k);
        $display("ERRORS            : \t\t%d",false);
        if(true==DataDepth)
            $display("RESULTS           :   \t\tPASS");
        else
            $display("RESULTS           :   \t\tFAIL");
            
            
        #10 $stop;
    end
   
endmodule
