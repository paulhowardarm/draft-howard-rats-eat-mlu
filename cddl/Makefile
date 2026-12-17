include tools.mk
include check.mk
include frags.mk

check:: check-mlu check-mlu-examples
.PHONY: check

clean: ; rm -f $(CLEANFILES)
.PHONY: clean

$(eval $(call cddl_check_template,mlu,$(MLU_FRAGS),$(MLU_EXAMPLES),$(MLU_IMPORT)))

include comid.mk
include corim.mk
include coserv.mk
