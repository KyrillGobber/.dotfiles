return {
	"esmuellert/codediff.nvim",
	cmd = "CodeDiff",
	config = function(_, opts)
		require("codediff").setup(opts)

		local api = vim.api
		local group = api.nvim_create_augroup("CodeDiffReviewBuffers", { clear = true })
		local reviews = {}
		api.nvim_create_autocmd("User", {
			group = group,
			pattern = "CodeDiffOpen",
			callback = function(ev)
				reviews[ev.data.tabpage] = {}
			end,
		})
		api.nvim_create_autocmd("BufNew", {
			group = group,
			callback = function(ev)
				local review = reviews[api.nvim_get_current_tabpage()]
				if review then
					review[ev.buf] = false
				end
			end,
		})
		api.nvim_create_autocmd("BufWinEnter", {
			group = group,
			callback = function(ev)
				local review = reviews[api.nvim_get_current_tabpage()]
				if review and review[ev.buf] ~= nil and vim.w.codediff_restore and vim.bo[ev.buf].buftype == "" then
					review[ev.buf] = true
				end
			end,
		})
		api.nvim_create_autocmd("User", {
			group = group,
			pattern = "CodeDiffClose",
			callback = function(ev)
				local review = reviews[ev.data.tabpage]
				reviews[ev.data.tabpage] = nil
				if not review then
					return
				end
				-- Let CodeDiff finish restoring its windows and mappings first.
				vim.schedule(function()
					for buf, previewed in pairs(review) do
						if
							previewed
							and api.nvim_buf_is_valid(buf)
							and not vim.bo[buf].modified
							and #vim.fn.win_findbuf(buf) == 0
						then
							api.nvim_buf_delete(buf, { force = false })
						end
					end
				end)
			end,
		})
	end,
	opts = {
		explorer = { width = 24 },
		keymaps = {
			view = {
				next_file = "<C-.>",
				prev_file = "<C-,>",
				next_hunk = "<C-j>",
				prev_hunk = "<C-k>",
			},
		},
	},
}
