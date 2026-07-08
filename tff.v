module traffic_controller(
input clk,
input rst,
input emergency_left,
input emergency_right,
output reg T1_red,
output reg T1_yellow,
output reg T1_green,
output reg T2_red,
output reg T2_yellow,
output reg T2_green,
output reg T1_walk,
output reg T2_walk,
output reg buzzer

);

parameter S0_T1_GREEN   = 3'd0;
parameter S1_T1_YELLOW  = 3'd1;
parameter S2_ALL_RED1   = 3'd2;
parameter S3_T2_GREEN   = 3'd3;
parameter S4_T2_YELLOW  = 3'd4;
parameter S5_ALL_RED2   = 3'd5;
parameter EM_LEFT       = 3'd6;
parameter EM_RIGHT      = 3'd7;

reg [2:0] current_state;
reg [2:0] next_state;

reg [2:0] previous_state;

reg [6:0] timer;
reg [6:0] previous_timer;

always @(posedge clk or posedge rst)
begin

    if(rst)
    begin

        current_state <= S0_T1_GREEN;

        timer <= 0;

        previous_state <= S0_T1_GREEN;

        previous_timer <= 0;

    end

    else
    begin

        if( (emergency_left || emergency_right) &&
            (current_state != EM_LEFT) &&
            (current_state != EM_RIGHT))
        begin

            previous_state <= current_state;
            previous_timer <= timer;
            timer <= 0;

            if(emergency_right)
                current_state <= EM_RIGHT;
            else
                current_state <= EM_LEFT;

        end

        else if(current_state==EM_LEFT)
        begin

            if(timer==9)
            begin
                current_state <= previous_state;
                timer <= previous_timer;
            end

            else
                timer <= timer + 1;

        end

        else if(current_state==EM_RIGHT)
        begin

            if(timer==9)
            begin
                current_state <= previous_state;
                timer <= previous_timer;
            end

            else
                timer <= timer + 1;

        end

        else

        begin

            current_state <= next_state;

            if(next_state != current_state)
                timer <= 0;
            else
                timer <= timer + 1;

        end

    end

end


//////////////////////////////////////////////////////////
// Next State Logic
//////////////////////////////////////////////////////////

always @(*)
begin

    next_state = current_state;

    case(current_state)

    //////////////////////////////////////////////////////
    // T1 GREEN (30 units)
    //////////////////////////////////////////////////////

    S0_T1_GREEN:
    begin
        if(timer == 29)
            next_state = S1_T1_YELLOW;
        else
            next_state = S0_T1_GREEN;
    end

    //////////////////////////////////////////////////////
    // T1 YELLOW (5 units)
    //////////////////////////////////////////////////////

    S1_T1_YELLOW:
    begin
        if(timer == 4)
            next_state = S2_ALL_RED1;
        else
            next_state = S1_T1_YELLOW;
    end

    //////////////////////////////////////////////////////
    // ALL RED (25 units)
    //////////////////////////////////////////////////////

    S2_ALL_RED1:
    begin
        if(timer == 24)
            next_state = S3_T2_GREEN;
        else
            next_state = S2_ALL_RED1;
    end

    //////////////////////////////////////////////////////
    // T2 GREEN (30 units)
    //////////////////////////////////////////////////////

    S3_T2_GREEN:
    begin
        if(timer == 29)
            next_state = S4_T2_YELLOW;
        else
            next_state = S3_T2_GREEN;
    end

    //////////////////////////////////////////////////////
    // T2 YELLOW (5 units)
    //////////////////////////////////////////////////////

    S4_T2_YELLOW:
    begin
        if(timer == 4)
            next_state = S5_ALL_RED2;
        else
            next_state = S4_T2_YELLOW;
    end

    //////////////////////////////////////////////////////
    // ALL RED (25 units)
    //////////////////////////////////////////////////////

    S5_ALL_RED2:
    begin
        if(timer == 24)
            next_state = S0_T1_GREEN;
        else
            next_state = S5_ALL_RED2;
    end

    //////////////////////////////////////////////////////
    // Emergency states
    //////////////////////////////////////////////////////

    EM_LEFT:
    begin
        next_state = EM_LEFT;
    end

    EM_RIGHT:
    begin
        next_state = EM_RIGHT;
    end

    //////////////////////////////////////////////////////
    // Default
    //////////////////////////////////////////////////////

    default:
    begin
        next_state = S0_T1_GREEN;
    end

    endcase

end

//////////////////////////////////////////////////////////
// Output Logic
//////////////////////////////////////////////////////////

always @(*)
begin

    // Default Outputs

    T1_red    = 0;
    T1_yellow = 0;
    T1_green  = 0;

    T2_red    = 0;
    T2_yellow = 0;
    T2_green  = 0;

    T1_walk   = 0;
    T2_walk   = 0;

    buzzer    = 0;

    case(current_state)

    //////////////////////////////////////////////////////
    // T1 GREEN
    //////////////////////////////////////////////////////

    S0_T1_GREEN:
    begin

        T1_green = 1;
        T2_red   = 1;

        T2_walk = 1;

        // Last 5 counts of Red
        if(timer >= 25)
            buzzer = 1;

    end

    //////////////////////////////////////////////////////
    // T1 YELLOW
    //////////////////////////////////////////////////////

    S1_T1_YELLOW:
    begin

        T1_yellow = 1;
        T2_red    = 1;

        T1_walk = 1;
        T2_walk = 1;

        buzzer = 1;

    end

    //////////////////////////////////////////////////////
    // ALL RED
    //////////////////////////////////////////////////////

    S2_ALL_RED1:
    begin

        T1_red = 1;
        T2_red = 1;

        T1_walk = 1;
        T2_walk = 1;

        if(timer >= 20)
            buzzer = 1;

    end

    //////////////////////////////////////////////////////
    // T2 GREEN
    //////////////////////////////////////////////////////

    S3_T2_GREEN:
    begin

        T2_green = 1;
        T1_red   = 1;

        T1_walk = 1;

        if(timer >= 25)
            buzzer = 1;

    end

    //////////////////////////////////////////////////////
    // T2 YELLOW
    //////////////////////////////////////////////////////

    S4_T2_YELLOW:
    begin

        T2_yellow = 1;
        T1_red    = 1;

        T1_walk = 1;
        T2_walk = 1;

        buzzer = 1;

    end

    //////////////////////////////////////////////////////
    // ALL RED
    //////////////////////////////////////////////////////

    S5_ALL_RED2:
    begin

        T1_red = 1;
        T2_red = 1;

        T1_walk = 1;
        T2_walk = 1;

        if(timer >= 20)
            buzzer = 1;

    end

    //////////////////////////////////////////////////////
    // EMERGENCY LEFT
    //////////////////////////////////////////////////////

    EM_LEFT:
    begin

        // T1 always stopped
        T1_red = 1;
        T1_walk = 1;

        // T2 resumes previous behaviour

        case(previous_state)

        S0_T1_GREEN:
        begin
            T2_red = 1;
            T2_walk = 1;
        end

        S1_T1_YELLOW:
        begin
            T2_red = 1;
            T2_walk = 1;
        end

        S2_ALL_RED1:
        begin
            T2_red = 1;
            T2_walk = 1;
        end

        S3_T2_GREEN:
        begin
            T2_green = 1;
        end

        S4_T2_YELLOW:
        begin
            T2_yellow = 1;
            T2_walk = 1;
        end

        S5_ALL_RED2:
        begin
            T2_red = 1;
            T2_walk = 1;
        end

        endcase

    end

    //////////////////////////////////////////////////////
    // EMERGENCY RIGHT
    //////////////////////////////////////////////////////

    EM_RIGHT:
    begin

        T1_red = 1;
        T2_red = 1;

        T1_walk = 1;
        T2_walk = 1;

    end

    endcase

end

endmodule
