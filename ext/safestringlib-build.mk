# The pinned Intel safestringlib makefile does not run configure. Its private
# header expects these feature macros to enable the standard C declarations.
# Append to, rather than replace, the upstream hardening and optimization flags.
CFLAGS += -DSTDC_HEADERS=1 -DHAVE_STRING_H=1 -DHAVE_LIMITS_H=1

# Object compilation must not race the upstream directories target under -j.
$(OBJ): ../safestringlib-build.mk | $(ODIR)
