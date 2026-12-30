module accumulator (
    input wire clk, reset, valid,
    input wire [15:0] sample,
    output reg [15:0] total
);
    always @(posedge clk) begin
        if (reset) total <= 16'b0;
        else if (valid) total <= total + sample;
    end
endmodule
