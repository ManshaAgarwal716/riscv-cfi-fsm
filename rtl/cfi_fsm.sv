module cfi_fsm (

    input  logic        clk,
    input  logic        rst_n,
    input  logic [31:0] packet,

    output logic        error

);

    //============================================================
    // Command Encoding
    //============================================================
    localparam logic [7:0] CMD_SET  = 8'h01;
    localparam logic [7:0] CMD_JUMP = 8'h02;
    localparam logic [7:0] CMD_LPAD = 8'h03;

    //============================================================
    // FSM State Encoding
    //============================================================
    typedef enum logic [1:0] {
        IDLE  = 2'b00,
        CHECK = 2'b01,
        ERROR = 2'b10
    } state_t;

    state_t current_state;
    state_t next_state;

    //============================================================
    // Internal Registers
    //============================================================
    logic [23:0] label;

    // Packet Fields
    logic [7:0]  cmd;
    logic [23:0] data;

    assign cmd  = packet[31:24];
    assign data = packet[23:0];

    //============================================================
    // State Register & Label Register
    //============================================================
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_state <= IDLE;
            label         <= 24'd0;
        end
        else begin
            current_state <= next_state;

            if (current_state == IDLE && cmd == CMD_SET)
                label <= data;
        end
    end

    //============================================================
    // Next-State Logic
    //============================================================
    always_comb begin

        next_state = current_state;

        case (current_state)

            IDLE: begin
                if (cmd == CMD_JUMP)
                    next_state = CHECK;
            end

            CHECK: begin
                if (cmd == CMD_LPAD) begin
                    if (data == label)
                        next_state = IDLE;
                    else
                        next_state = ERROR;
                end
            end

            ERROR: begin
                next_state = ERROR;
            end

            default: begin
                next_state = IDLE;
            end

        endcase

    end

    //============================================================
    // Output Logic
    //============================================================
    assign error = (current_state == ERROR);

endmodule