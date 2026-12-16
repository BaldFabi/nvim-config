return {
	"neovim/nvim-lspconfig",
	dependencies = {
		"mason-org/mason.nvim",
		"mason-org/mason-lspconfig.nvim",
		"nvimtools/none-ls.nvim",

		"j-hui/fidget.nvim",

		"folke/lazydev.nvim",
	},
	config = function()
		local servers = {
			vue_ls = {},
			html = {},
			ansiblels = {},
			gopls = {},
			pyright = {},
			rust_analyzer = {
				imports = {
					granularity = {
						group = "module",
					},
					prefix = "self",
				},
				cargo = {
					buildScripts = {
						enable = true,
					},
				},
				procMacro = {
					enable = true
				},
			},
			ts_ls = {},
			marksman = {},
			terraformls = {},
			tailwindcss = {
				filetypes = {
					"templ",
					"html",
				},
				init_options = {
					userLanguages = {
						templ = "html",
					},
				},
			},
			yamlls = {},
			lua_ls = {
				Lua = {
					workspace = { checkThirdParty = false },
					telemetry = { enable = false },
				},
			},
			templ = {},
			bashls = {},
		}

		require("lazydev").setup()

		local capabilities = vim.lsp.protocol.make_client_capabilities()
		capabilities = require("cmp_nvim_lsp").default_capabilities(capabilities)

		require("mason").setup()

		local mason_lspconfig = require("mason-lspconfig")

		mason_lspconfig.setup({
			ensure_installed = vim.tbl_keys(servers),
		})

		local handlers = {
			["textDocument/hover"] = vim.lsp.buf.hover({ border = "single" }),
			["textDocument/signatureHelp"] = vim.lsp.buf.signature_help({ border = "single" }),
		}

		local on_attach = function(_, _)
			vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { noremap = false })

			vim.keymap.set("n", "gd", vim.lsp.buf.definition, { noremap = false })
			vim.keymap.set("n", "gr", require("telescope.builtin").lsp_references, { noremap = false })
			vim.keymap.set("n", "gI", vim.lsp.buf.implementation, { noremap = false })
			vim.keymap.set("n", "<leader>D", vim.lsp.buf.type_definition, { noremap = false })
			vim.keymap.set("n", "<leader>ds", require("telescope.builtin").lsp_document_symbols, { noremap = false })
			vim.keymap.set(
				"n",
				"<leader>ws",
				require("telescope.builtin").lsp_dynamic_workspace_symbols,
				{ noremap = false }
			)

			vim.keymap.set("n", "K", vim.lsp.buf.hover, { noremap = false })

			vim.api.nvim_create_autocmd("BufWritePre", {
				callback = function()
					vim.lsp.buf.format()
				end,
			})

			vim.treesitter.start()
		end

		for _, lsp in ipairs(vim.tbl_keys(servers)) do
			vim.lsp.config(lsp, {
				on_attach = on_attach,
				handlers = handlers,
				capabilities = capabilities,
				settings = servers[lsp],
			})
		end

		local null_ls = require("null-ls")
		null_ls.setup({
			on_attach = on_attach,
			sources = {
				null_ls.builtins.formatting.goimports,
				null_ls.builtins.formatting.prettier,
				null_ls.builtins.formatting.pg_format,
			},
		})
	end,
}
