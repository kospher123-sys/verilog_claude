// ============================================================================
//  fnd_item.sv  —  트랜잭션 정의
//
//  UVM 에서 "한 번의 동작"은 클래스 객체로 표현한다.
//  시퀀스가 이 객체를 만들어 드라이버에게 보내고,
//  모니터는 관측한 것을 같은 모양의 객체로 만들어 스코어보드에 보낸다.
// ============================================================================

// ---- APB 트랜잭션의 종류 ----
typedef enum {
    APB_NORMAL,      // IDLE → SETUP → ACCESS  (정상)
    APB_SETUP_ONLY,  // SETUP 만 유지하고 PENABLE 을 올리지 않음   (T2-1)
    APB_NO_PSEL,     // PSEL=0 인데 PENABLE=1                      (T2-2)
    APB_BACK2BACK    // IDLE 없이 직전 ACCESS 에 이어 바로 SETUP   (T1-6)
} apb_kind_e;


// ============================================================================
//  APB 트랜잭션
// ============================================================================
class apb_item extends uvm_sequence_item;

    rand bit [31:0] addr;
    rand bit [31:0] data;     // 쓰기 데이터
    rand bit        write;

    apb_kind_e      kind = APB_NORMAL;

    // ---- T1-7 프로토콜 위반용 ----
    //  viol_en = 1 이면 ACCESS 단계에서 아래 값으로 바꿔 꽂는다.
    //  SETUP 과 ACCESS 의 값이 다를 때 DUT 가 어느 쪽을 쓰는지 본다.
    bit             viol_en  = 1'b0;
    bit [31:0]      acc_addr;
    bit [31:0]      acc_data;
    bit             acc_write;

    // ---- 응답 (드라이버가 채우고, 모니터도 채운다) ----
    bit [31:0]      rdata;

    `uvm_object_utils_begin(apb_item)
        `uvm_field_int (addr,  UVM_ALL_ON | UVM_HEX)
        `uvm_field_int (data,  UVM_ALL_ON | UVM_HEX)
        `uvm_field_int (write, UVM_ALL_ON)
        `uvm_field_int (rdata, UVM_ALL_ON | UVM_HEX)
        `uvm_field_enum(apb_kind_e, kind, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "apb_item");
        super.new(name);
    endfunction

    // ACCESS 단계에 실제로 버스에 실리는 값.
    // DUT 는 ACCESS 엣지의 값으로 동작하므로, 기대값 계산도 이 값을 쓴다.
    function bit [31:0] eff_addr();  return viol_en ? acc_addr  : addr;  endfunction
    function bit [31:0] eff_data();  return viol_en ? acc_data  : data;  endfunction
    function bit        eff_write(); return viol_en ? acc_write : write; endfunction

    function string convert2string();
        return $sformatf("%s addr=0x%08h data=0x%08h rdata=0x%08h kind=%s%s",
                         write ? "WR" : "RD", eff_addr(), eff_data(), rdata,
                         kind.name(), viol_en ? " (VIOL)" : "");
    endfunction

endclass


// ============================================================================
//  FND 출력 트랜잭션  —  매 클럭 관측한 출력 핀 한 묶음
// ============================================================================
class fnd_out_item extends uvm_sequence_item;

    bit [3:0] fnd_com;
    bit [1:0] ds_sel;     // fnd_com 에서 역산한 자리 번호
    bit       dp;
    bit [6:0] fnd_font;

    `uvm_object_utils_begin(fnd_out_item)
        `uvm_field_int(fnd_com,  UVM_ALL_ON | UVM_BIN)
        `uvm_field_int(ds_sel,   UVM_ALL_ON)
        `uvm_field_int(dp,       UVM_ALL_ON)
        `uvm_field_int(fnd_font, UVM_ALL_ON | UVM_HEX)
    `uvm_object_utils_end

    function new(string name = "fnd_out_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("com=%4b ds_sel=%0d font=0x%02h dp=%0b",
                         fnd_com, ds_sel, fnd_font, dp);
    endfunction

endclass
