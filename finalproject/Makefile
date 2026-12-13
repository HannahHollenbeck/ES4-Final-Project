VCS = vcs
VCSFLAGS = -sverilog -full64 -debug_access+all 

TOP_SOURCES = top.sv top_tb.sv 

.PHONY: all run clean

all: run 

top_sim: $(AND_SOURCES)
	$(VCS) $(VCSFLAGS) -top top_tb -o $@ $(TOP_SOURCES)

# insert other simulations as needed

run: top 
	./top
	test -s top.vcd
# 	insert other tests as needed

clean:
	rm -rf *_sim *_sim.daidir csrc DVEfiles
	rm -f *.vcd ucli.key vc_hdrs.h *.vpd
