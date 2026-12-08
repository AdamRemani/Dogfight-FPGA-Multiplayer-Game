`timescale 1ns / 1ps

package game_types;
    parameter block_num = 3;
    
    typedef struct packed {
        logic [10:0] x;
        logic [10:0] y;
        logic [10:0] width;
        logic [10:0] height;
        logic [11:0] colour;
        logic [3:0] sprite_id;
   } game_object_t;
   
endpackage
