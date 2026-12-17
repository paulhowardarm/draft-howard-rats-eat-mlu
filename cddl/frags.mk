MLU_FRAGS := rim-sources.cddl
MLU_FRAGS += integrity-registers.cddl

MLU_IMPORT := coserv=coserv-autogen
MLU_IMPORT += corim=corim-autogen
MLU_IMPORT += comid=comid-autogen

RIM_SOURCE_EXAMPLES := $(wildcard examples/rimsource-*.diag)
REGISTER_EXAMPLES := examples/integrity-registers.diag examples/integrity-registers.json
