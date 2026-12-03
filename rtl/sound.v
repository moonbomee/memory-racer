module sound #(
    parameter CLK_HZ = 1_000_000
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       tick_10ms,
    input  wire       sfx_go,
    input  wire [3:0] sfx_id,
    input  wire       sfx_en,
    input  wire       bgm_en,
    input  wire       bgm_mute,
    output reg        piezo
);
    function [19:0] HALF;
        input [4:0] nt;
        case (nt)
            5'd1:  HALF = CLK_HZ / 523;
            5'd2:  HALF = CLK_HZ / 587;
            5'd3:  HALF = CLK_HZ / 659;
            5'd4:  HALF = CLK_HZ / 698;
            5'd5:  HALF = CLK_HZ / 784;
            5'd6:  HALF = CLK_HZ / 880;
            5'd7:  HALF = CLK_HZ / 988;
            5'd8:  HALF = CLK_HZ / 1047;
            5'd9:  HALF = CLK_HZ / 1175;
            5'd10: HALF = CLK_HZ / 1319;
            5'd11: HALF = CLK_HZ / 1397;
            5'd12: HALF = CLK_HZ / 1568;
            5'd13: HALF = CLK_HZ / 1760;
            5'd14: HALF = CLK_HZ / 2093;
            5'd15: HALF = CLK_HZ / 932;
            default: HALF = 0;
        endcase
    endfunction

    localparam [4:0] END = 5'd31, R = 5'd0;
    localparam [4:0] E4 = 5'd3, G4 = 5'd5, A4 = 5'd6, B4 = 5'd7, C5 = 5'd8, D5 = 5'd9, E5 = 5'd10,
                     F5 = 5'd11, G5 = 5'd12, A5 = 5'd13, BB4 = 5'd15;

    function [10:0] SFX_ROM;
        input [5:0] a;
        case (a)
            6'd0:  SFX_ROM = {5'd12, 6'd3};   6'd1:  SFX_ROM = {END, 6'd0};
            6'd2:  SFX_ROM = {5'd8, 6'd15};   6'd3:  SFX_ROM = {END, 6'd0};
            6'd4:  SFX_ROM = {5'd14, 6'd40};  6'd5:  SFX_ROM = {END, 6'd0};
            6'd6:  SFX_ROM = {5'd10, 6'd8};   6'd7:  SFX_ROM = {5'd12, 6'd8};
            6'd8:  SFX_ROM = {5'd14, 6'd15};  6'd9:  SFX_ROM = {END, 6'd0};
            6'd10: SFX_ROM = {5'd1, 6'd15};   6'd11: SFX_ROM = {R, 6'd4};
            6'd12: SFX_ROM = {5'd1, 6'd25};   6'd13: SFX_ROM = {END, 6'd0};
            6'd14: SFX_ROM = {5'd13, 6'd8};   6'd15: SFX_ROM = {R, 6'd5};
            6'd16: SFX_ROM = {5'd13, 6'd8};   6'd17: SFX_ROM = {END, 6'd0};
            6'd18: SFX_ROM = {5'd8, 6'd10};   6'd19: SFX_ROM = {5'd10, 6'd10};
            6'd20: SFX_ROM = {5'd12, 6'd10};  6'd21: SFX_ROM = {5'd14, 6'd30};
            6'd22: SFX_ROM = {END, 6'd0};
            6'd23: SFX_ROM = {5'd5, 6'd15};   6'd24: SFX_ROM = {5'd3, 6'd15};
            6'd25: SFX_ROM = {5'd1, 6'd40};   6'd26: SFX_ROM = {END, 6'd0};
            6'd27: SFX_ROM = {5'd8, 6'd8};    6'd28: SFX_ROM = {5'd10, 6'd8};
            6'd29: SFX_ROM = {5'd12, 6'd8};   6'd30: SFX_ROM = {5'd14, 6'd8};
            6'd31: SFX_ROM = {5'd12, 6'd8};   6'd32: SFX_ROM = {5'd14, 6'd30};
            6'd33: SFX_ROM = {END, 6'd0};
            default: SFX_ROM = {END, 6'd0};
        endcase
    endfunction

    function [5:0] SFX_START;
        input [3:0] id;
        case (id)
            4'd0: SFX_START = 6'd0;   4'd1: SFX_START = 6'd2;   4'd2: SFX_START = 6'd4;
            4'd3: SFX_START = 6'd6;   4'd4: SFX_START = 6'd10;  4'd5: SFX_START = 6'd14;
            4'd6: SFX_START = 6'd18;  4'd7: SFX_START = 6'd23;  default: SFX_START = 6'd27;
        endcase
    endfunction

    function [10:0] BGM_PART;
        input [5:0] a;
        case (a)
            6'd0:  BGM_PART = {E5, 6'd15}; 6'd1:  BGM_PART = {E5, 6'd15}; 6'd2:  BGM_PART = {R,  6'd15};
            6'd3:  BGM_PART = {E5, 6'd15}; 6'd4:  BGM_PART = {R,  6'd15}; 6'd5:  BGM_PART = {C5, 6'd15};
            6'd6:  BGM_PART = {E5, 6'd30};
            6'd7:  BGM_PART = {G5, 6'd30}; 6'd8:  BGM_PART = {R,  6'd30}; 6'd9:  BGM_PART = {G4, 6'd30};
            6'd10: BGM_PART = {R,  6'd30};
            6'd11: BGM_PART = {C5, 6'd30}; 6'd12: BGM_PART = {R,  6'd15}; 6'd13: BGM_PART = {G4, 6'd30};
            6'd14: BGM_PART = {R,  6'd15}; 6'd15: BGM_PART = {E4, 6'd30};
            6'd16: BGM_PART = {R,  6'd15}; 6'd17: BGM_PART = {A4, 6'd30}; 6'd18: BGM_PART = {B4, 6'd30};
            6'd19: BGM_PART = {BB4,6'd15}; 6'd20: BGM_PART = {A4, 6'd30};
            6'd21: BGM_PART = {G4, 6'd20}; 6'd22: BGM_PART = {E5, 6'd20}; 6'd23: BGM_PART = {G5, 6'd20};
            6'd24: BGM_PART = {A5, 6'd30}; 6'd25: BGM_PART = {F5, 6'd15}; 6'd26: BGM_PART = {G5, 6'd15};
            6'd27: BGM_PART = {R,  6'd15}; 6'd28: BGM_PART = {E5, 6'd30}; 6'd29: BGM_PART = {C5, 6'd15};
            6'd30: BGM_PART = {D5, 6'd15}; 6'd31: BGM_PART = {B4, 6'd30}; 6'd32: BGM_PART = {R,  6'd15};
            default: BGM_PART = {END, 6'd0};
        endcase
    endfunction
    wire [5:0]  bgm_addr;
    reg  [5:0]  bgm_ptr;
    assign bgm_addr = (bgm_ptr >= 6'd33 && bgm_ptr <= 6'd54) ? bgm_ptr - 6'd22 :
                      (bgm_ptr >= 6'd55) ? 6'd63 : bgm_ptr;
    wire [10:0] bgm_ent = BGM_PART(bgm_addr);

    localparam S_IDLE = 2'd0, S_PRE = 2'd1, S_PLAY = 2'd2, S_POST = 2'd3;
    reg  [1:0] ss;
    reg  [5:0] sfx_ptr, sfx_left;
    reg  [4:0] sfx_note;
    reg  [4:0] gap_t;
    reg  [5:0] bgm_left;
    reg  [4:0] bgm_note;
    wire       bgm_on = bgm_en && !bgm_mute;
    wire [10:0] ent = SFX_ROM(sfx_ptr);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            ss <= S_IDLE; sfx_ptr <= 0; sfx_left <= 0; sfx_note <= 0; gap_t <= 0;
            bgm_ptr <= 0; bgm_left <= 0; bgm_note <= 0;
        end else begin
            if (sfx_go && (sfx_en || sfx_id == 4'd5)) begin
                sfx_ptr <= SFX_START(sfx_id); sfx_left <= 0; sfx_note <= 0;
                if (ss == S_IDLE && bgm_on) begin ss <= S_PRE; gap_t <= 0; end
                else if (ss != S_PRE) ss <= S_PLAY;
            end else if (tick_10ms) begin
                case (ss)
                    S_PRE:  if (gap_t == 5'd19) ss <= S_PLAY; else gap_t <= gap_t + 1'b1;
                    S_PLAY: if (sfx_left == 0) begin
                                if (ent[10:6] == END) begin
                                    sfx_note <= 0;
                                    if (bgm_on) begin ss <= S_POST; gap_t <= 0; end
                                    else ss <= S_IDLE;
                                end else begin
                                    sfx_note <= ent[10:6];
                                    sfx_left <= ent[5:0] - 1'b1;
                                    sfx_ptr  <= sfx_ptr + 1'b1;
                                end
                            end else sfx_left <= sfx_left - 1'b1;
                    S_POST: if (gap_t == 5'd19) ss <= S_IDLE; else gap_t <= gap_t + 1'b1;
                    default: ;
                endcase
            end

            if (tick_10ms && bgm_on && ss == S_IDLE) begin
                if (bgm_left == 0) begin
                    if (bgm_ent[10:6] == END) begin bgm_ptr <= 0; bgm_note <= 0; end
                    else begin
                        bgm_note <= bgm_ent[10:6];
                        bgm_left <= bgm_ent[5:0] - 1'b1;
                        bgm_ptr  <= bgm_ptr + 1'b1;
                    end
                end else bgm_left <= bgm_left - 1'b1;
            end
        end
    end

    wire [4:0]  note_now = (ss == S_PLAY) ? sfx_note :
                           (ss == S_IDLE && bgm_on && bgm_left >= 6'd2) ? bgm_note : 5'd0;
    wire [19:0] half     = HALF(note_now);
    reg  [19:0] tcnt;

    always @(posedge clk or posedge rst) begin
        if (rst) begin tcnt <= 0; piezo <= 1'b0; end
        else if (note_now == 0 || half == 0) begin tcnt <= 0; piezo <= 1'b0; end
        else if (tcnt >= half - 1) begin tcnt <= 0; piezo <= ~piezo; end
        else tcnt <= tcnt + 1'b1;
    end
endmodule
