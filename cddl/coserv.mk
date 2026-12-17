github := https://github.com/ietf-rats-wg/
coserv_rel_dl := draft-ietf-rats-coserv/releases/download/
coserv_tag := cddl-draft-ietf-rats-coserv-08
coserv_url := $(join $(github), $(join $(coserv_rel_dl), $(coserv_tag)))

coserv-autogen.cddl: ; $(curl) -LO $(coserv_url)/$@

CLEANFILES += coserv-autogen.cddl
