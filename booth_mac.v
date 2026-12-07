// Clocked signed MAC with synchronous reset, enable, 24-bit saturation,
// and a one-update overflow indication. Disabled cycles hold acc.
module booth_mac(
    input clk, reset, enable,
    input [7:0] x, y,
    output reg signed [23:0] acc,
    output reg overflow
);
    wire [15:0] product;
    booth_multiplier multiplier(.x(x), .y(y), .p(product));

    // 25-bit sum retains the sign beyond the 24-bit accumulator range.
    wire signed [24:0] next_sum =
        {acc[23], acc} + {{9{product[15]}}, product};

    always @(posedge clk) begin
        if (reset) begin
            acc <= 24'sd0;
            overflow <= 1'b0;
        end else begin
            overflow <= 1'b0;
            if (enable) begin
                if (next_sum[24] != next_sum[23]) begin
                    acc <= next_sum[24] ? 24'sh800000 : 24'sh7fffff;
                    overflow <= 1'b1;
                end else begin
                    acc <= next_sum[23:0];
                end
            end
        end
    end
endmodule
