/**
 
-----------------------------------------------------
 Authors of this Game of Life Verilog implementation:

 Ananya Sharma
 Vishweswar Eswaran 

 Target Device: Artix - 7 BASYS 3 Board
 PMOD JA pins drive the MAX7219 8x8 LED Matrix (SPI)
----------------------------------------------------

**/

// ------------------------------------------------------------------
// 1. TOP MODULE
// ------------------------------------------------------------------
module gol(
    input clk,          
    input [15:0] sw,    
    output [15:0] led,  
    output [2:0] JA     
);

    // Controls
    wire reset    = sw[15]; // SW15: UP to hold reset and load seed, DOWN to play
    wire seed_sel = sw[1];  // SW1:  UP for Center Square, DOWN for Glider
    wire rule     = sw[0];  // SW0:  UP for Kanian, DOWN for Darwin

    wire [7:0] current_r0, current_r1, current_r2, current_r3, current_r4, current_r5, current_r6, current_r7;
    wire [7:0] next_r0, next_r1, next_r2, next_r3, next_r4, next_r5, next_r6, next_r7;
    wire gen_tick; 

    // Debug LEDs
    assign led[15] = reset;
    assign led[1]  = seed_sel;
    assign led[0]  = rule;
    assign led[14:2] = 13'b0;

    control_fsm clock_divider (
        .clk(clk),
        .reset(reset),
        .gen_tick(gen_tick)
    );

    // Pass the new seed_sel wire into the fabric
    matrix_fabric memory (
        .clk(clk),
        .reset(reset),
        .enable(gen_tick), 
        .seed_sel(seed_sel), 
        .rin_0(next_r0), .rin_1(next_r1), .rin_2(next_r2), .rin_3(next_r3),
        .rin_4(next_r4), .rin_5(next_r5), .rin_6(next_r6), .rin_7(next_r7),
        .rout_0(current_r0), .rout_1(current_r1), .rout_2(current_r2), .rout_3(current_r3),
        .rout_4(current_r4), .rout_5(current_r5), .rout_6(current_r6), .rout_7(current_r7)
    );

    updater logic_core (
        .rule(rule),
        .rin_0(current_r0), .rin_1(current_r1), .rin_2(current_r2), .rin_3(current_r3),
        .rin_4(current_r4), .rin_5(current_r5), .rin_6(current_r6), .rin_7(current_r7),
        .rout_0(next_r0), .rout_1(next_r1), .rout_2(next_r2), .rout_3(next_r3),
        .rout_4(next_r4), .rout_5(next_r5), .rout_6(next_r6), .rout_7(next_r7)
    );

    max7219_interface display (
        .clk(clk),
        .reset(reset),
        .r0(current_r0), .r1(current_r1), .r2(current_r2), .r3(current_r3),
        .r4(current_r4), .r5(current_r5), .r6(current_r6), .r7(current_r7),
        .cs(JA[1]), .sclk(JA[2]), .din(JA[0])
    );

endmodule

// ------------------------------------------------------------------
// 2. TIMING CONTROL (4 Hz Generator)
// ------------------------------------------------------------------
module control_fsm (
    input clk,
    input reset,
    output reg gen_tick
);
    reg [24:0] counter;

    always @(posedge clk) begin
        if (reset) begin
            counter <= 0;
            gen_tick <= 0;
        end else begin
            if (counter == 25_000_000) begin
                counter <= 0;
                gen_tick <= 1;
            end else begin
                counter <= counter + 1;
                gen_tick <= 0;
            end
        end
    end
endmodule

// ------------------------------------------------------------------
// 3. MATRIX FABRIC (Grid Memory)
// ------------------------------------------------------------------
module matrix_fabric (
    input clk, 
    input reset, 
    input enable,
    input seed_sel, // NEW: Selects which seed to load

    input  [7:0] rin_0, input  [7:0] rin_1, input  [7:0] rin_2, input  [7:0] rin_3,
    input  [7:0] rin_4, input  [7:0] rin_5, input  [7:0] rin_6, input  [7:0] rin_7,

    output [7:0] rout_0, output [7:0] rout_1, output [7:0] rout_2, output [7:0] rout_3,
    output [7:0] rout_4, output [7:0] rout_5, output [7:0] rout_6, output [7:0] rout_7
);

    // Seed 0: Darwinian Glider (Travels endlessly on an 8x8 torus)
    localparam [63:0] SEED_GLIDER = 64'h0000_001C_0408_0000; 
    
    // Seed 1: Kanian 2x2 Center Square (Heartbeat)
    localparam [63:0] SEED_SQUARE = 64'h0000_0018_1800_0000;

    // Multiplex the active seed based on the switch
    wire [63:0] active_seed = seed_sel ? SEED_SQUARE : SEED_GLIDER;

    reg [7:0] r0, r1, r2, r3, r4, r5, r6, r7;

    always @(posedge clk) begin
        if (reset) begin
            // Load the chosen seed into the registers
            r0 <= active_seed[7:0];   r1 <= active_seed[15:8];  
            r2 <= active_seed[23:16]; r3 <= active_seed[31:24];
            r4 <= active_seed[39:32]; r5 <= active_seed[47:40]; 
            r6 <= active_seed[55:48]; r7 <= active_seed[63:56];
        end else if (enable) begin 
            // Update grid continuously
            r0 <= rin_0; r1 <= rin_1; r2 <= rin_2; r3 <= rin_3;
            r4 <= rin_4; r5 <= rin_5; r6 <= rin_6; r7 <= rin_7;
        end
    end

    assign rout_0 = r0; assign rout_1 = r1; assign rout_2 = r2; assign rout_3 = r3;
    assign rout_4 = r4; assign rout_5 = r5; assign rout_6 = r6; assign rout_7 = r7;
endmodule

module max7219_interface (
    input clk,          
    input reset,        
    input [7:0] r0, r1, r2, r3, r4, r5, r6, r7, 

    output reg cs,      
    output reg sclk,    
    output reg din      
);

    reg [15:0] shift_reg;
    reg [3:0]  bit_cnt;   
    reg [3:0]  row_cnt;   
    reg [1:0]  state;
    reg [6:0]  clk_div;   

    localparam IDLE  = 2'b00;
    localparam SHIFT = 2'b01;
    localparam LATCH = 2'b10;

    always @(posedge clk) begin
        if (reset) begin
            state    <= IDLE;
            cs       <= 1'b1;
            sclk     <= 1'b0;
            din      <= 1'b0;
            bit_cnt  <= 4'd0;
            row_cnt  <= 4'd0; 
            clk_div  <= 7'd0;
            shift_reg <= 16'h0;
        end else begin
            case (state)
                IDLE: begin
                    cs <= 1'b1;
                    sclk <= 1'b0;
                    clk_div <= 7'd0;
                    bit_cnt <= 4'd0;
                    
                    case(row_cnt)
                        4'd0: shift_reg <= 16'h0C01; // Exit Shutdown
                        4'd1: shift_reg <= 16'h0B07; // Scan Limit (All rows)
                        4'd2: shift_reg <= 16'h0A01; // Intensity (Low)
                        4'd3: shift_reg <= 16'h0F00; // Display Test OFF
                        
                        4'd4: shift_reg <= {4'h0, 4'h1, r0};
                        4'd5: shift_reg <= {4'h0, 4'h2, r1};
                        4'd6: shift_reg <= {4'h0, 4'h3, r2};
                        4'd7: shift_reg <= {4'h0, 4'h4, r3};
                        4'd8: shift_reg <= {4'h0, 4'h5, r4};
                        4'd9: shift_reg <= {4'h0, 4'h6, r5};
                        4'd10: shift_reg <= {4'h0, 4'h7, r6};
                        4'd11: shift_reg <= {4'h0, 4'h8, r7};
                        default: shift_reg <= 16'h0000;
                    endcase
                    state <= SHIFT;
                end

                SHIFT: begin
                    clk_div <= clk_div + 1'b1;
                    
                    // 4-Phase SPI Clock Generation ensuring setup/hold times
                    if (clk_div == 7'd25) begin
                        cs <= 1'b0;
                        din <= shift_reg[15 - bit_cnt]; // Phase 1: Set Data
                    end else if (clk_div == 7'd50) begin
                        sclk <= 1'b1;                   // Phase 2: Rising Edge (Sample)
                    end else if (clk_div == 7'd75) begin
                        sclk <= 1'b0;                   // Phase 3: Falling Edge
                    end else if (clk_div == 7'd99) begin
                        clk_div <= 7'd0;                // Phase 4: Shift to next bit
                        if (bit_cnt == 4'd15) begin
                            state <= LATCH;
                        end else begin
                            bit_cnt <= bit_cnt + 1'b1;
                        end
                    end
                end

                LATCH: begin
                    clk_div <= clk_div + 1'b1;
                    if (clk_div == 7'd50) begin
                        cs <= 1'b1; // Latch Data into MAX7219
                        if (row_cnt == 4'd11) row_cnt <= 4'd4; // Loop back to grid data
                        else row_cnt <= row_cnt + 1'b1;
                        state <= IDLE;
                    end
                end
            endcase
        end
    end
endmodule

// ------------------------------------------------------------------
// 5. COMBINATIONAL LOGIC CORE 
// ------------------------------------------------------------------
module updater (
    input rule,
    input [7:0] rin_0, input [7:0] rin_1, input [7:0] rin_2, input [7:0] rin_3,
    input [7:0] rin_4, input [7:0] rin_5, input [7:0] rin_6, input [7:0] rin_7,
    output [7:0] rout_0, output [7:0] rout_1, output [7:0] rout_2, output [7:0] rout_3,
    output [7:0] rout_4, output [7:0] rout_5, output [7:0] rout_6, output [7:0] rout_7
);

    wire g00, g01, g02, g03, g04, g05, g06, g07;
    wire g10, g11, g12, g13, g14, g15, g16, g17;
    wire g20, g21, g22, g23, g24, g25, g26, g27;
    wire g30, g31, g32, g33, g34, g35, g36, g37;
    wire g40, g41, g42, g43, g44, g45, g46, g47;
    wire g50, g51, g52, g53, g54, g55, g56, g57;
    wire g60, g61, g62, g63, g64, g65, g66, g67;
    wire g70, g71, g72, g73, g74, g75, g76, g77;

    assign {g07, g06, g05, g04, g03, g02, g01, g00} = rin_0;
    assign {g17, g16, g15, g14, g13, g12, g11, g10} = rin_1;
    assign {g27, g26, g25, g24, g23, g22, g21, g20} = rin_2;
    assign {g37, g36, g35, g34, g33, g32, g31, g30} = rin_3;
    assign {g47, g46, g45, g44, g43, g42, g41, g40} = rin_4;
    assign {g57, g56, g55, g54, g53, g52, g51, g50} = rin_5;
    assign {g67, g66, g65, g64, g63, g62, g61, g60} = rin_6;
    assign {g77, g76, g75, g74, g73, g72, g71, g70} = rin_7;

    // Row 0
    cell_processor cp00 ({g77,g70,g71,g07,g01,g17,g10,g11}, g00, rule, rout_0[0]);
    cell_processor cp01 ({g70,g71,g72,g00,g02,g10,g11,g12}, g01, rule, rout_0[1]);
    cell_processor cp02 ({g71,g72,g73,g01,g03,g11,g12,g13}, g02, rule, rout_0[2]);
    cell_processor cp03 ({g72,g73,g74,g02,g04,g12,g13,g14}, g03, rule, rout_0[3]);
    cell_processor cp04 ({g73,g74,g75,g03,g05,g13,g14,g15}, g04, rule, rout_0[4]);
    cell_processor cp05 ({g74,g75,g76,g04,g06,g14,g15,g16}, g05, rule, rout_0[5]);
    cell_processor cp06 ({g75,g76,g77,g05,g07,g15,g16,g17}, g06, rule, rout_0[6]);
    cell_processor cp07 ({g76,g77,g70,g06,g00,g16,g17,g10}, g07, rule, rout_0[7]);

    // Row 1
    cell_processor cp10 ({g07,g00,g01,g17,g11,g27,g20,g21}, g10, rule, rout_1[0]);
    cell_processor cp11 ({g00,g01,g02,g10,g12,g20,g21,g22}, g11, rule, rout_1[1]);
    cell_processor cp12 ({g01,g02,g03,g11,g13,g21,g22,g23}, g12, rule, rout_1[2]);
    cell_processor cp13 ({g02,g03,g04,g12,g14,g22,g23,g24}, g13, rule, rout_1[3]);
    cell_processor cp14 ({g03,g04,g05,g13,g15,g23,g24,g25}, g14, rule, rout_1[4]);
    cell_processor cp15 ({g04,g05,g06,g14,g16,g24,g25,g26}, g15, rule, rout_1[5]);
    cell_processor cp16 ({g05,g06,g07,g15,g17,g25,g26,g27}, g16, rule, rout_1[6]);
    cell_processor cp17 ({g06,g07,g00,g16,g10,g26,g27,g20}, g17, rule, rout_1[7]);

    // Row 2
    cell_processor cp20 ({g17,g10,g11,g27,g21,g37,g30,g31}, g20, rule, rout_2[0]);
    cell_processor cp21 ({g10,g11,g12,g20,g22,g30,g31,g32}, g21, rule, rout_2[1]);
    cell_processor cp22 ({g11,g12,g13,g21,g23,g31,g32,g33}, g22, rule, rout_2[2]);
    cell_processor cp23 ({g12,g13,g14,g22,g24,g32,g33,g34}, g23, rule, rout_2[3]);
    cell_processor cp24 ({g13,g14,g15,g23,g25,g33,g34,g35}, g24, rule, rout_2[4]);
    cell_processor cp25 ({g14,g15,g16,g24,g26,g34,g35,g36}, g25, rule, rout_2[5]);
    cell_processor cp26 ({g15,g16,g17,g25,g27,g35,g36,g37}, g26, rule, rout_2[6]);
    cell_processor cp27 ({g16,g17,g10,g26,g20,g36,g37,g30}, g27, rule, rout_2[7]);

    // Row 3
    cell_processor cp30 ({g27,g20,g21,g37,g31,g47,g40,g41}, g30, rule, rout_3[0]);
    cell_processor cp31 ({g20,g21,g22,g30,g32,g40,g41,g42}, g31, rule, rout_3[1]);
    cell_processor cp32 ({g21,g22,g23,g31,g33,g41,g42,g43}, g32, rule, rout_3[2]);
    cell_processor cp33 ({g22,g23,g24,g32,g34,g42,g43,g44}, g33, rule, rout_3[3]);
    cell_processor cp34 ({g23,g24,g25,g33,g35,g43,g44,g45}, g34, rule, rout_3[4]);
    cell_processor cp35 ({g24,g25,g26,g34,g36,g44,g45,g46}, g35, rule, rout_3[5]);
    cell_processor cp36 ({g25,g26,g27,g35,g37,g45,g46,g47}, g36, rule, rout_3[6]);
    cell_processor cp37 ({g26,g27,g20,g36,g30,g46,g47,g40}, g37, rule, rout_3[7]);

    // Row 4
    cell_processor cp40 ({g37,g30,g31,g47,g41,g57,g50,g51}, g40, rule, rout_4[0]);
    cell_processor cp41 ({g30,g31,g32,g40,g42,g50,g51,g52}, g41, rule, rout_4[1]);
    cell_processor cp42 ({g31,g32,g33,g41,g43,g51,g52,g53}, g42, rule, rout_4[2]);
    cell_processor cp43 ({g32,g33,g34,g42,g44,g52,g53,g54}, g43, rule, rout_4[3]);
    cell_processor cp44 ({g33,g34,g35,g43,g45,g53,g54,g55}, g44, rule, rout_4[4]);
    cell_processor cp45 ({g34,g35,g36,g44,g46,g54,g55,g56}, g45, rule, rout_4[5]);
    cell_processor cp46 ({g35,g36,g37,g45,g47,g55,g56,g57}, g46, rule, rout_4[6]);
    cell_processor cp47 ({g36,g37,g30,g46,g40,g56,g57,g50}, g47, rule, rout_4[7]);

    // Row 5
    cell_processor cp50 ({g47,g40,g41,g57,g51,g67,g60,g61}, g50, rule, rout_5[0]);
    cell_processor cp51 ({g40,g41,g42,g50,g52,g60,g61,g62}, g51, rule, rout_5[1]);
    cell_processor cp52 ({g41,g42,g43,g51,g53,g61,g62,g63}, g52, rule, rout_5[2]);
    cell_processor cp53 ({g42,g43,g44,g52,g54,g62,g63,g64}, g53, rule, rout_5[3]);
    cell_processor cp54 ({g43,g44,g45,g53,g55,g63,g64,g65}, g54, rule, rout_5[4]);
    cell_processor cp55 ({g44,g45,g46,g54,g56,g64,g65,g66}, g55, rule, rout_5[5]);
    cell_processor cp56 ({g45,g46,g47,g55,g57,g65,g66,g67}, g56, rule, rout_5[6]);
    cell_processor cp57 ({g46,g47,g40,g56,g50,g66,g67,g60}, g57, rule, rout_5[7]);

    // Row 6
    cell_processor cp60 ({g57,g50,g51,g67,g61,g77,g70,g71}, g60, rule, rout_6[0]);
    cell_processor cp61 ({g50,g51,g52,g60,g62,g70,g71,g72}, g61, rule, rout_6[1]);
    cell_processor cp62 ({g51,g52,g53,g61,g63,g71,g72,g73}, g62, rule, rout_6[2]);
    cell_processor cp63 ({g52,g53,g54,g62,g64,g72,g73,g74}, g63, rule, rout_6[3]);
    cell_processor cp64 ({g53,g54,g55,g63,g65,g73,g74,g75}, g64, rule, rout_6[4]);
    cell_processor cp65 ({g54,g55,g56,g64,g66,g74,g75,g76}, g65, rule, rout_6[5]);
    cell_processor cp66 ({g55,g56,g57,g65,g67,g75,g76,g77}, g66, rule, rout_6[6]);
    cell_processor cp67 ({g56,g57,g50,g66,g60,g76,g77,g70}, g67, rule, rout_6[7]);

    // Row 7
    cell_processor cp70 ({g67,g60,g61,g77,g71,g07,g00,g01}, g70, rule, rout_7[0]);
    cell_processor cp71 ({g60,g61,g62,g70,g72,g00,g01,g02}, g71, rule, rout_7[1]);
    cell_processor cp72 ({g61,g62,g63,g71,g73,g01,g02,g03}, g72, rule, rout_7[2]);
    cell_processor cp73 ({g62,g63,g64,g72,g74,g02,g03,g04}, g73, rule, rout_7[3]);
    cell_processor cp74 ({g63,g64,g65,g73,g75,g03,g04,g05}, g74, rule, rout_7[4]);
    cell_processor cp75 ({g64,g65,g66,g74,g76,g04,g05,g06}, g75, rule, rout_7[5]);
    cell_processor cp76 ({g65,g66,g67,g75,g77,g05,g06,g07}, g76, rule, rout_7[6]);
    cell_processor cp77 ({g66,g67,g60,g76,g70,g06,g07,g00}, g77, rule, rout_7[7]);

endmodule

// ------------------------------------------------------------------
// 6. SINGLE CELL LOGIC (Your Code)
// ------------------------------------------------------------------
module cell_processor (
    input [7:0] nb,      
    input curr,          
    input rule,          
    output next          
);
    wire [3:0] S = nb[0] + nb[1] + nb[2] + nb[3] + 
                   nb[4] + nb[5] + nb[6] + nb[7];

    wire darwin = (curr) ? (S == 2 || S == 3) : (S == 3);
    wire kanian = curr ^ S[0];

    assign next = (rule == 0) ? darwin : kanian;
endmodule