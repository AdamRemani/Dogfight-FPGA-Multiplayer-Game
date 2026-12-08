`timescale 1ns / 1ps

module game_logic(
     input clk,
     input rst, 
     input frame_tick,
     input [4:0] btn,
     output reg [10:0] player_x, player_y //Create x and y coords of a block
    );
        
    //whilst frame_tick (60Hz) update location and that passes into drawcon
    always@(posedge clk) begin
        if(!rst) begin
            player_x <= 11'd0;
            player_y <= 11'd0;
        end
        else if (frame_tick) begin
            player_x <= player_x + 11'd1;
            end
        end
        
endmodule
