# ---------------------------------------------------------------------------
# Vivado 프로젝트 재생성 스크립트 (.xpr 을 커밋하지 않기 때문에 필요)
#
# 사용법 (Vivado Tcl Console 또는 배치):
#   cd <날짜_주제 폴더>
#   vivado -mode batch -source ../tools/create_project.tcl -tclargs <프로젝트명>
#
# 보드: Basys-3 (xc7a35tcpg236-1). 다른 보드면 PART 를 바꾸세요.
# ---------------------------------------------------------------------------
set PART "xc7a35tcpg236-1"
set PROJ [lindex $argv 0]
if {$PROJ eq ""} { set PROJ [file tail [pwd]] }

create_project $PROJ . -part $PART -force

# RTL / TB 소스 추가 — 폴더 구조에 맞춰 둘 중 한쪽만 쓰세요
if {[file isdirectory rtl]} {
    add_files -fileset sources_1 [glob -nocomplain rtl/*.v rtl/*.sv]
    add_files -fileset sim_1     [glob -nocomplain tb/*.v  tb/*.sv]
} else {
    # 기존 Vivado 구조 (2026-10 ~ 2026-11 폴더)
    add_files -fileset sources_1 [glob -nocomplain ${PROJ}.srcs/sources_1/new/*.v ${PROJ}.srcs/sources_1/new/*.sv]
    add_files -fileset sim_1     [glob -nocomplain ${PROJ}.srcs/sim_1/new/*.v     ${PROJ}.srcs/sim_1/new/*.sv]
}

# 제약 파일
set xdc [glob -nocomplain *.xdc ../lib/constraints/*.xdc]
if {[llength $xdc] > 0} { add_files -fileset constrs_1 [lindex $xdc 0] }

# SystemVerilog 파일은 명시적으로 타입 지정
foreach f [get_files -quiet *.sv] { set_property file_type SystemVerilog $f }

update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
puts "프로젝트 생성 완료: $PROJ"
