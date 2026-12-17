MLU_FRAGS := rim-sources.cddl
MLU_FRAGS += measurement-registers.cddl

MLU_IMPORT := coserv=coserv-autogen
MLU_IMPORT += corim=corim-autogen
MLU_IMPORT += comid=comid-autogen

MLU_EXAMPLES := $(wildcard examples/rv-*.diag)
