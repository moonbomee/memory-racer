module stepper #(
    parameter CLK_HZ  = 1_000_000,
    parameter SLOW_MS = 10,
    parameter FAST_MS = 5
)(
    input  wire clk,
    input  wire rst,
    input  wire tick_1ms,
    input  wire run,
    input  wire fast,
    output wire a,
    output wire b,
    output wire an,
    output wire bn
);
    reg [1:0] ph;
    reg [7:0] cnt;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            ph <= 0; cnt <= 0;
        end else if (!run) begin
            cnt <= 0;
        end else if (tick_1ms) begin
            if (cnt >= (fast ? FAST_MS - 1 : SLOW_MS - 1)) begin
                cnt <= 0;
                ph  <= ph + 1'b1;
            end else cnt <= cnt + 1'b1;
        end
    end

    assign a  = run && (ph == 2'd0);
    assign b  = run && (ph == 2'd1);
    assign an = run && (ph == 2'd2);
    assign bn = run && (ph == 2'd3);
endmodule
