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
     
     //Set up bullet parameters - Player_1
     localparam bullet_num = 10;
     logic [10:0] bullet_x [0:bullet_num-1];
     logic [10:0] bullet_y [0:bullet_num-1];
     logic bullet_flipped [0:bullet_num-1];
     logic bullet_active [0:bullet_num-1];
     localparam bullet_width = 11'd57;
     localparam bullet_height = 11'd39;
     localparam bullet_speed = 11'd20;
     logic [2:0] bullet_cooldown;
     logic fired;

     
    logic player_flipped;
    logic [10:0] player_x, player_y;
    
     //Game objects
     //Update objects when inputs change 
     always_comb begin
        //Player_1
        objects[0] = '{
        x: player_x, 
        y: player_y,
        width: player_width,
        height: player_height,
        colour: 12'b0100_0000_0000,
        sprite_id: 4'd1,
        flipped: player_flipped,
        active: 1'b1
        };
        
        //Player_1 Bullets
        for (int i = 0; i<bullet_num; i++) begin
          objects[i+1] = '{
            x: bullet_x[i],
            y: bullet_y[i],
            width: bullet_width,
            height: bullet_height,
            colour: 12'b0100_0000_0000,
            sprite_id: 4'd2,
            flipped: bullet_flipped[i],
            active: bullet_active[i]
          };    
        end        
        
        //Player_2 B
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
            if (objects[i].active && collision(temp,objects[i])) begin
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
            bullet_cooldown <= 3'd0;
            
        for (int i = 0; i < bullet_num; i++) begin
        bullet_x[i] <= 11'd0;
        bullet_y[i] <= 11'd0;
        bullet_flipped[i] <= 1'b0;
        bullet_active[i] <= 1'b0;
    end       
      end
        else if (frame_tick) begin
        
        temp = objects[0];
        
        // Update cooldown every frame
        if (bullet_cooldown > 3'd0) begin
            bullet_cooldown <= bullet_cooldown - 3'd1;
        end 
        
         fired = 1'b0;
        //Bullet shooting - shoots one bullet per frame 
        if (btn[0]) begin
            for (int i = 0; i < bullet_num; i++) begin
                if(!bullet_active[i] && !fired && bullet_cooldown == 3'd0) begin
                bullet_y[i] <= player_y + 30;
                bullet_active[i] <= 1'b1;
                bullet_flipped[i] <= player_flipped;
                fired = 1'b1;
                bullet_cooldown = 3'd5;
                
                if (player_flipped) begin
                    bullet_x[i] <= player_x;
                end
                else begin
                    bullet_x[i] <= player_x + 50;
                end  
            end
         end
        end
        
        //Active bullets
        for (int i = 0; i < bullet_num; i++) begin
                //Correct bullet overflow
                if(bullet_active[i]) begin
                  if (bullet_x[i] > screen_width - bullet_width) begin
                         bullet_active[i] <= 1'b0;
                  end
                  
                   //Bullet moving left
                    if(bullet_flipped[i]) begin
                        if (bullet_x[i] >= bullet_speed) begin
                             bullet_x[i] <= bullet_x[i] - bullet_speed;
                        end
                        else begin
                        bullet_active[i] <= 1'b0;
                        end
                end
                
                    //Bullet moving right
                    else begin
                    if (bullet_x[i] <= screen_width - bullet_width - bullet_speed) begin
                             bullet_x[i] <= bullet_x[i] + bullet_speed;
                        end
                        else begin
                        bullet_active[i] <= 1'b0;
                    end
                  end
               end
            end
        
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
