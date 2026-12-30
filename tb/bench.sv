`timescale 1ns/1ps
module tb;
    reg clk=0, reset=1, valid=1;
    reg [15:0] sample=0, expected=0;
    wire [15:0] total;
    accumulator dut(clk,reset,valid,sample,total);
    integer i, seed, wraps, holds;
    always #5 clk=~clk;
    initial begin
        seed=971; wraps=0; holds=0;
        $dumpfile("build/trace.vcd");
        $dumpvars(1,tb);
        for (i=0;i<2048;i=i+1) begin
            reset = i==0 || i==1000;
            valid = i%7!=3;
            sample = i==1 ? 16'hffff : i==2 ? 1 : $random(seed);
            @(posedge clk);
            if (reset) expected=0;
            else if (valid) begin
                if (17'(expected)+sample>65535) wraps=wraps+1;
                expected=expected+sample;
            end else holds=holds+1;
            #1;
            if (total!==expected) $fatal(1,"cycle=%0d total=%h expected=%h",i,total,expected);
            @(negedge clk);
        end
        if (!wraps || !holds) $fatal(1,"no wrap or hold");
        $display("PASS 2048 cycles with %0d wraps and %0d holds",wraps,holds);
        $finish;
    end
endmodule
