include tools.mk
include check.mk
include frags.mk

check:: check-mlu check-mlu-examples check-registers-examples
.PHONY: check

clean: ; rm -f $(CLEANFILES)
.PHONY: clean

# The combined schema starts with rim-sources. Compile the register
# fragment separately to make integrity-registers its validation root.
$(eval $(call cddl_check_template,mlu,$(MLU_FRAGS),$(RIM_SOURCE_EXAMPLES),$(MLU_IMPORT)))
$(eval $(call cddl_check_template,registers,integrity-registers.cddl,$(REGISTER_EXAMPLES)))

mlu-autogen.cddl registers-autogen.cddl: rfc9711.cddl rfc10013.cddl

include subst.mk
include comid.mk
include corim.mk
include coserv.mk
