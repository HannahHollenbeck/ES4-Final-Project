VCS = vcs
VCSFLAGS = -sverilog -full64 -debug_access+all 

AND_SOURCES = and2.sv and2_tb.sv 
ADD_SOURCES = add1.sv add1_tb.sv 
MUX_SOURCES = mux5.sv mux5_tb.sv

.PHONY: all run clean

all: run

and2_sim: $(AND_SOURCES)
	$(VCS) $(VCSFLAGS) -top and2_tb -o $@ $(AND_SOURCES)

add1_sim: $(ADD_SOURCES)
	$(VCS) $(VCSFLAGS) -top add1_tb -o $@ $(ADD_SOURCES)

mux5_sim: $(MUX_SOURCES)
	$(VCS) $(VCSFLAGS) -top mux5_tb -o $@ $(MUX_SOURCES)

run: and2_sim add1_sim mux5_sim
	./and2_sim
	test -s and2.vcd
	./add1_sim
	test -s add1.vcd
	./mux5_sim
	# test -s mux5.vcd
	

clean:
	rm -rf and2_sim and2_sim.daidir csrc DVEfiles
	rm -f and2.vcd ucli.key vc_hdrs.h *.vpd
	rm -rf add1_sim add1_sim.daidir csrc DVEfiles
	rm -f add1.vcd ucli.key vc_hdrs.h *.vpd
	rm -rf mux5_sim mux5_sim.daidir csrc DVEfiles
	rm -f mux5.vcd ucli.key vc_hdrs.h *.vpd
