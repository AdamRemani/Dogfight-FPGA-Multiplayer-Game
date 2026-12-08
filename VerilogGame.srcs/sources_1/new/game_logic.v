`timescale 1ns / 1ps

module game_logic(
     input clk,
     input rst, 
     input frame_tick,
     input [4:0] btn,
     output reg [10:0] player_x, player_y //Create x and y coords of a block
    );
        
     //Speed of movement
     localparam speed = 11'd4;   
        
    //whilst frame_tick (60Hz) update location and that passes into drawcon
    always@(posedge clk) begin
        if(!rst) begin
            player_x <= 11'd100;
            player_y <= 11'd100;
        end
        else if (frame_tick) begin
        
        
        // Vertical movement
        if (btn[1]) begin
            player_y <= player_y - speed;
        end else if (btn[4]) begin
            player_y <= player_y + speed;
        end
        
        // Horizontal movement
        if (btn[2]) begin
            player_x <= player_x - speed;
        end else if (btn[3])
            player_x <= player_x + speed;
            end
        
        end
endmodule
