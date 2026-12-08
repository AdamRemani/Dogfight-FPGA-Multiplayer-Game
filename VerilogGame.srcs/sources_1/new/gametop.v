`timescale 1ns / 1ps

module gametop(
    //Game top inputs are FPGA pins
    input clk,
    input rst,
    input [4:0] btn,
    //Game top outputs are sent to FPGA pins
    output[3:0] pix_r, pix_g, pix_b,
    output hsync,
    output vsync,
     input PS2_CLK,
     input PS2_DATA
    );
    
    import game_types::*;
    
    wire game_object_t objects [0:block_num-1];
    wire [4:0] keys;
    //Internal Wires
    wire pixclk;
    wire frame_tick;
    wire [3:0] draw_r, draw_g, draw_b;
    wire [10:0] curr_x, curr_y;

    game_logic game_logic_inst(
        .clk(pixclk),
        .rst(rst),
        .frame_tick(frame_tick),
        .btn(keys | btn),
        .objects(objects)
    );


   //106.4Mhz clock
      clk_wiz_0 inst
  (
  // Clock out ports  
  .clk_out1(pixclk),
 // Clock in ports
  .clk_in1(clk)
  );
    
    vga vga_inst(
     .clk(pixclk),
     .rst(rst),
     .draw_r(draw_r),
     .draw_g(draw_g),
     .draw_b(draw_b),
     .pix_r(pix_r),
     .pix_g(pix_g),
     .pix_b(pix_b),
     .hsync(hsync),
     .vsync(vsync),
     .curr_x(curr_x),
     .curr_y(curr_y),
     .frame_tick(frame_tick)
    );
    
    drawcon drawcon_inst(
        .clk(pixclk),
        .curr_x(curr_x),
        .curr_y(curr_y),
        .draw_r(draw_r),
        .draw_g(draw_g),
        .draw_b(draw_b),
        .objects(objects)
    );
    
    keyboard keyboard_inst(
        .clk(pixclk),
        .rst(rst),
        .PS2_CLK(PS2_CLK),
        .PS2_DATA(PS2_DATA),
        .keys(keys)
    
    );
    
    
    
endmodule
