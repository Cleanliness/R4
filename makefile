.PHONY: apply size wipe check


NVIM_CONF  := $(shell nvim --headless -c 'lua io.write(vim.fn.stdpath("config"))' -c 'quit' 2>/dev/null)
NVIM_STATE := $(shell nvim --headless -c 'lua io.write(vim.fn.stdpath("state"))' -c 'quit' 2>/dev/null)
NVIM_CACHE := $(shell nvim --headless -c 'lua io.write(vim.fn.stdpath("cache"))' -c 'quit' 2>/dev/null)
NVIM_DATA  := $(shell nvim --headless -c 'lua io.write(vim.fn.stdpath("data"))' -c 'quit' 2>/dev/null)

# external dependencies
REQUIRED := nvim git rg cc unzip
LSPS     := lua-language-server basedpyright-langserver ruff vtsls clangd rust-analyzer
OPTIONAL := node npm python3

wipe:
	rm -rf $(NVIM_CONF)
	rm -rf $(NVIM_STATE)
	rm -rf $(NVIM_CACHE)
	rm -rf $(NVIM_DATA)

# symlink this repo as the nvim config dir
apply:
	@test -n "$(NVIM_CONF)" || { echo "nvim not found"; exit 1; }
	rm -rf $(NVIM_CONF)
	mkdir -p $(dir $(NVIM_CONF))
	ln -s $(CURDIR) $(NVIM_CONF)

size:
	du -sh $(NVIM_CONF)
	du -sh $(NVIM_STATE)
	du -sh $(NVIM_CACHE)
	du -sh $(NVIM_DATA)

check:
	@missing=0; \
	for b in $(REQUIRED); do \
	  if command -v $$b >/dev/null; then echo "ok       $$b"; else echo "MISSING  $$b"; missing=1; fi; \
	done; \
	for b in $(LSPS) $(OPTIONAL); do \
	  if command -v $$b >/dev/null; then echo "ok       $$b"; else echo "warn     $$b"; fi; \
	done; \
	exit $$missing
