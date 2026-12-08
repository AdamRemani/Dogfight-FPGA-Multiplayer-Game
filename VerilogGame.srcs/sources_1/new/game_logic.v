`timescale 1ns / 1ps

module game_logic(
     input clk,
     input rst, 
     input frame_tick,
     input [4:0] btn,
     output game_types::game_object_t objects [0:game_types::block_num-1]
    );
    
    import game_types::*;
    
    
     //Game parameters
     localparam speed = 11'd4;
     localparam screen_width = 11'd1440;
     localparam screen_height = 11'd900;
     localparam player_height = 11'd100;
     localparam player_width = 11'd100;
   
    logic player_flipped;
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
        colour: 12'b0100_0000_0000,
        sprite_id: 4'd1,
        flipped: player_flipped
        };
        
        //Obstacle 1
        //objects[1] = '{
        //x: 11'd400, 
        //y: 11'd280,
        //width: 11'd100,
        //height: 11'd100,
        //colour: 12'b0000_0100_0000,
        //sprite_id: 4'd1
        //};
        
        //Obstacle 2
        //objects[2] = '{
        //x: 11'd600, 
        //y: 11'd700,
       // width: 11'd40,
        //height: 11'd40,
        //colour: 12'b0000_0100_0000,
        //sprite_id: 4'd0
        //};  
     end
    
     //Detects collision between two objects using AABB
     function collision(
        input game_object_t a,
        input game_object_t b
     );
       
       collision = ((a.x + a.width > b.x) &&
                    (a.x < b.x + b.width) &&
                    (a.y + a.height > b.y) &&
                    (a.y < b.y + b.height));
     endfunction
     
     //Iterates through all objects and determines if corresponding objects collide
     function check_collision(
        input game_object_t temp
     );   
     check_collision = 0;
     for (int i = 1; i < block_num; i++) begin
            if (collision(temp,objects[i])) begin
                check_collision = 1;
        end
     end     
endfunction
        
    //whilst frame_tick (60Hz) update location and that passes into drawcon
    game_object_t temp; // temp variable for collisions
    always@(posedge clk) begin
        if(!rst) begin
            player_x <= 11'd100;
            player_y <= 11'd100;
            player_flipped <= 1'b0;
        end
        else if (frame_tick) begin
        
        temp = objects[0];
        
        
        // Vertical movement
        //Update temp object, if object collides, prevent move
        if (btn[1] && player_y >= speed) begin
            temp.y = player_y - speed;
        
            if (!check_collision(temp)) begin
                player_y <= player_y - speed;
            end
        end
     
         else if (btn[4] && player_y <= (screen_height - player_height - speed)) begin
            temp.y = player_y + speed;
            
           if (!check_collision(temp)) begin
                player_y <= player_y + speed;
            end
        end
        
        // Horizontal movement
        if (btn[2] && player_x >= speed) begin
            player_flipped <= 1'b1;
            temp.x = player_x - speed;
            
            if (!check_collision(temp)) begin
                player_x <= player_x - speed;
            end
        end 
        
        else if (btn[3] && player_x <= (screen_width - player_width - speed)) begin
            temp.x = player_x + speed;
            player_flipped <= 1'b0;
            
            if (!check_collision(temp)) begin
                player_x <= player_x + speed;
            end            
        end
    end
 end       
        
endmodule
