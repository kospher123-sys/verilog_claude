########################################
#makefile : VCS, SIMV, VERDI
########################################
SRC_ex	= ./rtl/*.sv
SRC_tb	= ./tb/*.sv
PKGSRC	= ./rtl/pkg/*.sv
VERB		= UVM_MEDIUM
#time out  1000nsec
TIMEOUT		= 1000000

#---------------------------------------
# VCS compile option definition
# --------------------------------------
VCS_OPT		= -full64 -sverilog -timescale=1ns/1ps -debug_access+all 
VCS_OPT		+= -kdb -lca
CS_OPT		+= -l comp.log
#UVM_OPT		= -ntb_opts uvm-1.2

#---------------------------------------
# VCS compile option definition
# --------------------------------------
SIM_OPT		= -l sim.log
#SIM_OPT		+= +UVM_VERBOSITY=$(VERB)

#---------------------------------------
# run option definition
# --------------------------------------
RUN_OPT		= +UVM_TIMEOUT=$(TIMEOUT),NO
RUN_OPT		+= +UVM_CONFIG_DB_TRACE


#---------------------------------------
# Verdi UVM trace display  option definition
# --------------------------------------
VERDI_UVM	= +UVM_VERDI_TRACE=UVM_AWARE+HIER +UVM_TR_RECORD +UVM_LOG_RECORD


#---------------------------------------
# make option
# --------------------------------------


all:	comp sim

generate_f:
	find -path $(PKGSRC) -name "*.sv" -print > pkg.f
	cat pkg.f > files.f
	find $(SRC_ex) $(SRC_tb) -prune -path $(PKGSRC) -o -name "*.sv" -print >> files.f

comp: generate_f
	vcs $(VCS_OPT) -f files.f -o simv

sim:	
	./simv $(SIM_OPT)

verdi:	
	verdi -dbdir simv.daidir -ssf wave.fsdb -nologo

uvm:	
	./simv -gui=verdi $(RUN_OPT) $(VERDI_UVM) -l run.log &

clean:	
			rm -rf simv simv.daidir csrc ucli.key vc hdrs.h files.f pkg.f
			rm -rf *.fsdb *.log novas* verdilog simv.vdb

.PHONY:	all comp sim verdi clean
