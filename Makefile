.PHONY: windows-install-deps windows-prepare

windows-install-deps:
	$(MAKE) -C upstream windows-install-deps

windows-prepare:
	$(MAKE) -C upstream windows-prepare
