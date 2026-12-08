`timescale 1ns / 1ps

module gametop(
    //Game top inputs are FPGA pins
    input clk,
    input rst,
    input [4:0] btn,
    //Game top outputs are sent to FPGA pins
    output[3:0] pix_r, pix_g, pix_b,
    output hsync,
    output vsync
    );
    
    //Internal Wires
    wire pixclk;
    wire frame_tick;
    wire [10:0] player_x, player_y;
    wire [3:0] draw_r, draw_g, draw_b;
    wire [10:0] curr_x, curr_y;
    wire [10:0] player_width, player_height;

    game_logic game_logic_inst(
        .clk(pixclk),
        .rst(rst),
        .frame_tick(frame_tick),
        .player_x(player_x),
        .player_y(player_y),
        .btn(btn),
        .player_width(player_width),
        .player_height(player_height)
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
        .curr_x(curr_x),
        .curr_y(curr_y),
        .draw_r(draw_r),
        .draw_g(draw_g),
        .draw_b(draw_b),
        .player_x(player_x),
        .player_y(player_y),
        .player_width(player_width),
        .player_height(player_height)
    );
    
endmodule
