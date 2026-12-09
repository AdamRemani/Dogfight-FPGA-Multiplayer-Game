`timescale 1ns / 1ps
`include "game_types.vh"

module game_logic(
    input clk,
    input rst,
    input frame_tick,
    input [4:0] btn,
    output reg [`BLOCK_NUM*`OBJECT_WIDTH-1:0] objects_bus
);

    reg [`OBJECT_WIDTH-1:0] objects [0:`BLOCK_NUM-1];

    // Game parameters
    localparam speed = 11'd4;
    localparam screen_width = 11'd1440;
    localparam screen_height = 11'd900;
    localparam player_width = 11'd100;
    localparam player_height = 11'd100;

    // Set up bullet parameters - Player 1
    localparam bullet_num = 10;
    localparam bullet_width = 11'd57;
    localparam bullet_height = 11'd39;
    localparam bullet_speed = 11'd20;

    reg [10:0] bullet_x [0:bullet_num-1];
    reg [10:0] bullet_y [0:bullet_num-1];
    reg bullet_flipped [0:bullet_num-1];
    reg bullet_active [0:bullet_num-1];

    reg [2:0] bullet_cooldown;
    reg fired;

    // Player parameters
    localparam player_num = 2;

    reg [10:0] player_x [0:player_num-1];
    reg [10:0] player_y [0:player_num-1];
    reg player_flipped [0:player_num-1];
    reg [1:0] player_angle [0:player_num - 1];

    // Loop variables
    integer i, j, g, k;

    // Temporary object for collisions
    reg [`OBJECT_WIDTH-1:0] temp;


    // Game objects
    // Combine player and bullet attributes
    always @* begin

        // Player 1 + 2
        for (j = 0; j < player_num; j = j+1) begin
            objects[j] = {
                player_angle[j],
                player_x[j],
                player_y[j],
                player_width,
                player_height,
                12'b0100_0000_0000,
                4'd1,
                player_flipped[j],
                1'b1
            };
        end

        // Bullets
        for (i = 0; i < bullet_num; i = i+1) begin
            objects[i+player_num] = {
                2'b00,
                bullet_x[i],
                bullet_y[i],
                bullet_width,
                bullet_height,
                12'b0100_0000_0000,
                4'd2,
                bullet_flipped[i],
                bullet_active[i]
            };
        end
    end


    // Pack objects into output bus
    always @* begin
        for (g = 0; g < `BLOCK_NUM; g = g+1) begin
            objects_bus[g*`OBJECT_WIDTH +: `OBJECT_WIDTH]
                = objects[g];
        end
    end


    // Detects collision between two objects using AABB
    function collision;

        input [`OBJECT_WIDTH-1:0] a;
        input [`OBJECT_WIDTH-1:0] b;

        begin
            collision = (
                (a[`OBJ_X] + a[`OBJ_WIDTH] > b[`OBJ_X]) &&
                (a[`OBJ_X] < b[`OBJ_X] + b[`OBJ_WIDTH]) &&
                (a[`OBJ_Y] + a[`OBJ_HEIGHT] > b[`OBJ_Y]) &&
                (a[`OBJ_Y] < b[`OBJ_Y] + b[`OBJ_HEIGHT])
            );
        end
    endfunction


    // Iterates through all objects and checks collisions
    function check_collision;

        input [`OBJECT_WIDTH-1:0] temp;
        integer c;

        begin
            check_collision = 1'b0;

            for (c = 1; c < `BLOCK_NUM; c = c+1) begin
                if (objects[c][`OBJ_ACTIVE] &&
                    collision(temp, objects[c])) begin

                    check_collision = 1'b1;
                end
            end
        end
    endfunction


    // Update game state on frame_tick (60Hz)
    always @(posedge clk) begin

        if (!rst) begin

            // Player 1
            player_x[0] <= 11'd100;
            player_y[0] <= 11'd100;
            player_flipped[0] <= 1'b0;
            player_angle[0] <= 2'd0;

            // Player 2
            player_x[1] <= 11'd400;
            player_y[1] <= 11'd280;
            player_flipped[1] <= 1'b0;
            player_angle[1] <= 2'd0;


            // Reset bullet cooldown
            bullet_cooldown <= 3'd0;

            // Reset bullets
            for (k = 0; k < bullet_num; k = k+1) begin
                bullet_x[k] <= 11'd0;
                bullet_y[k] <= 11'd0;
                bullet_flipped[k] <= 1'b0;
                bullet_active[k] <= 1'b0;
            end
        end

        else if (frame_tick) begin

            temp = objects[0];

            // Update cooldown every frame
            if (bullet_cooldown > 3'd0) begin
                bullet_cooldown <= bullet_cooldown - 3'd1;
            end

            fired = 1'b0;

            // Bullet shooting
            if (btn[0]) begin
                for (k = 0; k < bullet_num; k = k+1) begin

                    if (!bullet_active[k] &&
                        !fired &&
                        bullet_cooldown == 3'd0) begin

                        bullet_y[k] <= player_y[0] + 30;
                        bullet_active[k] <= 1'b1;
                        bullet_flipped[k] <= player_flipped[0];

                        fired = 1'b1;
                        bullet_cooldown <= 3'd5;

                        if (player_flipped[0]) begin
                            bullet_x[k] <= player_x[0];
                        end
                        else begin
                            bullet_x[k] <= player_x[0] + 50;
                        end
                    end
                end
            end


            // Active bullets
            for (k = 0; k < bullet_num; k = k+1) begin

                if (bullet_active[k]) begin

                    // Correct bullet overflow
                    if (bullet_x[k] >
                        screen_width - bullet_width) begin

                        bullet_active[k] <= 1'b0;
                    end

                    // Bullet moving left
                    else if (bullet_flipped[k]) begin

                        if (bullet_x[k] >= bullet_speed) begin
                            bullet_x[k] <= bullet_x[k] - bullet_speed;
                        end
                        else begin
                            bullet_active[k] <= 1'b0;
                        end
                    end

                    // Bullet moving right
                    else begin

                        if (bullet_x[k] <=
                            screen_width - bullet_width - bullet_speed) begin

                            bullet_x[k] <= bullet_x[k] + bullet_speed;
                        end
                        else begin
                            bullet_active[k] <= 1'b0;
                        end
                    end
                end
            end


            // Vertical movement
            // Update temp object and check for collisions
            case(player_angle[0])
                
                //Facing right 0 degrees
                2'd0: begin
                    if(btn[1] && player_x[0] <= screen_width - player_width - speed) begin
                        temp[`OBJ_X] = player_x[0] + speed; 
                        
                        if (!check_collision(temp)) begin
                            player_x[0] <= player_x[0] + speed;
                        end
                end
                       
               else if (btn[4] && player_x[0] >= speed) begin
                        temp[`OBJ_X] = player_x[0] - speed;

                    if (!check_collision(temp)) begin
                        player_x[0] <= player_x[0] - speed;
                    end 
                end
              end
              
                //Facing down 90 degrees
                2'd1: begin
                    if(btn[1] && player_y[0] <= screen_height - player_height - speed) begin
                        temp[`OBJ_Y] = player_y[0] + speed; 
                        
                        if (!check_collision(temp)) begin
                            player_y[0] <= player_y[0] + speed;
                        end
                end
                       
               else if (btn[4] && player_y[0] >= speed) begin
                        temp[`OBJ_Y] = player_y[0] - speed;

                    if (!check_collision(temp)) begin
                        player_y[0] <= player_y[0] - speed;
                    end 
                end
              end
              
             
              // Facing left (180 degrees)
        2'd2: begin
    
            if (btn[1] && player_x[0] >= speed) begin
    
                temp[`OBJ_X] = player_x[0] - speed;
    
                if (!check_collision(temp)) begin
                    player_x[0] <= player_x[0] - speed;
                end
            end
    
            else if (btn[4] && player_x[0] <=
                     screen_width - player_width - speed) begin
    
                temp[`OBJ_X] = player_x[0] + speed;
    
                if (!check_collision(temp)) begin
                    player_x[0] <= player_x[0] + speed;
                end
            end
        end
    
        // Facing up (270 degrees)
        2'd3: begin
    
            if (btn[1] && player_y[0] >= speed) begin
    
                temp[`OBJ_Y] = player_y[0] - speed;
    
                if (!check_collision(temp)) begin
                    player_y[0] <= player_y[0] - speed;
                end
            end
    
            else if (btn[4] && player_y[0] <=
                     screen_height - player_height - speed) begin
    
                temp[`OBJ_Y] = player_y[0] + speed;
    
                if (!check_collision(temp)) begin
                    player_y[0] <= player_y[0] + speed;
                end
            end
        end     
             
             
          endcase

            // Horizontal movement
            if (btn[2]) begin
                player_angle[0] <= player_angle[0] - 2'd1;
            end

            else if (btn[3]) begin
                player_angle[0] <= player_angle[0] + 2'd1;
    end
end
end
endmodule