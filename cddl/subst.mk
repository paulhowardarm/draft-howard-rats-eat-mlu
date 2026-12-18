rim-sources.cddl: rim-sources.cddl.in ; sed -e 's/#6.CPA/#6./' $< > $@

CLEANFILES += rim-sources.cddl
