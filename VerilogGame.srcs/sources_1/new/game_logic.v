`timescale 1ns / 1ps

module game_logic(
     input clk,
     input rst, 
     input frame_tick,
     input [4:0] btn,
     output game_types::game_object_t objects [0:game_types::block_num-1]
    );
    
    import game_types::*;
    
    logic [10:0] player_x, player_y;
    
     //Game objects
     //Update objects when inputs change 
     always_comb begin
        //Player
        objects[0] = '{
        x: player_x, 
        y: player_y,
        width: player_width,
        height: player_height,
        colour: 12'b0100_0000_0000
        };
        
        //Obstacle 
        objects[1] = '{
        x: 11'd400, 
        y: 11'd280,
        width: 11'd40,
        height: 11'd40,
        colour: 12'b0000_0100_0000
        };
     end
        
     //Game parameters
     localparam speed = 11'd4;
     localparam screen_width = 11'd1440;
     localparam screen_height = 11'd900;
     localparam player_height = 11'd50;
     localparam player_width = 11'd50;

     
        
    //whilst frame_tick (60Hz) update location and that passes into drawcon
    always@(posedge clk) begin
        if(!rst) begin
            player_x <= 11'd100;
            player_y <= 11'd100;
        end
        else if (frame_tick) begin
        
        // Vertical movement
        if (btn[1] && player_y >= speed) begin
            player_y <= player_y - speed;
        end else if (btn[4] && player_y <= (screen_height - player_height - speed)) begin
            player_y <= player_y + speed;
        end
        
        // Horizontal movement
        if (btn[2] && player_x >= speed) begin
            player_x <= player_x - speed;
        end else if (btn[3] && player_x <= (screen_width - player_width - speed))
            player_x <= player_x + speed;
            end
        
        end
endmodule
