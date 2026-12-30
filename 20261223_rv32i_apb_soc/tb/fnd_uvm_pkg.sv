// ============================================================================
//  fnd_uvm_pkg.sv  —  모든 UVM 클래스를 담는 패키지
//
//  UVM 클래스는 패키지 안에 두고 tb_top 에서 import 한다.
//  파일 순서가 곧 의존 순서다.
// ============================================================================
`timescale 1ns / 1ps

package fnd_uvm_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "fnd_item.sv"
    `include "fnd_ref_model.sv"
    `include "fnd_driver.sv"
    `include "fnd_monitor.sv"
    `include "fnd_scoreboard.sv"
    `include "fnd_env.sv"
    `include "fnd_seq_lib.sv"
    `include "fnd_test_lib.sv"

endpackage
