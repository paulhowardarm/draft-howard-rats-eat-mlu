MLU_FRAGS := rim-sources.cddl
MLU_FRAGS += integrity-registers.cddl

MLU_IMPORT := coserv=coserv-autogen
MLU_IMPORT += corim=corim-autogen
MLU_IMPORT += comid=comid-autogen

MLU_EXAMPLES := $(wildcard examples/rimsource-*.diag)
MLU_EXAMPLES += examples/integrity-registers.diag
MLU_EXAMPLES += examples/integrity-registers.json
