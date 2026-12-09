OCTAVE ?= octave-cli
OCTAVE_FLAGS ?= --quiet --no-init-file
LAB ?= kepler

.PHONY: list run test demos benchmarks long-term gallery figures

list:
	$(OCTAVE) $(OCTAVE_FLAGS) --eval "startup; orbitlab('list');"

run:
	$(OCTAVE) $(OCTAVE_FLAGS) --eval "startup; orbitlab('$(LAB)');"

test:
	$(OCTAVE) $(OCTAVE_FLAGS) --eval "startup; run_tests();"

demos:
	$(OCTAVE) $(OCTAVE_FLAGS) --eval "startup; orbitlab('all',struct('plot',false));"

benchmarks:
	$(OCTAVE) $(OCTAVE_FLAGS) --eval "startup; run_benchmarks();"

long-term:
	$(OCTAVE) $(OCTAVE_FLAGS) --eval "startup; run_benchmarks('long');"

gallery:
	$(OCTAVE) $(OCTAVE_FLAGS) --eval "startup; orbitlab('gallery');"

figures:
	$(OCTAVE) $(OCTAVE_FLAGS) --eval "startup; orbitlab('gallery',struct('animate',false));"
