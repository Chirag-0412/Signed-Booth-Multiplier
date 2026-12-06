// Separate radix-4 Booth implementation for two signed 8-bit operands.
// Inputs are bit patterns; x is explicitly sign extended before recoding.
// Output p holds the complete signed 16-bit product in two's complement.
module booth_multiplier(
    input  [7:0] x, y,
    output [15:0] p
);
    wire signed [15:0] multiplicand = {{8{x[7]}}, x};

    function automatic signed [15:0] select_multiple;
        input [2:0] bits;
        input signed [15:0] a;
        begin
            case (bits)
                3'b001, 3'b010: select_multiple = a;
                3'b011:         select_multiple = a <<< 1;
                3'b100:         select_multiple = -(a <<< 1);
                3'b101, 3'b110: select_multiple = -a;
                default:        select_multiple = 16'sd0;
            endcase
        end
    endfunction

    // Overlapping groups use the implicit zero below y[0].
    wire signed [15:0] row0 =
        select_multiple({y[1], y[0], 1'b0}, multiplicand);
    wire signed [15:0] row1 =
        select_multiple({y[3], y[2], y[1]}, multiplicand) <<< 2;
    wire signed [15:0] row2 =
        select_multiple({y[5], y[4], y[3]}, multiplicand) <<< 4;
    wire signed [15:0] row3 =
        select_multiple({y[7], y[6], y[5]}, multiplicand) <<< 6;

    assign p = row0 + row1 + row2 + row3;
endmodule
