return {
	"stevearc/conform.nvim",
	keys = {
		{
			"<leader>P",
			function()
				require("conform").format({
					lsp_fallback = true,
					async = false,
				})
			end,
			desc = "Format file or range (in visual mode)",
		},
	},
	opts = {
		formatters = {
			bun_fmt = {
				command = "bun",
				args = { "fmt", "--no-script", "--stdin-filepath", "$FILENAME" },
				stdin = true,
			},
		},
		formatters_by_ft = {
			javascript = { "bun_fmt" },
			typescript = { "bun_fmt" },
			java = { "google-java-format" },
			javascriptreact = { "bun_fmt" },
			typescriptreact = { "bun_fmt" },
			svelte = { "bun_fmt" },
			css = { "bun_fmt" },
			html = { "bun_fmt" },
			htmlangular = { "bun_fmt" },
			json = { "bun_fmt" },
			yaml = { "bun_fmt" },
			markdown = { "bun_fmt" },
			graphql = { "bun_fmt" },
			lua = { "stylua" },
			go = { "gofumpt" },
		},
	},
}
